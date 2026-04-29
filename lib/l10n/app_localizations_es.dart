// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Notepad Online';

  @override
  String get newNote => 'Nueva nota';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get settings => 'Ajustes';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get darkMode => 'Modo oscuro';

  @override
  String get lightMode => 'Modo claro';

  @override
  String get systemMode => 'Modo del sistema';

  @override
  String get language => 'Idioma';

  @override
  String get english => 'Inglés';

  @override
  String get spanish => 'Español';

  @override
  String get chinese => 'Chino simplificado';

  @override
  String get noNotes => 'Sin notas aún. ¡Crea una!';

  @override
  String get untitled => 'Sin título';

  @override
  String get confirmDelete => '¿Seguro que quieres eliminar esta nota?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'Aceptar';

  @override
  String get privacyPolicyContent =>
      'Esta aplicación almacena todas sus notas localmente en su dispositivo. Sus datos están encriptados usando AES-256 y solo se pueden leer dentro de esta aplicación. No compartimos sus datos con servicios externos o terceros.';

  @override
  String get selectNotes => 'Seleccionar notas';

  @override
  String get deleteSelected => 'Eliminar seleccionadas';

  @override
  String confirmDeleteMultiple(Object count) {
    return '¿Eliminar $count nota(s)?';
  }

  @override
  String notesDeleted(Object count) {
    return '$count nota(s) eliminadas';
  }

  @override
  String selectedCount(Object count) {
    return '$count seleccionadas';
  }

  @override
  String get appLock => 'Bloqueo de app';

  @override
  String get setPin => 'Establecer PIN';

  @override
  String get changePin => 'Cambiar PIN';

  @override
  String get removePin => 'Eliminar PIN';

  @override
  String get pinEnabled => 'Bloqueo PIN activado';

  @override
  String get pinDisabled => 'Bloqueo PIN desactivado';

  @override
  String get pinUnlockTitle => 'Notepad Online';

  @override
  String get pinEnterPin => 'Ingrese PIN';

  @override
  String get pinSetPin => 'Establecer PIN';

  @override
  String get pinConfirmPin => 'Confirmar PIN';

  @override
  String get pinEnterCurrentPin => 'Ingrese PIN actual';

  @override
  String get pinEnterNewPin => 'Ingrese nuevo PIN';

  @override
  String get pinConfirmNewPin => 'Confirmar nuevo PIN';

  @override
  String get pinTooManyAttempts => 'Demasiados intentos';

  @override
  String get pinMismatch => 'Los PIN no coinciden';

  @override
  String pinRemaining(Object attempts) {
    return '$attempts intento(s) restante(s)';
  }

  @override
  String pinLockout(Object seconds) {
    return 'Intente de nuevo en $seconds segundos';
  }

  @override
  String get pinAppUnlocked => 'App desbloqueada';

  @override
  String get pinLockNow => 'Bloquear ahora';

  @override
  String get pinCurrentPinIncorrect => 'El PIN actual es incorrecto';

  @override
  String get pinSetupTitle => 'Crear PIN';

  @override
  String get pinSetupInstruction => 'Ingrese un PIN de 4 dígitos';

  @override
  String get pinSetupConfirmInstruction =>
      'Vuelva a ingresar el PIN para confirmar';

  @override
  String get pinChangeTitle => 'Cambiar PIN';

  @override
  String get pinChangeCurrentInstruction => 'Ingrese el PIN actual';

  @override
  String get pinChangeNewInstruction => 'Ingrese un nuevo PIN de 4 dígitos';

  @override
  String get pinChangeConfirmInstruction => 'Confirme el nuevo PIN';

  @override
  String get pinSetupSuccess => 'PIN establecido correctamente';

  @override
  String get pinChangeSuccess => 'PIN cambiado correctamente';

  @override
  String get errorUnknown => 'Ocurrió un error desconocido';
}
