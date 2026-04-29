import 'package:isar/isar.dart';
import '../../domain/entities/note.dart';

part 'note_model.g.dart';

@collection
class NoteModel {
  Id isarId = Isar.autoIncrement; // Use autoIncrement for Isar ID

  @Index(unique: true, replace: true)
  late String id; // UUID

  late String title;
  late String encryptedContent; // Stored encrypted

  @Index()
  late String vaultId; // '' = main space, 'shadow' = shadow vault

  late DateTime createdAt;
  late DateTime updatedAt;

  Note toEntity(String decryptedContent) {
    return Note(
      id: id,
      title: title,
      content: decryptedContent,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static NoteModel fromEntity(Note note, String encryptedContent, {String vaultId = ''}) {
    return NoteModel()
      ..id = note.id
      ..title = note.title
      ..encryptedContent = encryptedContent
      ..vaultId = vaultId
      ..createdAt = note.createdAt
      ..updatedAt = note.updatedAt;
  }
}
