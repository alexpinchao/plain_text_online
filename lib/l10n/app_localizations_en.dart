// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Notepad Online';

  @override
  String get newNote => 'New Note';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get settings => 'Settings';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get systemMode => 'System Mode';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Spanish';

  @override
  String get chinese => 'Simplified Chinese';

  @override
  String get noNotes => 'No notes yet. Create one!';

  @override
  String get untitled => 'Untitled';

  @override
  String get confirmDelete => 'Are you sure you want to delete this note?';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get privacyPolicyContent =>
      'This application stores all your notes locally on your device. Your data is encrypted using AES-256 and is only readable within this app. We do not share your data with any external services or third parties.';

  @override
  String get selectNotes => 'Select notes';

  @override
  String get deleteSelected => 'Delete selected';

  @override
  String confirmDeleteMultiple(Object count) {
    return 'Delete $count note(s)?';
  }

  @override
  String notesDeleted(Object count) {
    return '$count note(s) deleted';
  }

  @override
  String selectedCount(Object count) {
    return '$count selected';
  }
}
