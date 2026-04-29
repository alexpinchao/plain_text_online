import 'package:collection/collection.dart';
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
    final existingNote = id != null
        ? state.value?.firstWhereOrNull((n) => n.id == id)
        : null;
    final createdAt = existingNote?.createdAt ?? now;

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

  Future<void> deleteNotes(List<String> ids) async {
    try {
      await _repository.deleteNotes(ids);
      await loadNotes();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}