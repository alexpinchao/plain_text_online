import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../datasources/isar_notes_datasource.dart';
import '../../../../core/security/encryption_service.dart';
import '../models/note_model.dart';

class NotesRepositoryImpl implements NotesRepository {
  final IsarNotesDataSource _dataSource;
  final EncryptionService _encryptionService;

  NotesRepositoryImpl(this._dataSource, this._encryptionService);

  @override
  Future<List<Note>> getAllNotes({String vaultId = ''}) async {
    final models = await _dataSource.getAllNotes(vaultId: vaultId);
    return models.map((model) {
      final decrypted = _encryptionService.decryptText(model.encryptedContent);
      return model.toEntity(decrypted);
    }).toList();
  }

  @override
  Future<Note?> getNoteById(String id, {String vaultId = ''}) async {
    final model = await _dataSource.getNoteById(id, vaultId: vaultId);
    if (model == null) return null;
    final decrypted = _encryptionService.decryptText(model.encryptedContent);
    return model.toEntity(decrypted);
  }

  @override
  Future<void> saveNote(Note note, {String vaultId = ''}) async {
    final encrypted = _encryptionService.encryptText(note.content);
    final model = NoteModel.fromEntity(note, encrypted, vaultId: vaultId);
    await _dataSource.saveNote(model);
  }

  @override
  Future<void> deleteNote(String id, {String vaultId = ''}) async {
    await _dataSource.deleteNote(id, vaultId: vaultId);
  }

  @override
  Future<void> deleteNotes(List<String> ids, {String vaultId = ''}) async {
    await _dataSource.deleteNotes(ids, vaultId: vaultId);
  }
}