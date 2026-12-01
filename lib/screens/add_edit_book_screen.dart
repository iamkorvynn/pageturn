import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/widgets/cover_color_picker.dart';
import 'package:pageturn/widgets/rating_stars.dart';

/// Screen for adding a new book or editing an existing book in the library.
///
/// Uses [SingleChildScrollView] + [Column] instead of [ListView] so off-screen
/// form fields remain mounted and always validate on save.
class AddEditBookScreen extends StatefulWidget {
  const AddEditBookScreen({
    super.key,
    required this.appState,
    this.existingBook,
  });

  final AppState appState;
  final Book? existingBook;

  bool get isEditing => existingBook != null;

  @override
  State<AddEditBookScreen> createState() => _AddEditBookScreenState();
}

class _AddEditBookScreenState extends State<AddEditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _totalPagesController;
  late final TextEditingController _notesController;

  late BookStatus _status;
  int? _coverColor;
  int? _rating;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final book = widget.existingBook;
    _titleController = TextEditingController(text: book?.title ?? '');
    _authorController = TextEditingController(text: book?.author ?? '');
    _totalPagesController = TextEditingController(
      text: book != null ? book.totalPages.toString() : '',
    );
    _notesController = TextEditingController(text: book?.notes ?? '');
    _status = book?.status ?? BookStatus.wantToRead;
    _coverColor = book?.coverColor;
    _rating = book?.rating;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _totalPagesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final title = _titleController.text.trim();
      final author = _authorController.text.trim();
      final totalPages = int.parse(_totalPagesController.text.trim());
      final notes = _notesController.text.trim();

      if (widget.isEditing) {
        final updated = widget.existingBook!.copyWith(
          title: title,
          author: author,
          totalPages: totalPages,
          status: _status,
          coverColor: _coverColor,
          rating: _rating,
          notes: notes.isEmpty ? null : notes,
        );
        await widget.appState.updateBook(updated);
      } else {
        await widget.appState.addBook(
          title: title,
          author: author,
          totalPages: totalPages,
          status: _status,
          coverColor: _coverColor,
          rating: _rating,
          notes: notes.isEmpty ? null : notes,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Book' : 'Add Book'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const ValueKey<String>('book_title_field'),
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Piranesi',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a book title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey<String>('book_author_field'),
                  controller: _authorController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Author',
                    hintText: 'e.g. Susanna Clarke',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the author name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey<String>('book_pages_field'),
                  controller: _totalPagesController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Total pages',
                    hintText: 'e.g. 272',
                  ),
                  validator: (value) {
                    final parsed = int.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter total pages greater than 0';
                    }
                    if (parsed > 50000) {
                      return 'Enter 50,000 or fewer pages';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'Status',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final status in BookStatus.values)
                      ChoiceChip(
                        label: Text(status.label),
                        selected: _status == status,
                        onSelected: (_) => setState(() => _status = status),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Cover colour (optional)',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                CoverColorPicker(
                  selectedColor: _coverColor,
                  onChanged: (color) => setState(() => _coverColor = color),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      'Personal rating (optional)',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const Spacer(),
                    if (_rating != null)
                      TextButton(
                        onPressed: () => setState(() => _rating = null),
                        child: const Text('Clear'),
                      ),
                  ],
                ),
                RatingStars(
                  rating: _rating,
                  iconSize: 28,
                  onChanged: (value) => setState(() => _rating = value),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey<String>('book_notes_field'),
                  controller: _notesController,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Thoughts, favourite quotes, or edition info',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const ValueKey<String>('save_book_button'),
                  onPressed: _isSaving ? null : _save,
                  icon: Icon(
                    widget.isEditing ? Icons.save_outlined : Icons.check,
                  ),
                  label: Text(
                    _isSaving
                        ? 'Saving...'
                        : (widget.isEditing ? 'Save Changes' : 'Add to Library'),
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
