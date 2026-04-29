import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:plain_text_online/core/di/providers.dart';
import 'package:plain_text_online/features/notes/domain/entities/note.dart';
import 'package:plain_text_online/features/notes/domain/repositories/notes_repository.dart';
import 'package:plain_text_online/features/notes/presentation/pages/notes_page.dart';
import 'package:plain_text_online/l10n/app_localizations.dart';

void main() {
  testWidgets('Shows notes screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notesRepositoryProvider.overrideWithValue(_FakeNotesRepository()),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('es'),
            Locale('zh'),
          ],
          home: const NotesPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(NotesPage), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}

class _FakeNotesRepository implements NotesRepository {
  @override
  Future<void> deleteNote(String id, {String vaultId = ''}) async {}

  @override
  Future<void> deleteNotes(List<String> ids, {String vaultId = ''}) async {}

  @override
  Future<List<Note>> getAllNotes({String vaultId = ''}) async => [];

  @override
  Future<Note?> getNoteById(String id, {String vaultId = ''}) async => null;

  @override
  Future<void> saveNote(Note note, {String vaultId = ''}) async {}
}
