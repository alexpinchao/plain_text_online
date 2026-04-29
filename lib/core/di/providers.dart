import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../security/encryption_service.dart';
import '../../features/notes/data/datasources/isar_notes_datasource.dart';
import '../../features/notes/data/repositories/notes_repository_impl.dart';
import '../../features/notes/domain/repositories/notes_repository.dart';
import '../../features/notes/presentation/controllers/notes_controller.dart';
import '../../features/notes/domain/entities/note.dart';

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
final notesControllerProvider = StateNotifierProvider<NotesController, AsyncValue<List<Note>>>((ref) {
  final repository = ref.watch(notesRepositoryProvider);
  return NotesController(repository);
});

// Selected note (for editing)
final selectedNoteIdProvider = StateProvider<String?>((ref) => null);

final selectedNoteProvider = Provider<Note?>((ref) {
  final notes = ref.watch(notesControllerProvider).value ?? [];
  final selectedId = ref.watch(selectedNoteIdProvider);
  if (selectedId == null) return null;
  return notes.where((n) => n.id == selectedId).firstOrNull;
});

// Multi-selection (for batch delete)
final selectedNoteIdsProvider = StateProvider<Set<String>>((ref) => {});
