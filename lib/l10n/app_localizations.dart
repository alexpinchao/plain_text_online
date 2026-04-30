import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Notes'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightMode;

  /// No description provided for @systemMode.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @chinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get chinese;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get noNotes;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note?'**
  String get confirmDelete;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this note?'**
  String get confirmDeleteMessage;

  /// No description provided for @confirmDeleteMultiple.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} notes?'**
  String confirmDeleteMultiple(Object count);

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(Object count);

  /// No description provided for @noteEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteEditorTitle;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App Lock'**
  String get appLock;

  /// No description provided for @pinEnabled.
  ///
  /// In en, this message translates to:
  /// **'PIN enabled'**
  String get pinEnabled;

  /// No description provided for @pinDisabled.
  ///
  /// In en, this message translates to:
  /// **'PIN removed'**
  String get pinDisabled;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get setPin;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @removePin.
  ///
  /// In en, this message translates to:
  /// **'Remove PIN'**
  String get removePin;

  /// No description provided for @pinSetupSuccess.
  ///
  /// In en, this message translates to:
  /// **'PIN set successfully'**
  String get pinSetupSuccess;

  /// No description provided for @pinChangeSuccess.
  ///
  /// In en, this message translates to:
  /// **'PIN changed successfully'**
  String get pinChangeSuccess;

  /// No description provided for @pinUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Notes'**
  String get pinUnlockTitle;

  /// No description provided for @pinSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get pinSetupTitle;

  /// No description provided for @pinChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get pinChangeTitle;

  /// No description provided for @pinEnterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get pinEnterPin;

  /// No description provided for @pinSetupInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter a 4-digit PIN'**
  String get pinSetupInstruction;

  /// No description provided for @pinSetupConfirmInstruction.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get pinSetupConfirmInstruction;

  /// No description provided for @pinChangeCurrentInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter current PIN'**
  String get pinChangeCurrentInstruction;

  /// No description provided for @pinChangeNewInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter new PIN'**
  String get pinChangeNewInstruction;

  /// No description provided for @pinChangeConfirmInstruction.
  ///
  /// In en, this message translates to:
  /// **'Confirm new PIN'**
  String get pinChangeConfirmInstruction;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get pinMismatch;

  /// No description provided for @pinAppUnlocked.
  ///
  /// In en, this message translates to:
  /// **'App unlocked'**
  String get pinAppUnlocked;

  /// No description provided for @pinLockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get pinLockNow;

  /// No description provided for @pinCurrentPinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Current PIN is incorrect'**
  String get pinCurrentPinIncorrect;

  /// No description provided for @pinRemaining.
  ///
  /// In en, this message translates to:
  /// **'{attempts} attempts remaining'**
  String pinRemaining(Object attempts);

  /// No description provided for @pinLockout.
  ///
  /// In en, this message translates to:
  /// **'Locked out. Try again in {seconds}s'**
  String pinLockout(Object seconds);

  /// No description provided for @newNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get newNote;

  /// No description provided for @privacyPolicyContent.
  ///
  /// In en, this message translates to:
  /// **'This application stores all your notes locally on your device. Your data is encrypted using AES-256 and can only be read within this application. We do not share your data with external services or third parties.'**
  String get privacyPolicyContent;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorUnknown;

  /// No description provided for @shadowVault.
  ///
  /// In en, this message translates to:
  /// **'Shadow Vault'**
  String get shadowVault;

  /// No description provided for @shadowVaultEnabled.
  ///
  /// In en, this message translates to:
  /// **'Shadow Vault enabled'**
  String get shadowVaultEnabled;

  /// No description provided for @shadowVaultDisabled.
  ///
  /// In en, this message translates to:
  /// **'Shadow Vault disabled'**
  String get shadowVaultDisabled;

  /// No description provided for @shadowVaultSetupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Shadow Vault PIN set successfully'**
  String get shadowVaultSetupSuccess;

  /// No description provided for @shadowVaultChangeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Shadow Vault PIN changed successfully'**
  String get shadowVaultChangeSuccess;

  /// No description provided for @shadowVaultRemoved.
  ///
  /// In en, this message translates to:
  /// **'Shadow Vault removed'**
  String get shadowVaultRemoved;

  /// No description provided for @enableShadowVault.
  ///
  /// In en, this message translates to:
  /// **'Enable Shadow Vault'**
  String get enableShadowVault;

  /// No description provided for @disableShadowVault.
  ///
  /// In en, this message translates to:
  /// **'Remove Shadow Vault'**
  String get disableShadowVault;

  /// No description provided for @shadowVaultPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Shadow Vault'**
  String get shadowVaultPinTitle;

  /// No description provided for @shadowVaultPinEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter Shadow Vault PIN'**
  String get shadowVaultPinEnter;

  /// No description provided for @shadowVaultPinSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Shadow Vault PIN'**
  String get shadowVaultPinSetupTitle;

  /// No description provided for @shadowVaultPinSetupInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter a 4-digit PIN for the Shadow Vault'**
  String get shadowVaultPinSetupInstruction;

  /// No description provided for @shadowVaultPinConfirmInstruction.
  ///
  /// In en, this message translates to:
  /// **'Confirm Shadow Vault PIN'**
  String get shadowVaultPinConfirmInstruction;

  /// No description provided for @shadowVaultPinChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Shadow Vault PIN'**
  String get shadowVaultPinChangeTitle;

  /// No description provided for @shadowVaultPinChangeCurrentInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter current Shadow Vault PIN'**
  String get shadowVaultPinChangeCurrentInstruction;

  /// No description provided for @shadowVaultPinChangeNewInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter new Shadow Vault PIN'**
  String get shadowVaultPinChangeNewInstruction;

  /// No description provided for @shadowVaultPinChangeConfirmInstruction.
  ///
  /// In en, this message translates to:
  /// **'Confirm new Shadow Vault PIN'**
  String get shadowVaultPinChangeConfirmInstruction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
