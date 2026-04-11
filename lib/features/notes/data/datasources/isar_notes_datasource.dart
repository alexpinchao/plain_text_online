import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/note_model.dart';

class IsarNotesDataSource {
  late Future<Isar> db;

  IsarNotesDataSource() {
    db = _openDB();
  }

  Future<Isar> _openDB() async {
    final dir = await getApplicationDocumentsDirectory();
    if (Isar.instanceNames.isEmpty) {
      return await Isar.open(
        [NoteModelSchema],
        directory: dir.path,
      );
    }
    return Isar.getInstance()!;
  }

  Future<List<NoteModel>> getAllNotes() async {
    final isar = await db;
    return await isar.noteModels.where().sortByUpdatedAtDesc().findAll();
  }

  Future<NoteModel?> getNoteById(String id) async {
    final isar = await db;
    return await isar.noteModels.filter().idEqualTo(id).findFirst();
  }

  Future<void> saveNote(NoteModel model) async {
    final isar = await db;
    await isar.writeTxn(() async {
      // Find existing note by UUID to get its isarId
      final existing = await isar.noteModels.filter().idEqualTo(model.id).findFirst();
      if (existing != null) {
        model.isarId = existing.isarId;
      }
      await isar.noteModels.put(model);
    });
  }

  Future<void> deleteNote(String id) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.noteModels.filter().idEqualTo(id).deleteAll();
    });
  }
}
