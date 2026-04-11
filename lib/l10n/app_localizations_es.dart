// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Bloc de Notas Online';

  @override
  String get newNote => 'Nueva Nota';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get settings => 'Ajustes';

  @override
  String get privacyPolicy => 'Política de Privacidad';

  @override
  String get darkMode => 'Modo Oscuro';

  @override
  String get lightMode => 'Modo Claro';

  @override
  String get systemMode => 'Modo del Sistema';

  @override
  String get language => 'Idioma';

  @override
  String get english => 'Inglés';

  @override
  String get spanish => 'Español';

  @override
  String get chinese => 'Chino Simplificado';

  @override
  String get noNotes => 'Aún no hay notas. ¡Crea una!';

  @override
  String get untitled => 'Sin título';

  @override
  String get confirmDelete =>
      '¿Estás seguro de que quieres eliminar esta nota?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'Aceptar';

  @override
  String get privacyPolicyContent =>
      'Esta aplicación almacena todas tus notas localmente en tu dispositivo. Tus datos están cifrados mediante AES-256 y solo son legibles dentro de esta aplicación. No compartimos tus datos con ningún servicio externo ni terceros.';
}
