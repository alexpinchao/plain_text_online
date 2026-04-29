import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plain_text_online/l10n/app_localizations.dart';
import '../../../../core/di/providers.dart';
import '../pages/note_editor_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';

class NotesPage extends ConsumerWidget {
  /// When true, this page shows notes scoped to the shadow vault.
  final bool isShadowVault;

  const NotesPage({super.key, this.isShadowVault = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(
      isShadowVault ? shadowNotesControllerProvider : notesControllerProvider,
    );
    final selectedIds = ref.watch(selectedNoteIdsProvider);
    final l10n = AppLocalizations.of(context)!;
    final isSelectMode = selectedIds.isNotEmpty;
    final pinState = ref.watch(pinControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: isSelectMode
            ? Text(l10n.selectedCount(selectedIds.length))
            : Text(l10n.appTitle),
        leading: isSelectMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  ref.read(selectedNoteIdsProvider.notifier).state = {};
                },
              )
            : null,
        actions: [
          if (isSelectMode)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: selectedIds.isEmpty
                  ? null
                  : () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(l10n.confirmDeleteMultiple(selectedIds.length)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(l10n.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(l10n.delete),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && selectedIds.isNotEmpty) {
                        final controller = isShadowVault
                            ? ref.read(shadowNotesControllerProvider.notifier)
                            : ref.read(notesControllerProvider.notifier);
                        controller.deleteNotes(selectedIds.toList());
                        ref.read(selectedNoteIdsProvider.notifier).state = {};
                      }
                    },
            ),
          if (!isSelectMode) ...[
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                );
              },
            ),
            if (pinState.isUnlocked)
              IconButton(
                icon: const Icon(Icons.lock_outline),
                tooltip: l10n.pinLockNow,
                onPressed: () {
                  ref.read(pinControllerProvider.notifier).lock();
                },
              ),
          ],
        ],
      ),
      body: notesAsync.when(
        data: (notes) {
          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note_alt_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(l10n.noNotes, style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              final isSelected = selectedIds.contains(note.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: isSelectMode
                      ? Icon(
                          isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                          color: isSelected ? Theme.of(context).colorScheme.primary : null,
                        )
                      : null,
                  title: Text(
                    note.title.isEmpty ? l10n.untitled : note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    note.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  selected: isSelected,
                  onTap: () {
                    if (isSelectMode) {
                      final notifier = ref.read(selectedNoteIdsProvider.notifier);
                      final updated = Set<String>.from(notifier.state);
                      if (isSelected) {
                        updated.remove(note.id);
                      } else {
                        updated.add(note.id);
                      }
                      notifier.state = updated;
                    } else {
                      ref.read(selectedNoteIdProvider.notifier).state = note.id;
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => NoteEditorPage(isShadowVault: isShadowVault)),
                      );
                    }
                  },
                  onLongPress: () {
                    if (!isSelectMode) {
                      final notifier = ref.read(selectedNoteIdsProvider.notifier);
                      notifier.state = {note.id};
                    }
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: isSelectMode
          ? null
          : FloatingActionButton(
              onPressed: () {
                ref.read(selectedNoteIdProvider.notifier).state = null;
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => NoteEditorPage(isShadowVault: isShadowVault)),
                );
              },
              child: const Icon(Icons.add),
            ),
    );
  }
}