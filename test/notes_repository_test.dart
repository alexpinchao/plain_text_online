import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plain_text_online/core/security/encryption_service.dart';
import 'package:plain_text_online/features/notes/data/datasources/isar_notes_datasource.dart';
import 'package:plain_text_online/features/notes/data/repositories/notes_repository_impl.dart';
import 'package:plain_text_online/features/notes/data/models/note_model.dart';
import 'package:plain_text_online/features/notes/domain/entities/note.dart';

class MockIsarNotesDataSource extends Mock implements IsarNotesDataSource {}
class MockEncryptionService extends Mock implements EncryptionService {}

void main() {
  setUpAll(() {
    registerFallbackValue(NoteModelFake());
  });

  group('NotesRepositoryImpl Tests', () {
    late NotesRepositoryImpl repository;
    late MockIsarNotesDataSource mockDataSource;
    late MockEncryptionService mockEncryptionService;

    setUp(() {
      mockDataSource = MockIsarNotesDataSource();
      mockEncryptionService = MockEncryptionService();
      repository = NotesRepositoryImpl(mockDataSource, mockEncryptionService);
    });

    test('getAllNotes should decrypt content and return entities', () async {
      final now = DateTime.now();
      final model = NoteModel()
        ..id = '1'
        ..title = 'Test'
        ..encryptedContent = 'encrypted'
        ..createdAt = now
        ..updatedAt = now;

      when(() => mockDataSource.getAllNotes()).thenAnswer((_) async => [model]);
      when(() => mockEncryptionService.decryptText('encrypted')).thenReturn('decrypted');

      final result = await repository.getAllNotes();

      expect(result.length, 1);
      expect(result.first.content, 'decrypted');
      expect(result.first.id, '1');
    });

    test('saveNote should encrypt content and save to datasource', () async {
      final now = DateTime.now();
      final note = Note(
        id: '1',
        title: 'Test',
        content: 'plain',
        createdAt: now,
        updatedAt: now,
      );

      when(() => mockEncryptionService.encryptText('plain')).thenReturn('encrypted');
      when(() => mockDataSource.saveNote(any())).thenAnswer((_) async {});

      await repository.saveNote(note);

      verify(() => mockEncryptionService.encryptText('plain')).called(1);
      verify(() => mockDataSource.saveNote(any())).called(1);
    });
  });
}

// Helper to allow 'any()' for NoteModel
class NoteModelFake extends Fake implements NoteModel {}
