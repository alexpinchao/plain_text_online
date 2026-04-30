// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Encrypted Notes';

  @override
  String get settings => 'Ajustes';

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
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get noNotes => 'Sin notas aún. ¡Crea una!';

  @override
  String get untitled => 'Sin título';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get confirmDelete => '¿Seguro que quieres eliminar esta nota?';

  @override
  String get confirmDeleteMessage =>
      'Are you sure you want to delete this note?';

  @override
  String confirmDeleteMultiple(Object count) {
    return '¿Eliminar $count nota(s)?';
  }

  @override
  String selectedCount(Object count) {
    return '$count seleccionadas';
  }

  @override
  String get noteEditorTitle => 'Note';

  @override
  String get appLock => 'Bloqueo de app';

  @override
  String get pinEnabled => 'Bloqueo PIN activado';

  @override
  String get pinDisabled => 'Bloqueo PIN desactivado';

  @override
  String get setPin => 'Establecer PIN';

  @override
  String get changePin => 'Cambiar PIN';

  @override
  String get removePin => 'Eliminar PIN';

  @override
  String get pinSetupSuccess => 'PIN establecido correctamente';

  @override
  String get pinChangeSuccess => 'PIN cambiado correctamente';

  @override
  String get pinUnlockTitle => 'Encrypted Notes';

  @override
  String get pinSetupTitle => 'Crear PIN';

  @override
  String get pinChangeTitle => 'Cambiar PIN';

  @override
  String get pinEnterPin => 'Ingrese PIN';

  @override
  String get pinSetupInstruction => 'Ingrese un PIN de 4 dígitos';

  @override
  String get pinSetupConfirmInstruction =>
      'Vuelva a ingresar el PIN para confirmar';

  @override
  String get pinChangeCurrentInstruction => 'Ingrese el PIN actual';

  @override
  String get pinChangeNewInstruction => 'Ingrese un nuevo PIN de 4 dígitos';

  @override
  String get pinChangeConfirmInstruction => 'Confirme el nuevo PIN';

  @override
  String get pinMismatch => 'Los PIN no coinciden';

  @override
  String get pinAppUnlocked => 'App desbloqueada';

  @override
  String get pinLockNow => 'Bloquear ahora';

  @override
  String get pinCurrentPinIncorrect => 'El PIN actual es incorrecto';

  @override
  String pinRemaining(Object attempts) {
    return '$attempts intento(s) restante(s)';
  }

  @override
  String pinLockout(Object seconds) {
    return 'Intente de nuevo en $seconds segundos';
  }

  @override
  String get newNote => 'Nueva nota';

  @override
  String get privacyPolicyContent =>
      'Esta aplicación almacena todas sus notas localmente en su dispositivo. Sus datos están encriptados usando AES-256 y solo se pueden leer dentro de esta aplicación. No compartimos sus datos con servicios externos o terceros.';

  @override
  String get errorUnknown => 'Ocurrió un error desconocido';

  @override
  String get shadowVault => 'Bóveda Oculta';

  @override
  String get shadowVaultEnabled => 'Bóveda Oculta activada';

  @override
  String get shadowVaultDisabled => 'Bóveda Oculta desactivada';

  @override
  String get shadowVaultSetupSuccess =>
      'PIN de Bóveda Oculta establecido correctamente';

  @override
  String get shadowVaultChangeSuccess =>
      'PIN de Bóveda Oculta cambiado correctamente';

  @override
  String get shadowVaultRemoved => 'Bóveda Oculta eliminada';

  @override
  String get enableShadowVault => 'Activar Bóveda Oculta';

  @override
  String get disableShadowVault => 'Eliminar Bóveda Oculta';

  @override
  String get shadowVaultPinTitle => 'Bóveda Oculta';

  @override
  String get shadowVaultPinEnter => 'Ingrese PIN de Bóveda Oculta';

  @override
  String get shadowVaultPinSetupTitle => 'Establecer PIN de Bóveda Oculta';

  @override
  String get shadowVaultPinSetupInstruction =>
      'Ingrese un PIN de 4 dígitos para la Bóveda Oculta';

  @override
  String get shadowVaultPinConfirmInstruction =>
      'Confirme el PIN de Bóveda Oculta';

  @override
  String get shadowVaultPinChangeTitle => 'Cambiar PIN de Bóveda Oculta';

  @override
  String get shadowVaultPinChangeCurrentInstruction =>
      'Ingrese el PIN actual de Bóveda Oculta';

  @override
  String get shadowVaultPinChangeNewInstruction =>
      'Ingrese un nuevo PIN de Bóveda Oculta';

  @override
  String get shadowVaultPinChangeConfirmInstruction =>
      'Confirme el nuevo PIN de Bóveda Oculta';
}
