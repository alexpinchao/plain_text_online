import '../entities/note.dart';

abstract class NotesRepository {
  Future<List<Note>> getAllNotes({String vaultId = ''});
  Future<Note?> getNoteById(String id, {String vaultId = ''});
  Future<void> saveNote(Note note, {String vaultId = ''});
  Future<void> deleteNote(String id, {String vaultId = ''});
  Future<void> deleteNotes(List<String> ids, {String vaultId = ''});
}
