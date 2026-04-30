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
  /// ID captured after the first save so subsequent auto-saves update the same note.
  String? _savedNoteId;

  /// Tracks whether the user has entered any meaningful content (non-empty title or content).
  /// This prevents auto-saving empty notes and allows free exit when nothing was written.
  bool _hasContent = false;

  /// The original note when opened, used to detect if anything changed.
  String _originalTitle = '';
  String _originalContent = '';

  @override
  void initState() {
    super.initState();
    final note = widget.isShadowVault
        ? ref.read(shadowSelectedNoteProvider)
        : ref.read(selectedNoteProvider);
    _titleController = TextEditingController(text: note?.title ?? '');
    _contentController = TextEditingController(text: note?.content ?? '');
    _savedNoteId = note?.id;
    _originalTitle = note?.title ?? '';
    _originalContent = note?.content ?? '';

    // Determine initial _hasContent state
    _hasContent = _savedNoteId != null ||
        _titleController.text.isNotEmpty ||
        _contentController.text.isNotEmpty;

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  /// Returns true if current text differs from what was loaded.
  bool get _hasChanges =>
      _titleController.text != _originalTitle ||
      _contentController.text != _originalContent;

  void _onTextChanged() {
    final title = _titleController.text;
    final content = _contentController.text;

    // Only auto-save if there is actual content (or an existing note is being edited)
    final shouldSave = _savedNoteId != null || title.isNotEmpty || content.isNotEmpty;
    if (shouldSave) {
      _autoSaveTimer?.cancel();
      // Debounce auto-save to avoid saving on every keystroke
      _autoSaveTimer = Timer(const Duration(milliseconds: 800), () {
        _save();
      });
    }
  }

  Future<void> _save() async {
    if (_isDisposed) return;
    final title = _titleController.text;
    final content = _contentController.text;

    final controller = widget.isShadowVault
        ? ref.read(shadowNotesControllerProvider.notifier)
        : ref.read(notesControllerProvider.notifier);
    final savedId = await controller.saveNote(
      id: _savedNoteId,
      title: title,
      content: content,
    );
    if (_savedNoteId == null && savedId.isNotEmpty) {
      _savedNoteId = savedId;
      _originalTitle = title;
      _originalContent = content;
    }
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

  /// Saves only if there is actual content and pops the screen.
  Future<void> _saveAndPop() async {
    final title = _titleController.text;
    final content = _contentController.text;

    // Save only if there's content to persist or it's an existing note with changes
    if (_hasChanges && (_savedNoteId != null || title.isNotEmpty || content.isNotEmpty)) {
      await _save();
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final note = widget.isShadowVault
        ? ref.watch(shadowSelectedNoteProvider)
        : ref.watch(selectedNoteProvider);

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _saveAndPop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(note == null ? l10n.newNote : l10n.appTitle),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              // If there's nothing to save, just pop immediately
              if (!_hasChanges) {
                Navigator.of(context).pop();
                return;
              }
              _saveAndPop();
            },
          ),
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
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.confirmDelete),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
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
        if (!mounted) return;
        Navigator.of(this.context).pop();
      }
    }
  }
}
