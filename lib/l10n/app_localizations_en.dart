// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Encrypted Notes';

  @override
  String get settings => 'Settings';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light';

  @override
  String get systemMode => 'System';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Spanish';

  @override
  String get chinese => 'Chinese';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get noNotes => 'No notes yet';

  @override
  String get untitled => 'Untitled';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get confirmDelete => 'Delete note?';

  @override
  String get confirmDeleteMessage =>
      'Are you sure you want to delete this note?';

  @override
  String confirmDeleteMultiple(Object count) {
    return 'Delete $count notes?';
  }

  @override
  String selectedCount(Object count) {
    return '$count selected';
  }

  @override
  String get noteEditorTitle => 'Note';

  @override
  String get appLock => 'App Lock';

  @override
  String get pinEnabled => 'PIN enabled';

  @override
  String get pinDisabled => 'PIN removed';

  @override
  String get setPin => 'Set a PIN';

  @override
  String get changePin => 'Change PIN';

  @override
  String get removePin => 'Remove PIN';

  @override
  String get pinSetupSuccess => 'PIN set successfully';

  @override
  String get pinChangeSuccess => 'PIN changed successfully';

  @override
  String get pinUnlockTitle => 'Encrypted Notes';

  @override
  String get pinSetupTitle => 'Set PIN';

  @override
  String get pinChangeTitle => 'Change PIN';

  @override
  String get pinEnterPin => 'Enter your PIN';

  @override
  String get pinSetupInstruction => 'Enter a 4-digit PIN';

  @override
  String get pinSetupConfirmInstruction => 'Confirm your PIN';

  @override
  String get pinChangeCurrentInstruction => 'Enter current PIN';

  @override
  String get pinChangeNewInstruction => 'Enter new PIN';

  @override
  String get pinChangeConfirmInstruction => 'Confirm new PIN';

  @override
  String get pinMismatch => 'PINs do not match';

  @override
  String get pinAppUnlocked => 'App unlocked';

  @override
  String get pinLockNow => 'Lock now';

  @override
  String get pinCurrentPinIncorrect => 'Current PIN is incorrect';

  @override
  String pinRemaining(Object attempts) {
    return '$attempts attempts remaining';
  }

  @override
  String pinLockout(Object seconds) {
    return 'Locked out. Try again in ${seconds}s';
  }

  @override
  String get newNote => 'New note';

  @override
  String get privacyPolicyContent =>
      'This application stores all your notes locally on your device. Your data is encrypted using AES-256 and can only be read within this application. We do not share your data with external services or third parties.';

  @override
  String get errorUnknown => 'Something went wrong';

  @override
  String get shadowVault => 'Shadow Vault';

  @override
  String get shadowVaultEnabled => 'Shadow Vault enabled';

  @override
  String get shadowVaultDisabled => 'Shadow Vault disabled';

  @override
  String get shadowVaultSetupSuccess => 'Shadow Vault PIN set successfully';

  @override
  String get shadowVaultChangeSuccess =>
      'Shadow Vault PIN changed successfully';

  @override
  String get shadowVaultRemoved => 'Shadow Vault removed';

  @override
  String get enableShadowVault => 'Enable Shadow Vault';

  @override
  String get disableShadowVault => 'Remove Shadow Vault';

  @override
  String get shadowVaultPinTitle => 'Shadow Vault';

  @override
  String get shadowVaultPinEnter => 'Enter Shadow Vault PIN';

  @override
  String get shadowVaultPinSetupTitle => 'Set Shadow Vault PIN';

  @override
  String get shadowVaultPinSetupInstruction =>
      'Enter a 4-digit PIN for the Shadow Vault';

  @override
  String get shadowVaultPinConfirmInstruction => 'Confirm Shadow Vault PIN';

  @override
  String get shadowVaultPinChangeTitle => 'Change Shadow Vault PIN';

  @override
  String get shadowVaultPinChangeCurrentInstruction =>
      'Enter current Shadow Vault PIN';

  @override
  String get shadowVaultPinChangeNewInstruction => 'Enter new Shadow Vault PIN';

  @override
  String get shadowVaultPinChangeConfirmInstruction =>
      'Confirm new Shadow Vault PIN';
}
