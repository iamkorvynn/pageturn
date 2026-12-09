import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/cover_palette.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/cover_color_picker.dart';
import 'package:pageturn/widgets/rating_stars.dart';

/// Screen for adding a new book or editing an existing book in the library.
///
/// Uses [SingleChildScrollView] + [Column] inside an [Expanded] container so
/// all form fields remain mounted during validation while keeping the primary
/// save CTA pinned at the bottom.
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
    final custom = Theme.of(context).extension<PageTurnColors>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Book' : 'Add Book'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _LiveCoverPreview(
                                title: _titleController.text.trim().isEmpty
                                    ? 'New Book'
                                    : _titleController.text.trim(),
                                author: _authorController.text.trim().isEmpty
                                    ? 'Author'
                                    : _authorController.text.trim(),
                                coverColor: _coverColor,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Cover color',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: custom?.inkMuted ??
                                                scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    CoverColorPicker(
                                      selectedColor: _coverColor,
                                      onChanged: (color) =>
                                          setState(() => _coverColor = color),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                key: const ValueKey<String>('book_title_field'),
                                controller: _titleController,
                                textInputAction: TextInputAction.next,
                                textCapitalization: TextCapitalization.words,
                                onChanged: (_) => setState(() {}),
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
                              const SizedBox(height: 12),
                              TextFormField(
                                key: const ValueKey<String>(
                                  'book_author_field',
                                ),
                                controller: _authorController,
                                textInputAction: TextInputAction.next,
                                textCapitalization: TextCapitalization.words,
                                onChanged: (_) => setState(() {}),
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
                              const SizedBox(height: 12),
                              TextFormField(
                                key: const ValueKey<String>('book_pages_field'),
                                controller: _totalPagesController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Total pages',
                                  hintText: 'e.g. 272',
                                ),
                                validator: (value) {
                                  final parsed = int.tryParse(
                                    value?.trim() ?? '',
                                  );
                                  if (parsed == null || parsed <= 0) {
                                    return 'Enter total pages greater than 0';
                                  }
                                  if (parsed > 50000) {
                                    return 'Enter 50,000 or fewer pages';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reading status',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: custom?.inkMuted ??
                                          scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final status in BookStatus.values)
                                    ChoiceChip(
                                      label: Text(status.label),
                                      showCheckmark: false,
                                      selected: _status == status,
                                      onSelected: (_) =>
                                          setState(() => _status = status),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Text(
                                    'Personal rating (optional)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: custom?.inkMuted ??
                                              scheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const Spacer(),
                                  if (_rating != null)
                                    TextButton(
                                      onPressed: () =>
                                          setState(() => _rating = null),
                                      child: const Text('Clear'),
                                    ),
                                ],
                              ),
                              RatingStars(
                                rating: _rating,
                                iconSize: 28,
                                onChanged: (value) =>
                                    setState(() => _rating = value),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: TextFormField(
                            key: const ValueKey<String>('book_notes_field'),
                            controller: _notesController,
                            maxLines: 4,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Notes (optional)',
                              hintText:
                                  'Thoughts, favourite quotes, or edition info',
                              alignLabelWithHint: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: FilledButton.icon(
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
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveCoverPreview extends StatelessWidget {
  const _LiveCoverPreview({
    required this.title,
    required this.author,
    required this.coverColor,
  });

  final String title;
  final String author;
  final int? coverColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bgColor =
        CoverPalette.colorFromValue(coverColor) ?? scheme.primaryContainer;
    final fgColor = coverColor != null
        ? CoverPalette.contrastTextColor(bgColor)
        : scheme.onPrimaryContainer;
    final radius = const BorderRadius.only(
      topLeft: Radius.circular(4),
      bottomLeft: Radius.circular(4),
      topRight: Radius.circular(12),
      bottomRight: Radius.circular(12),
    );

    return Semantics(
      label: 'Cover preview (${CoverPalette.labelForColor(coverColor)})',
      child: Container(
        width: 78,
        height: 108,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: radius,
          border: Border.all(color: fgColor.withValues(alpha: 0.16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.24),
                        Colors.black.withValues(alpha: 0.06),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 11,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 1.5,
                  color: fgColor.withValues(alpha: 0.22),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        text: title,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontFamily: 'serif',
                          color: fgColor,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 16,
                          height: 1.5,
                          color: fgColor.withValues(alpha: 0.4),
                        ),
                        const SizedBox(height: 4),
                        RichText(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            text: author,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  fontSize: 10,
                                  color: fgColor.withValues(alpha: 0.88),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
