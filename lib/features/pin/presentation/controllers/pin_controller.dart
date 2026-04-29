import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/security/pin_service.dart';

/// Possible screens to show in the PIN flow.
enum PinScreen { entry, setup, change }

/// State for the PIN lock gate.
///
/// - [isUnlocked] : user has successfully entered the correct PIN this session
/// - [remainingAttempts] : how many more failed attempts before lockout
/// - [remainingLockoutSeconds] : seconds remaining in cooldown (0 if not locked)
/// - [error] : optional error message to display
/// - [screen] : which PIN screen to show (entry, setup, change)
class PinState {
  final bool isUnlocked;
  final int remainingAttempts;
  final int remainingLockoutSeconds;
  final String? error;
  final PinScreen screen;

  const PinState({
    this.isUnlocked = false,
    this.remainingAttempts = 5,
    this.remainingLockoutSeconds = 0,
    this.error,
    this.screen = PinScreen.entry,
  });

  PinState copyWith({
    bool? isUnlocked,
    int? remainingAttempts,
    int? remainingLockoutSeconds,
    String? error,
    PinScreen? screen,
    bool clearError = false,
  }) {
    return PinState(
      isUnlocked: isUnlocked ?? this.isUnlocked,
      remainingAttempts: remainingAttempts ?? this.remainingAttempts,
      remainingLockoutSeconds: remainingLockoutSeconds ?? this.remainingLockoutSeconds,
      error: clearError ? null : (error ?? this.error),
      screen: screen ?? this.screen,
    );
  }
}

class PinController extends StateNotifier<PinState> {
  final PinService _pinService;

  PinController(this._pinService) : super(const PinState());

  // ── Init ───────────────────────────────────────────────────────

  /// Called on app start to determine which screen to show.
  /// If a PIN is set, loads persisted attempt/lockout data.
  /// If no PIN is set and we're NOT in setup/change mode, proceeds unlocked.
  /// (When navigate from Settings for setup, the screen is already set
  ///  by [goToSetup], so we must NOT auto-unlock.)
  Future<void> initialize() async {
    final isSet = await _pinService.isPinSet();
    if (isSet) {
      final remaining = await _pinService.remainingAttempts();
      final lockoutSecs = await _pinService.remainingLockoutSeconds();
      state = state.copyWith(
        screen: PinScreen.entry,
        remainingAttempts: remaining,
        remainingLockoutSeconds: lockoutSecs,
      );
    } else if (state.screen != PinScreen.setup &&
        state.screen != PinScreen.change) {
      // No PIN configured and not in setup/change — proceed unlocked
      state = state.copyWith(
        isUnlocked: true,
        screen: PinScreen.entry,
      );
    }
  }

  // ── Entry ──────────────────────────────────────────────────────

  /// Attempt to unlock with [pin].
  /// On success: marks unlocked, resets attempts.
  /// On failure: decrements attempts, sets error.
  Future<void> attemptUnlock(String pin) async {
    final valid = await _pinService.verifyPin(pin);
    if (valid) {
      state = state.copyWith(
        isUnlocked: true,
        error: null,
        remainingAttempts: 5,
        remainingLockoutSeconds: 0,
      );
    } else {
      final remaining = await _pinService.remainingAttempts();
      final lockoutSecs = await _pinService.remainingLockoutSeconds();
      state = state.copyWith(
        remainingAttempts: remaining,
        remainingLockoutSeconds: lockoutSecs,
        error: null, // errors rendered via remaining/cooldown text instead
      );
    }
  }

  /// Clear the error message (e.g. when user starts typing again).
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Reload lockout state from the secure service.
  /// Used after cooldown timer ticks to sync UI.
  Future<void> reloadLockoutState() async {
    final remaining = await _pinService.remainingAttempts();
    final lockoutSecs = await _pinService.remainingLockoutSeconds();
    state = state.copyWith(
      remainingAttempts: remaining,
      remainingLockoutSeconds: lockoutSecs,
    );
  }

  // ── Setup / Change ─────────────────────────────────────────────

  /// Set a new PIN (from setup or change flow).
  /// Returns null on success, or an error message string on failure.
  Future<String?> setPin(String pin) async {
    try {
      await _pinService.setPin(pin);
      state = state.copyWith(
        screen: PinScreen.entry,
        error: null,
      );
      return null; // success
    } on FormatException catch (e) {
      state = state.copyWith(error: e.message);
      return e.message;
    }
  }

  /// Change an existing PIN (old pin must be correct).
  Future<String?> changePin(String oldPin, String newPin) async {
    try {
      await _pinService.changePin(oldPin, newPin);
      state = state.copyWith(
        screen: PinScreen.entry,
        error: null,
      );
      return null;
    } on StateError catch (e) {
      state = state.copyWith(error: e.message);
      return e.message;
    } on FormatException catch (e) {
      state = state.copyWith(error: e.message);
      return e.message;
    }
  }

  /// Remove the PIN (disable lock) — caller must verify first.
  Future<void> removePin() async {
    await _pinService.removePin();
    state = state.copyWith(
      isUnlocked: true,
      screen: PinScreen.entry,
      remainingAttempts: 5,
      remainingLockoutSeconds: 0,
      error: null,
    );
  }

  /// Disable PIN protection after verifying the current PIN.
  /// Returns `true` if PIN was correct and removed.
  /// Returns `false` if PIN was incorrect.
  Future<bool> disablePin(String currentPin) async {
    final valid = await _pinService.verifyPin(currentPin);
    if (!valid) return false;
    await removePin();
    return true;
  }

  /// Navigate to setup screen (create a new PIN).
  /// Resets attempt counters so no stale lockout bleeds in.
  void goToSetup() {
    state = state.copyWith(
      screen: PinScreen.setup,
      error: null,
      remainingAttempts: 5,
      remainingLockoutSeconds: 0,
    );
  }

  /// Navigate to change screen (replace an existing PIN).
  void goToChange() {
    state = state.copyWith(screen: PinScreen.change, error: null);
  }

  /// Go back to entry screen.
  void goToEntry() {
    state = state.copyWith(screen: PinScreen.entry, error: null);
  }

  /// Lock the app (e.g. on app lifecycle background).
  /// Reloads attempt data from service to keep state fresh.
  Future<void> lock() async {
    final remaining = await _pinService.remainingAttempts();
    final lockoutSecs = await _pinService.remainingLockoutSeconds();
    state = PinState(
      remainingAttempts: remaining,
      remainingLockoutSeconds: lockoutSecs,
      error: null,
      screen: PinScreen.entry,
    );
  }
}