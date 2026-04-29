import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plain_text_online/l10n/app_localizations.dart';
import 'dart:async';
import '../../../../core/di/providers.dart';

class NoteEditorPage extends ConsumerStatefulWidget {
  final bool isShadowVault;

  const NoteEditorPage({super.key, this.isShadowVault = false});

  @override
  ConsumerState<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends ConsumerState<NoteEditorPage> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  Timer? _autoSaveTimer;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    final note = widget.isShadowVault
        ? ref.read(shadowSelectedNoteProvider)
        : ref.read(selectedNoteProvider);
    _titleController = TextEditingController(text: note?.title ?? '');
    _contentController = TextEditingController(text: note?.content ?? '');

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(seconds: 2), _save);
  }

  Future<void> _save() async {
    if (_isDisposed) return;
    final note = widget.isShadowVault
        ? ref.read(shadowSelectedNoteProvider)
        : ref.read(selectedNoteProvider);
    final title = _titleController.text;
    final content = _contentController.text;

    if (title.isEmpty && content.isEmpty) return;

    final controller = widget.isShadowVault
        ? ref.read(shadowNotesControllerProvider.notifier)
        : ref.read(notesControllerProvider.notifier);
    await controller.saveNote(
      id: note?.id,
      title: title,
      content: content,
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _autoSaveTimer?.cancel();
    _titleController.removeListener(_onTextChanged);
    _contentController.removeListener(_onTextChanged);
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final note = widget.isShadowVault
        ? ref.watch(shadowSelectedNoteProvider)
        : ref.watch(selectedNoteProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(note == null ? l10n.newNote : l10n.appTitle),
        actions: [
          if (note != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: l10n.untitled,
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: '...',
                ),
                style: const TextStyle(fontSize: 18, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.confirmDelete),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final noteId = ref.read(selectedNoteIdProvider);
      if (noteId != null) {
        final controller = widget.isShadowVault
            ? ref.read(shadowNotesControllerProvider.notifier)
            : ref.read(notesControllerProvider.notifier);
        await controller.deleteNote(noteId);
        if (!context.mounted) return;
        Navigator.pop(context);
      }
    }
  }
}