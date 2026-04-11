import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';

class NotesController extends StateNotifier<AsyncValue<List<Note>>> {
  final NotesRepository _repository;

  NotesController(this._repository) : super(const AsyncValue.loading()) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    state = const AsyncValue.loading();
    try {
      final notes = await _repository.getAllNotes();
      state = AsyncValue.data(notes);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> saveNote({
    String? id,
    required String title,
    required String content,
  }) async {
    final now = DateTime.now();
    DateTime createdAt = now;
    if (id != null) {
      final current = state.value;
      if (current != null) {
        for (final n in current) {
          if (n.id == id) {
            createdAt = n.createdAt;
            break;
          }
        }
      }
    }
    final note = Note(
      id: id ?? const Uuid().v4(),
      title: title,
      content: content,
      createdAt: createdAt,
      updatedAt: now,
    );

    try {
      await _repository.saveNote(note);
      await loadNotes();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _repository.deleteNote(id);
      await loadNotes();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
