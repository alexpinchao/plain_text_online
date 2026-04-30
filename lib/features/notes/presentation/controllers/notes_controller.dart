import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';

class NotesController extends StateNotifier<AsyncValue<List<Note>>> {
  final NotesRepository _repository;
  final String _vaultId;

  NotesController(this._repository, {String vaultId = ''})
      : _vaultId = vaultId,
        super(const AsyncValue.loading()) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    state = const AsyncValue.loading();
    try {
      final notes = await _repository.getAllNotes(vaultId: _vaultId);
      state = AsyncValue.data(notes);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<String> saveNote({
    String? id,
    required String title,
    required String content,
  }) async {
    final now = DateTime.now();
    final existingNote = id != null
        ? state.value?.firstWhereOrNull((n) => n.id == id)
        : null;
    final createdAt = existingNote?.createdAt ?? now;

    final noteId = id ?? const Uuid().v4();
    final note = Note(
      id: noteId,
      title: title,
      content: content,
      createdAt: createdAt,
      updatedAt: now,
    );

    try {
      await _repository.saveNote(note, vaultId: _vaultId);
      await loadNotes();
      return noteId;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _repository.deleteNote(id, vaultId: _vaultId);
      await loadNotes();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteNotes(List<String> ids) async {
    try {
      await _repository.deleteNotes(ids, vaultId: _vaultId);
      await loadNotes();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}