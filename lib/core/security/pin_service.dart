import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Which PIN space we are targeting.
enum PinSpace { main, shadow }

/// Securely stores and verifies 4-digit PINs using SHA-256 + random salt.
///
/// Supports two independent spaces:
///   - [PinSpace.main]   — the primary app lock PIN
///   - [PinSpace.shadow] — the optional Shadow Vault PIN
///
/// Each space has its own hash, salt, and independent failed-attempt counter.
/// All comparisons use constant-time to prevent timing attacks.
class PinService {
  static const String _pinKey = 'pin_hash';
  static const String _failedAttemptsKey = 'pin_failed_attempts';
  static const String _lastFailedTimestampKey = 'pin_last_failed_timestamp';

  static const String _shadowPinKey = 'shadow_pin_hash';
  static const String _shadowFailedAttemptsKey = 'shadow_pin_failed_attempts';
  static const String _shadowLastFailedTimestampKey =
      'shadow_pin_last_failed_timestamp';

  static const int _maxAttempts = 5;
  static const Duration _lockoutDuration = Duration(seconds: 30);

  final FlutterSecureStorage _storage;

  PinService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  // ── Storage key resolvers ──────────────────────────────────────

  String _hashKey(PinSpace space) =>
      space == PinSpace.shadow ? _shadowPinKey : _pinKey;

  String _attemptsKey(PinSpace space) =>
      space == PinSpace.shadow ? _shadowFailedAttemptsKey : _failedAttemptsKey;

  String _timestampKey(PinSpace space) =>
      space == PinSpace.shadow
          ? _shadowLastFailedTimestampKey
          : _lastFailedTimestampKey;

  // ── Query ──────────────────────────────────────────────────────

  /// Whether a PIN has been configured for [space].
  Future<bool> isPinSet({PinSpace space = PinSpace.main}) async {
    final hash = await _storage.read(key: _hashKey(space));
    return hash != null && hash.isNotEmpty;
  }

  // ── Set / Change / Remove ──────────────────────────────────────

  /// Creates a new PIN for [space]. [pin] must be exactly 4 numeric digits.
  /// Throws [FormatException] if invalid.
  Future<void> setPin(String pin, {PinSpace space = PinSpace.main}) async {
    _validatePin(pin);
    final salt = _generateSalt();
    final hash = _hashPin(pin, salt);
    await _storage.write(key: _hashKey(space), value: '$salt:$hash');
    await _resetFailedAttempts(space);
  }

  /// Verifies the current PIN for [space], changes to [newPin] if correct.
  /// Throws [FormatException] if new pin invalid, [StateError] if old pin wrong.
  Future<void> changePin(
    String oldPin,
    String newPin, {
    PinSpace space = PinSpace.main,
  }) async {
    if (!await verifyPin(oldPin, space: space)) {
      throw StateError('Current PIN is incorrect');
    }
    await setPin(newPin, space: space);
  }

  /// Removes the stored PIN for [space] (disables PIN lock).
  Future<void> removePin({PinSpace space = PinSpace.main}) async {
    await _storage.delete(key: _hashKey(space));
    await _resetFailedAttempts(space);
  }

  // ── Verification ───────────────────────────────────────────────

  /// Verifies [pin] against the stored hash for [space].
  /// Returns `true` if correct. Increments failed-attempt counter on false.
  /// Performs constant-time comparison to resist timing attacks.
  Future<bool> verifyPin(String pin, {PinSpace space = PinSpace.main}) async {
    final stored = await _storage.read(key: _hashKey(space));
    if (stored == null || stored.isEmpty) return false;

    final parts = stored.split(':');
    if (parts.length != 2) return false;

    final salt = parts[0];
    final expectedHash = parts[1];
    final actualHash = _hashPin(pin, salt);

    final matches = _constantTimeEquals(expectedHash, actualHash);
    if (!matches) {
      await _incrementFailedAttempts(space);
    } else {
      await _resetFailedAttempts(space);
    }
    return matches;
  }

  /// Attempts to verify a PIN against both spaces in constant time.
  /// Returns the matching [PinSpace] if correct, or `null` if neither matches.
  /// This prevents timing-based enumeration of which space the PIN belongs to.
  Future<PinSpace?> verifyPinAgainstAnySpace(String pin) async {
    final mainMatch = await verifyPin(pin, space: PinSpace.main);
    final shadowMatch = await _rawVerifyPin(pin, space: PinSpace.shadow);

    // Do NOT short-circuit — always check both to avoid timing leaks.
    if (mainMatch) return PinSpace.main;
    if (shadowMatch) return PinSpace.shadow;
    return null;
  }

