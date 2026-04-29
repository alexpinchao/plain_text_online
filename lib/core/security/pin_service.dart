import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Securely stores and verifies a 4-digit PIN using SHA-256 + random salt.
///
/// PIN hash format stored in FlutterSecureStorage:
///   `base64(salt) : base64(hash)`
/// where hash = SHA-256(salt + pinBytes).
///
/// All comparisons use constant-time to prevent timing attacks.
class PinService {
  static const String _pinKey = 'pin_hash';
  static const String _failedAttemptsKey = 'pin_failed_attempts';
  static const String _lastFailedTimestampKey = 'pin_last_failed_timestamp';
  static const int _maxAttempts = 5;
  static const Duration _lockoutDuration = Duration(seconds: 30);

  final FlutterSecureStorage _storage;

  PinService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  // ── Query ──────────────────────────────────────────────────────

  /// Whether a PIN has been configured.
  Future<bool> isPinSet() async {
    final hash = await _storage.read(key: _pinKey);
    return hash != null && hash.isNotEmpty;
  }

  // ── Set / Change / Remove ──────────────────────────────────────

  /// Creates a new PIN. [pin] must be exactly 4 numeric digits.
  /// Throws [FormatException] if invalid.
  Future<void> setPin(String pin) async {
    _validatePin(pin);
    final salt = _generateSalt();
    final hash = _hashPin(pin, salt);
    await _storage.write(key: _pinKey, value: '$salt:$hash');
    await _resetFailedAttempts();
  }

  /// Verifies the current PIN, changes to [newPin] if correct.
  /// Throws [FormatException] if new pin invalid, [StateError] if old pin wrong.
  Future<void> changePin(String oldPin, String newPin) async {
    if (!await verifyPin(oldPin)) {
      throw StateError('Current PIN is incorrect');
    }
    await setPin(newPin);
  }

  /// Removes the stored PIN (disables PIN lock).
  Future<void> removePin() async {
    await _storage.delete(key: _pinKey);
    await _resetFailedAttempts();
  }

  // ── Verification ───────────────────────────────────────────────

  /// Verifies [pin] against the stored hash.
  /// Returns `true` if correct. Increments failed-attempt counter on false.
  /// Performs constant-time comparison to resist timing attacks.
  Future<bool> verifyPin(String pin) async {
    final stored = await _storage.read(key: _pinKey);
    if (stored == null || stored.isEmpty) return false;

    final parts = stored.split(':');
    if (parts.length != 2) return false;

    final salt = parts[0];
    final expectedHash = parts[1];
    final actualHash = _hashPin(pin, salt);

    final matches = _constantTimeEquals(expectedHash, actualHash);
    if (!matches) {
      await _incrementFailedAttempts();
    } else {
      await _resetFailedAttempts();
    }
    return matches;
  }

  // ── Brute-force mitigation ─────────────────────────────────────

  /// Returns how many consecutive failed attempts remain before lockout.
  /// Returns 0 if locked out.
  Future<int> remainingAttempts() async {
    final attempts = await _readAttemptCounter();
    if (attempts >= _maxAttempts) {
      // Check if cooldown has expired
      if (await _hasLockoutExpired()) {
        await _resetFailedAttempts();
        return _maxAttempts;
      }
      return 0;
    }
    return (_maxAttempts - attempts).clamp(0, _maxAttempts);
  }

  /// Returns `true` if the user is currently locked out.
  /// Accounts for cooldown expiry — if lockout duration has passed, returns `false`.
  Future<bool> isLockedOut() async {
    final attempts = await _readAttemptCounter();
    if (attempts < _maxAttempts) return false;
    if (await _hasLockoutExpired()) {
      await _resetFailedAttempts();
      return false;
    }
    return true;
  }

  /// Resets the failed-attempt counter (called on successful unlock).
  Future<void> resetLockout() async {
    await _resetFailedAttempts();
  }

  /// Returns the number of seconds remaining in the current lockout.
  /// Returns 0 if not locked out.
  Future<int> remainingLockoutSeconds() async {
    final lockedOut = await isLockedOut();
    if (!lockedOut) return 0;
    final lastFailed = await _storage.read(key: _lastFailedTimestampKey);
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
      // Still iterate to avoid leaking length difference via timing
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

  Future<int> _readAttemptCounter() async {
    final attemptsStr = await _storage.read(key: _failedAttemptsKey);
    return int.tryParse(attemptsStr ?? '') ?? 0;
  }

  Future<bool> _hasLockoutExpired() async {
    final lastFailed = await _storage.read(key: _lastFailedTimestampKey);
    if (lastFailed == null) return true;
    final lastFailedMs = int.tryParse(lastFailed);
    if (lastFailedMs == null) return true;
    final elapsed = DateTime.now().millisecondsSinceEpoch - lastFailedMs;
    return elapsed >= _lockoutDuration.inMilliseconds;
  }

  Future<void> _incrementFailedAttempts() async {
    final attempts = (await _readAttemptCounter()) + 1;
    await _storage.write(key: _failedAttemptsKey, value: attempts.toString());
    await _storage.write(
      key: _lastFailedTimestampKey,
      value: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  Future<void> _resetFailedAttempts() async {
    await _storage.delete(key: _failedAttemptsKey);
    await _storage.delete(key: _lastFailedTimestampKey);
  }
}