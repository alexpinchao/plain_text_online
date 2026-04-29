import 'dart:async';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/note_model.dart';

class IsarNotesDataSource {
  Isar? _db;
  final Completer<void> _initCompleter = Completer<void>();

  Future<Isar> get db async {
    if (_db != null) return _db!;
    if (!_initCompleter.isCompleted) {
      await _init();
    }
    return _db!;
  }

  Future<void> _init() async {
    if (_initCompleter.isCompleted) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      if (Isar.instanceNames.isEmpty) {
        _db = await Isar.open(
          [NoteModelSchema],
          directory: dir.path,
        );
      } else {
        _db = Isar.getInstance();
      }
      _initCompleter.complete();
    } catch (e) {
      _initCompleter.completeError(e);
    }
  }

  Future<List<NoteModel>> getAllNotes({String vaultId = ''}) async {
    final isar = await db;
    return isar.noteModels
        .where()
        .vaultIdEqualTo(vaultId)
        .sortByUpdatedAtDesc()
        .findAll();
  }

  Future<NoteModel?> getNoteById(String id, {String vaultId = ''}) async {
    final isar = await db;
    return isar.noteModels
        .filter()
        .vaultIdEqualTo(vaultId)
        .idEqualTo(id)
        .findFirst();
  }

  Future<void> saveNote(NoteModel model) async {
    final isar = await db;
    await isar.writeTxn(() async {
      final existing =
          await isar.noteModels.filter().idEqualTo(model.id).findFirst();
      if (existing != null) {
        model.isarId = existing.isarId;
      }
      await isar.noteModels.put(model);
    });
  }

  Future<void> deleteNote(String id, {String vaultId = ''}) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.noteModels
          .filter()
          .vaultIdEqualTo(vaultId)
          .idEqualTo(id)
          .deleteAll();
    });
  }

  Future<void> deleteNotes(List<String> ids, {String vaultId = ''}) async {
    final isar = await db;
    await isar.writeTxn(() async {
      for (final id in ids) {
        await isar.noteModels
            .filter()
            .vaultIdEqualTo(vaultId)
            .idEqualTo(id)
            .deleteAll();
      }
    });
  }
}