  /// Raw verification without side-effects (no attempt counter increment).
  /// Used internally by [verifyPinAgainstAnySpace] to check both spaces.
  Future<bool> _rawVerifyPin(String pin, {required PinSpace space}) async {
    final stored = await _storage.read(key: _hashKey(space));
    if (stored == null || stored.isEmpty) return false;

    final parts = stored.split(':');
    if (parts.length != 2) return false;

    final salt = parts[0];
    final expectedHash = parts[1];
    final actualHash = _hashPin(pin, salt);

    return _constantTimeEquals(expectedHash, actualHash);
  }

  // ── Brute-force mitigation (per space) ─────────────────────────

  /// Returns how many consecutive failed attempts remain before lockout
  /// for [space]. Returns 0 if locked out.
  Future<int> remainingAttempts({PinSpace space = PinSpace.main}) async {
    final attempts = await _readAttemptCounter(space);
    if (attempts >= _maxAttempts) {
      if (await _hasLockoutExpired(space)) {
        await _resetFailedAttempts(space);
        return _maxAttempts;
      }
      return 0;
    }
    return (_maxAttempts - attempts).clamp(0, _maxAttempts);
  }

  /// Returns `true` if [space] is currently locked out.
  Future<bool> isLockedOut({PinSpace space = PinSpace.main}) async {
    final attempts = await _readAttemptCounter(space);
    if (attempts < _maxAttempts) return false;
    if (await _hasLockoutExpired(space)) {
      await _resetFailedAttempts(space);
      return false;
    }
    return true;
  }

  /// Resets the failed-attempt counter for [space].
  Future<void> resetLockout({PinSpace space = PinSpace.main}) async {
    await _resetFailedAttempts(space);
  }

  /// Returns the number of seconds remaining in the current lockout for [space].
  Future<int> remainingLockoutSeconds({PinSpace space = PinSpace.main}) async {
    final lockedOut = await isLockedOut(space: space);
    if (!lockedOut) return 0;
    final lastFailed = await _storage.read(key: _timestampKey(space));
    if (lastFailed == null) return 0;
    final lastFailedMs = int.tryParse(lastFailed);
    if (lastFailedMs == null) return 0;
    final elapsed = DateTime.now().millisecondsSinceEpoch - lastFailedMs;
    final remaining = _lockoutDuration.inMilliseconds - elapsed;
    return (remaining / 1000).ceil().clamp(0, 60);
  }

  // ── Private helpers ────────────────────────────────────────────

  void _validatePin(String pin) {
    if (pin.length != 4 || !RegExp(r'^\d{4}$').hasMatch(pin)) {
      throw FormatException('PIN must be exactly 4 numeric digits');
    }
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64.encode(bytes);
  }

  String _hashPin(String pin, String salt) {
    final combined = utf8.encode(salt + pin);
    final digest = sha256.convert(combined);
    return digest.toString();
  }

  /// Constant-time string comparison to prevent timing side-channel attacks.
  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) {
      int result = a.length ^ b.length;
      final minLen = a.length < b.length ? a.length : b.length;
      for (int i = 0; i < minLen; i++) {
        result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
      }
      return result == 0;
    }
    int result = 0;
    for (int i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }

  Future<int> _readAttemptCounter(PinSpace space) async {
    final attemptsStr = await _storage.read(key: _attemptsKey(space));
    return int.tryParse(attemptsStr ?? '') ?? 0;
  }

  Future<bool> _hasLockoutExpired(PinSpace space) async {
    final lastFailed = await _storage.read(key: _timestampKey(space));
    if (lastFailed == null) return true;
    final lastFailedMs = int.tryParse(lastFailed);
    if (lastFailedMs == null) return true;
    final elapsed = DateTime.now().millisecondsSinceEpoch - lastFailedMs;
    return elapsed >= _lockoutDuration.inMilliseconds;
  }

  Future<void> _incrementFailedAttempts(PinSpace space) async {
    final attempts = (await _readAttemptCounter(space)) + 1;
    await _storage.write(
        key: _attemptsKey(space), value: attempts.toString());
    await _storage.write(
      key: _timestampKey(space),
      value: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  Future<void> _resetFailedAttempts(PinSpace space) async {
    await _storage.delete(key: _attemptsKey(space));
    await _storage.delete(key: _timestampKey(space));
  }
}