import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../security/encryption_service.dart';
import '../security/pin_service.dart';
import '../../features/notes/data/datasources/isar_notes_datasource.dart';
import '../../features/notes/data/repositories/notes_repository_impl.dart';
import '../../features/notes/domain/repositories/notes_repository.dart';
import '../../features/notes/presentation/controllers/notes_controller.dart';
import '../../features/notes/domain/entities/note.dart';
import '../../features/pin/presentation/controllers/pin_controller.dart';

// Security
final encryptionServiceProvider = Provider<EncryptionService>((ref) {
  return EncryptionService();
});

// Data Sources
final isarNotesDataSourceProvider = Provider<IsarNotesDataSource>((ref) {
  return IsarNotesDataSource();
});

// Repositories
final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  final dataSource = ref.watch(isarNotesDataSourceProvider);
  final encryptionService = ref.watch(encryptionServiceProvider);
  return NotesRepositoryImpl(dataSource, encryptionService);
});

// Controllers
final notesControllerProvider =
    StateNotifierProvider<NotesController, AsyncValue<List<Note>>>((ref) {
  final repository = ref.watch(notesRepositoryProvider);
  return NotesController(repository);
});

/// Shadow vault notes controller — loads/stores notes with vaultId='shadow'.
final shadowNotesControllerProvider =
    StateNotifierProvider<NotesController, AsyncValue<List<Note>>>((ref) {
  final repository = ref.watch(notesRepositoryProvider);
  return NotesController(repository, vaultId: 'shadow');
});

// Selected note (for editing)
final selectedNoteIdProvider = StateProvider<String?>((ref) => null);

final selectedNoteProvider = Provider<Note?>((ref) {
  final notes = ref.watch(notesControllerProvider).value ?? [];
  final selectedId = ref.watch(selectedNoteIdProvider);
  if (selectedId == null) return null;
  return notes.where((n) => n.id == selectedId).firstOrNull;
});

/// Shadow vault selected note provider.
final shadowSelectedNoteProvider = Provider<Note?>((ref) {
  final notes = ref.watch(shadowNotesControllerProvider).value ?? [];
  final selectedId = ref.watch(selectedNoteIdProvider);
  if (selectedId == null) return null;
  return notes.where((n) => n.id == selectedId).firstOrNull;
});

// Multi-selection (for batch delete)
final selectedNoteIdsProvider = StateProvider<Set<String>>((ref) => {});

// PIN lock
final pinServiceProvider = Provider<PinService>((ref) {
  return PinService();
});

/// Whether a PIN has been configured.
/// Invalidated after any set/change/remove operation.
final isPinSetProvider = FutureProvider<bool>((ref) {
  final pinService = ref.watch(pinServiceProvider);
  return pinService.isPinSet();
});

/// Whether a Shadow PIN has been configured.
final isShadowPinSetProvider = FutureProvider<bool>((ref) {
  final pinService = ref.watch(pinServiceProvider);
  return pinService.isPinSet(space: PinSpace.shadow);
});

final pinControllerProvider =
    StateNotifierProvider<PinController, PinState>((ref) {
  final pinService = ref.watch(pinServiceProvider);
  return PinController(pinService);
});