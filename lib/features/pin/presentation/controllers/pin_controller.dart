import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/security/pin_service.dart';

/// Possible screens to show in the PIN flow.
enum PinScreen { entry, setup, change }

/// State for the PIN lock gate.
///
/// - [isUnlocked] : user has successfully entered the correct PIN this session
/// - [activeSpace] : which [PinSpace] the user unlocked (null if locked)
/// - [remainingAttempts] : how many more failed attempts before lockout
/// - [remainingLockoutSeconds] : seconds remaining in cooldown (0 if not locked)
/// - [error] : optional error message to display
/// - [screen] : which PIN screen to show (entry, setup, change)
class PinState {
  final bool isUnlocked;
  final PinSpace? activeSpace;
  final int remainingAttempts;
  final int remainingLockoutSeconds;
  final String? error;
  final PinScreen screen;

  const PinState({
    this.isUnlocked = false,
    this.activeSpace,
    this.remainingAttempts = 5,
    this.remainingLockoutSeconds = 0,
    this.error,
    this.screen = PinScreen.entry,
  });

  PinState copyWith({
    bool? isUnlocked,
    PinSpace? activeSpace,
    bool clearActiveSpace = false,
    int? remainingAttempts,
    int? remainingLockoutSeconds,
    String? error,
    PinScreen? screen,
    bool clearError = false,
  }) {
    return PinState(
      isUnlocked: isUnlocked ?? this.isUnlocked,
      activeSpace: clearActiveSpace ? null : (activeSpace ?? this.activeSpace),
      remainingAttempts: remainingAttempts ?? this.remainingAttempts,
      remainingLockoutSeconds:
          remainingLockoutSeconds ?? this.remainingLockoutSeconds,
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

  // ── Check if PIN is set for a specific space ───────────────────

  Future<bool> isPinSetForSpace(PinSpace space) async {
    return _pinService.isPinSet(space: space);
  }

  // ── Entry ──────────────────────────────────────────────────────

  /// Attempt to unlock with [pin].
  /// Checks both main and shadow PIN spaces in constant time.
  /// On success: marks unlocked with the matching [PinSpace], resets attempts.
  /// On failure: decrements attempts, sets error.
  Future<void> attemptUnlock(String pin) async {
    final matchedSpace =
        await _pinService.verifyPinAgainstAnySpace(pin);
    if (matchedSpace != null) {
      state = state.copyWith(
        isUnlocked: true,
        activeSpace: matchedSpace,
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
        error: null,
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

  // ── Setup / Change (main space) ────────────────────────────────

  /// Set a new PIN (from setup or change flow).
  /// Returns null on success, or an error message string on failure.
  Future<String?> setPin(String pin) async {
    return _setPinForSpace(pin, PinSpace.main);
  }

  /// Change an existing PIN (old pin must be correct).
  Future<String?> changePin(String oldPin, String newPin) async {
    return _changePinForSpace(oldPin, newPin, PinSpace.main);
  }

  /// Remove the PIN (disable lock) — caller must verify first.
  Future<void> removePin() async {
    await _pinService.removePin();
    state = state.copyWith(
      isUnlocked: true,
      clearActiveSpace: true,
      screen: PinScreen.entry,
      remainingAttempts: 5,
      remainingLockoutSeconds: 0,
      error: null,
    );
  }

  /// Disable PIN protection after verifying the current PIN.
  /// Returns `true` if PIN was correct and removed.
  Future<bool> disablePin(String currentPin) async {
    final valid = await _pinService.verifyPin(currentPin);
    if (!valid) return false;
    await removePin();
    return true;
  }

  // ── Setup / Change (shadow space) ──────────────────────────────

  /// Set a new Shadow PIN.
  Future<String?> setShadowPin(String pin) async {
    return _setPinForSpace(pin, PinSpace.shadow);
  }

  /// Change an existing Shadow PIN.
  Future<String?> changeShadowPin(String oldPin, String newPin) async {
    return _changePinForSpace(oldPin, newPin, PinSpace.shadow);
  }

  /// Remove the Shadow PIN (disable vault) — caller must verify first.
  Future<void> removeShadowPin() async {
    await _pinService.removePin(space: PinSpace.shadow);
    // Note: we do NOT auto-lock or change activeSpace here;
    // the vault is removed, but the user stays in their current session.
  }

  /// Disable Shadow PIN after verifying the current shadow PIN.
  /// Returns `true` if PIN was correct and removed.
  Future<bool> disableShadowPin(String currentPin) async {
    final valid = await _pinService.verifyPin(currentPin, space: PinSpace.shadow);
    if (!valid) return false;
    await removeShadowPin();
    return true;
  }

  // ── Internal space-aware helpers ───────────────────────────────

  Future<String?> _setPinForSpace(String pin, PinSpace space) async {
    try {
      await _pinService.setPin(pin, space: space);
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

  Future<String?> _changePinForSpace(
      String oldPin, String newPin, PinSpace space) async {
    try {
      await _pinService.changePin(oldPin, newPin, space: space);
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

  // ── Screen navigation ─────────────────────────────────────────

  /// Navigate to setup screen (create a new PIN).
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