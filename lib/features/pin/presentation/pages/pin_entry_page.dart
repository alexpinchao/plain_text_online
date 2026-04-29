import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plain_text_online/l10n/app_localizations.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/security/pin_service.dart';
import '../controllers/pin_controller.dart';

/// Phase of the change-PIN flow.
enum _ChangePhase { oldPin, newPin, confirmNewPin }

/// A full-screen PIN entry / setup / change page.
///
/// Shows 4 dot placeholders. As the user taps digits, the dots fill.
/// On 4 digits, auto-submits for verification.
/// Supports entry mode (unlock), setup mode (create new PIN),
/// change mode (verify old, then set new).
class PinEntryPage extends ConsumerStatefulWidget {
  /// If true, this page is for the shadow vault PIN (separate from main app PIN).
  final bool isShadowPin;

  const PinEntryPage({super.key, this.isShadowPin = false});

  @override
  ConsumerState<PinEntryPage> createState() => _PinEntryPageState();
}

class _PinEntryPageState extends ConsumerState<PinEntryPage> {
  // The active PIN buffer for whatever the user is typing now.
  final List<int> _pinBuffer = [];
  // For setup: store the first entry and compare on confirmation.
  final List<int> _confirmBuffer = [];
  // For change: store the old PIN so we can verify it.
  final List<int> _oldPinBuffer = [];
  String? _confirmError;

  // For setup only
  bool _showConfirm = false;

  // For change only
  _ChangePhase _changePhase = _ChangePhase.oldPin;

  bool _isLoading = false;

  // Cooldown timer
  int _cooldownSeconds = 0;

  @override
  void initState() {
    super.initState();
    // Only auto-initialize (check lock state) if we're on the entry screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pinState = ref.read(pinControllerProvider);
      if (pinState.screen == PinScreen.entry) {
        ref.read(pinControllerProvider.notifier).initialize();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pinState = ref.watch(pinControllerProvider);
    final theme = Theme.of(context);

    final showNumpad = switch (pinState.screen) {
      PinScreen.setup => true,
      PinScreen.change => true,
      PinScreen.entry => !pinState.isUnlocked,
    };

    return Scaffold(
      body: SafeArea(
        child: pinState.isUnlocked && pinState.screen == PinScreen.entry
            ? _buildUnlockedContent(theme)
            : _buildLockedContent(theme, pinState, showNumpad),
      ),
    );
  }

  // ── Unlocked (no PIN or just unlocked) ─────────────────────────

  Widget _buildUnlockedContent(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_open, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(l10n.pinAppUnlocked, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              ref.read(pinControllerProvider.notifier).lock();
            },
            child: Text(l10n.pinLockNow),
          ),
        ],
      ),
    );
  }

  // ── Locked (PIN entry / setup / change) ────────────────────────

  Widget _buildLockedContent(
    ThemeData theme,
    PinState pinState,
    bool showNumpad,
  ) {
    final l10n = AppLocalizations.of(context)!;

    // Determine title + instruction based on screen + step
    String title;
    String instruction;
    if (pinState.screen == PinScreen.entry) {
      title = widget.isShadowPin ? l10n.shadowVaultPinTitle : l10n.pinUnlockTitle;
      instruction = widget.isShadowPin ? l10n.shadowVaultPinEnter : l10n.pinEnterPin;
    } else if (pinState.screen == PinScreen.setup) {
      title = widget.isShadowPin ? l10n.shadowVaultPinSetupTitle : l10n.pinSetupTitle;
      instruction = _showConfirm
          ? (widget.isShadowPin ? l10n.shadowVaultPinConfirmInstruction : l10n.pinSetupConfirmInstruction)
          : (widget.isShadowPin ? l10n.shadowVaultPinSetupInstruction : l10n.pinSetupInstruction);
    } else {
      // PinScreen.change — 3-phase flow
      title = widget.isShadowPin ? l10n.shadowVaultPinChangeTitle : l10n.pinChangeTitle;
      instruction = switch (_changePhase) {
        _ChangePhase.oldPin       => widget.isShadowPin ? l10n.shadowVaultPinChangeCurrentInstruction : l10n.pinChangeCurrentInstruction,
        _ChangePhase.newPin       => widget.isShadowPin ? l10n.shadowVaultPinChangeNewInstruction : l10n.pinChangeNewInstruction,
        _ChangePhase.confirmNewPin => widget.isShadowPin ? l10n.shadowVaultPinChangeConfirmInstruction : l10n.pinChangeConfirmInstruction,
      };
    }

    return Column(
      children: [
        // App icon / header
        const Spacer(flex: 2),
        Icon(
          pinState.screen == PinScreen.entry
              ? Icons.lock_outline
              : Icons.lock_reset,
          size: 48,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          instruction,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 24),

        // 4-digit dot display
        _buildDotRow(theme),

        const SizedBox(height: 12),

        // Error text
        if (pinState.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              pinState.error!,
              style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),

        // Confirm error (setup/change mismatch)
        if (_confirmError != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _confirmError!,
              style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),

        // Remaining attempts info
        if (pinState.screen == PinScreen.entry && pinState.remainingAttempts > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.pinRemaining(pinState.remainingAttempts),
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ),

        // Cooldown indicator
        if (_cooldownSeconds > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.pinLockout(_cooldownSeconds),
              style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
            ),
          ),

        // Loading spinner
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),

        const Spacer(flex: 2),

        // Numpad
        if (showNumpad && _cooldownSeconds <= 0 && !_isLoading)
          _buildNumpad(theme),

        const SizedBox(height: 16),

        // Back / Cancel button for setup/change
        if (pinState.screen != PinScreen.entry)
          TextButton(
            onPressed: () {
              ref.read(pinControllerProvider.notifier).goToEntry();
              _resetState();
            },
            child: Text(l10n.cancel),
          ),

        const SizedBox(height: 24),
      ],
    );
  }

  // ── 4-digit dot row ───────────────────────────────────────────

  Widget _buildDotRow(ThemeData theme) {
    // Determine which buffer to display
    List<int> displayBuffer;
    if (ref.read(pinControllerProvider).screen == PinScreen.change) {
      displayBuffer = switch (_changePhase) {
        _ChangePhase.oldPin       => _pinBuffer,
        _ChangePhase.newPin       => _pinBuffer,
        _ChangePhase.confirmNewPin => _confirmBuffer,
      };
    } else {
      // entry or setup
      displayBuffer = _showConfirm ? _confirmBuffer : _pinBuffer;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        final filled = i < displayBuffer.length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? theme.colorScheme.primary : Colors.transparent,
            border: Border.all(
              color: filled ? theme.colorScheme.primary : Colors.grey.shade400,
              width: 2,
            ),
          ),
        );
      }),
    );
  }

  // ── Numeric keypad ────────────────────────────────────────────

  Widget _buildNumpad(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Column(
        children: [
          _buildNumpadRow(theme, ['1', '2', '3']),
          _buildNumpadRow(theme, ['4', '5', '6']),
          _buildNumpadRow(theme, ['7', '8', '9']),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(width: 64),
              _buildNumpadButton(theme, '0'),
              _numpadBackspaceButton(theme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumpadRow(ThemeData theme, List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((k) => _buildNumpadButton(theme, k)).toList(),
    );
  }

  Widget _buildNumpadButton(ThemeData theme, String digit) {
    return SizedBox(
      width: 64,
      height: 64,
      child: TextButton(
        onPressed: () => _onDigitPressed(digit),
        style: TextButton.styleFrom(
          shape: const CircleBorder(),
          foregroundColor: theme.colorScheme.onSurface,
          textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
        ),
        child: Text(digit),
      ),
    );
  }

  Widget _numpadBackspaceButton(ThemeData theme) {
    return SizedBox(
      width: 64,
      height: 64,
      child: TextButton(
        onPressed: _onBackspace,
        style: TextButton.styleFrom(
          shape: const CircleBorder(),
          foregroundColor: Colors.grey.shade600,
        ),
        child: const Icon(Icons.backspace_outlined, size: 22),
      ),
    );
  }

  // ── Digit / Backspace logic ────────────────────────────────────

  void _onDigitPressed(String digit) {
    ref.read(pinControllerProvider.notifier).clearError();
    setState(() => _confirmError = null);

    final buffer = _activeBuffer();
    if (buffer.length >= 4) return;

    buffer.add(int.parse(digit));
    setState(() {});

    // Auto-submit when we have 4 digits
    if (buffer.length == 4) {
      _onFullPinEntered();
    }
  }

  void _onBackspace() {
    final buffer = _activeBuffer();
    if (buffer.isNotEmpty) {
      buffer.removeLast();
      setState(() {});
    }
  }

  /// Returns the active buffer based on current screen and phase.
  List<int> _activeBuffer() {
    final screen = ref.read(pinControllerProvider).screen;
    if (screen == PinScreen.change) {
      return switch (_changePhase) {
        _ChangePhase.oldPin       => _pinBuffer,
        _ChangePhase.newPin       => _pinBuffer,
        _ChangePhase.confirmNewPin => _confirmBuffer,
      };
    }
    // entry or setup
    return _showConfirm ? _confirmBuffer : _pinBuffer;
  }

  // ── Completion handlers ───────────────────────────────────────

  void _onFullPinEntered() async {
    setState(() => _isLoading = true);

    final screen = ref.read(pinControllerProvider).screen;

    switch (screen) {
      case PinScreen.entry:
        await _handleEntrySubmit();
        break;
      case PinScreen.setup:
        _handleSetupSubmit();
        break;
      case PinScreen.change:
        await _handleChangeSubmit();
        break;
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _handleEntrySubmit() async {
    final pinStr = _pinBuffer.map((d) => d.toString()).join();
    await ref.read(pinControllerProvider.notifier).attemptUnlock(pinStr);
    if (!mounted) return;
    _pinBuffer.clear();
    final updated = ref.read(pinControllerProvider);
    if (updated.remainingAttempts <= 0) {
      _startCooldown();
    }
  }

  void _handleSetupSubmit() {
    if (!_showConfirm) {
      // First entry done — move to confirm
      _showConfirm = true;
    } else {
      // Both entries done — verify match
      final first = _pinBuffer.map((d) => d.toString()).join();
      final second = _confirmBuffer.map((d) => d.toString()).join();
      if (first != second) {
        setState(() {
          _confirmError = AppLocalizations.of(context)!.pinMismatch;
          _confirmBuffer.clear();
          _showConfirm = false;
        });
        return;
      }
      // Match — commit (async will be handled by caller)
      _commitSetup(first);
    }
  }

  Future<void> _commitSetup(String pin) async {
    if (widget.isShadowPin) {
      await ref.read(pinControllerProvider.notifier).setShadowPin(pin);
    } else {
      await ref.read(pinControllerProvider.notifier).setPin(pin);
    }
    if (!mounted) return;
    _resetState();
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _handleChangeSubmit() async {
    final l10n = AppLocalizations.of(context)!;

    switch (_changePhase) {
      case _ChangePhase.oldPin:
        // Verify old PIN (shadow-aware)
        final oldPinStr = _pinBuffer.map((d) => d.toString()).join();
        final valid = widget.isShadowPin
            ? await ref.read(pinServiceProvider).verifyPin(oldPinStr, space: PinSpace.shadow)
            : await ref.read(pinServiceProvider).verifyPin(oldPinStr);
        if (!mounted) return;
        if (!valid) {
          setState(() {
            _confirmError = l10n.pinCurrentPinIncorrect;
            _pinBuffer.clear();
          });
          return;
        }
        // Old PIN matches — move to "enter new PIN"
        _oldPinBuffer.clear();
        _oldPinBuffer.addAll(_pinBuffer);
        setState(() {
          _changePhase = _ChangePhase.newPin;
          _pinBuffer.clear();
          _confirmError = null;
        });

      case _ChangePhase.newPin:
        // New PIN entered — move to confirm
        setState(() {
          _changePhase = _ChangePhase.confirmNewPin;
          _confirmBuffer.clear();
        });

      case _ChangePhase.confirmNewPin:
        // Compare new PIN vs confirm
        final newPin = _pinBuffer.map((d) => d.toString()).join();
        final confirmPin = _confirmBuffer.map((d) => d.toString()).join();
        if (newPin != confirmPin) {
          setState(() {
            _confirmError = l10n.pinMismatch;
            _confirmBuffer.clear();
            _changePhase = _ChangePhase.newPin;
            _pinBuffer.clear();
          });
          return;
        }
        // Match — call controller with old PIN + new PIN
        final oldPin = _oldPinBuffer.map((d) => d.toString()).join();
        await ref.read(pinControllerProvider.notifier).changePin(oldPin, newPin);
        if (!mounted) return;
        _resetState();
        if (context.mounted) Navigator.of(context).pop();
    }
  }

  // ── Cooldown ──────────────────────────────────────────────────

  void _startCooldown() {
    _cooldownSeconds = 30;
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _cooldownSeconds--;
        if (_cooldownSeconds <= 0) {
          timer.cancel();
          ref.read(pinControllerProvider.notifier).clearError();
        }
      });
    });
  }

  // ── Helpers ───────────────────────────────────────────────────

  void _resetState() {
    _pinBuffer.clear();
    _confirmBuffer.clear();
    _oldPinBuffer.clear();
    _showConfirm = false;
    _changePhase = _ChangePhase.oldPin;
    _confirmError = null;
  }
}