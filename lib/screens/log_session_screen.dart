import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

/// Screen for logging a new reading session or editing an existing session.
///
/// Uses [SingleChildScrollView] + [Column] instead of [ListView] so all form
/// fields remain mounted during validation.
class LogSessionScreen extends StatefulWidget {
  const LogSessionScreen({
    super.key,
    required this.appState,
    this.initialBookId,
    this.existingSession,
  });

  final AppState appState;
  final int? initialBookId;
  final ReadingSession? existingSession;

  bool get isEditing => existingSession != null;

  @override
  State<LogSessionScreen> createState() => _LogSessionScreenState();
}

class _LogSessionScreenState extends State<LogSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _pagesController;
  late final TextEditingController _noteController;

  int? _selectedBookId;
  late DateTime _selectedLocalDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final session = widget.existingSession;
    _pagesController = TextEditingController(
      text: session != null ? session.pagesRead.toString() : '',
    );
    _noteController = TextEditingController(text: session?.note ?? '');
    _selectedLocalDate = session != null
        ? DateUtilsHelper.startOfLocalDayFromUtcMillis(session.sessionDate)
        : DateUtilsHelper.startOfLocalDay(DateTime.now());

    if (session != null) {
      _selectedBookId = session.bookId;
    } else if (widget.initialBookId != null) {
      _selectedBookId = widget.initialBookId;
    } else if (widget.appState.books.isNotEmpty) {
      final readingBook = widget.appState.books
          .where((b) => b.status == BookStatus.reading)
          .firstOrNull;
      _selectedBookId = (readingBook ?? widget.appState.books.first).id;
    }
  }

  @override
  void dispose() {
    _pagesController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Book? get _selectedBook =>
      _selectedBookId == null ? null : widget.appState.bookById(_selectedBookId!);

  Future<void> _pickDate() async {
    final now = DateUtilsHelper.startOfLocalDay(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedLocalDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedLocalDate = DateUtilsHelper.startOfLocalDay(picked);
      });
    }
  }

  String? _completionHint() {
    final book = _selectedBook;
    final entered = int.tryParse(_pagesController.text.trim());
    if (book == null || entered == null || entered <= 0) return null;

    final existingLoggedForBook = widget.appState
        .sessionsForBook(book.id!)
        .fold<int>(0, (sum, s) => sum + s.pagesRead);

    final projectedTotal = widget.isEditing
        ? existingLoggedForBook - widget.existingSession!.pagesRead + entered
        : existingLoggedForBook + entered;

    if (projectedTotal > book.totalPages) {
      return 'Exceeds ${book.totalPages} pages — progress will clamp to ${book.totalPages} and mark this book Finished.';
    }
    if (projectedTotal == book.totalPages) {
      return 'Reaches page ${book.totalPages} — this book will be marked Finished!';
    }
    return null;
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    final bookId = _selectedBookId;
    if (bookId == null) return;

    setState(() => _isSaving = true);
    try {
      final pagesRead = int.parse(_pagesController.text.trim());
      final note = _noteController.text.trim();

      if (widget.isEditing) {
        await widget.appState.editSession(
          session: widget.existingSession!,
          localDate: _selectedLocalDate,
          pagesRead: pagesRead,
          note: note.isEmpty ? null : note,
        );
      } else {
        await widget.appState.logSession(
          bookId: bookId,
          localDate: _selectedLocalDate,
          pagesRead: pagesRead,
          note: note.isEmpty ? null : note,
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
    final books = widget.appState.books;
    final lockedBook = widget.isEditing || widget.initialBookId != null;
    final book = _selectedBook;
    final dropdownBookId = books.any((b) => b.id == _selectedBookId)
        ? _selectedBookId
        : null;
    final hint = _completionHint();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Session' : 'Log Reading Session'),
      ),
      body: SafeArea(
        child: (widget.isEditing && book == null)
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Book not found for this reading session.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : (books.isEmpty && !widget.isEditing)
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Add a book to your library before logging a reading session.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lockedBook && book != null)
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.menu_book, color: scheme.primary),
                      title: Text(
                        book.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${book.author} • ${book.currentPage} / ${book.totalPages} pp',
                      ),
                    ),
                  )
                else
                  DropdownButtonFormField<int>(
                    key: const ValueKey<String>('session_book_dropdown'),
                    initialValue: dropdownBookId,
                    decoration: const InputDecoration(labelText: 'Book'),
                    items: [
                      for (final b in books)
                        DropdownMenuItem<int>(
                          value: b.id,
                          child: Text(
                            '${b.title} (${b.currentPage}/${b.totalPages})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() => _selectedBookId = value),
                    validator: (value) =>
                        value == null ? 'Please select a book' : null,
                  ),
                const SizedBox(height: 14),
                InkWell(
                  key: const ValueKey<String>('session_date_button'),
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Session date',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(
                      DateUtilsHelper.formatShortDate(
                        DateUtilsHelper.toUtcMillisForLocalDate(
                          _selectedLocalDate,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey<String>('session_pages_field'),
                  controller: _pagesController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Pages read',
                    hintText: 'e.g. 25',
                  ),
                  validator: (value) {
                    final parsed = int.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter pages read greater than 0';
                    }
                    if (parsed > 50000) {
                      return 'Enter 50,000 or fewer pages';
                    }
                    return null;
                  },
                ),
                if (!widget.isEditing) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final preset in const <int>[10, 20, 30])
                        ActionChip(
                          label: Text('+$preset pp'),
                          onPressed: () {
                            _pagesController.text = preset.toString();
                            setState(() {});
                          },
                        ),
                      if (book != null && book.remainingPages > 0)
                        ActionChip(
                          label: Text('Finish (${book.remainingPages} pp)'),
                          onPressed: () {
                            _pagesController.text =
                                book.remainingPages.toString();
                            setState(() {});
                          },
                        ),
                    ],
                  ),
                ],
                if (hint != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (custom?.goalReached ?? scheme.secondary)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 18,
                          color: custom?.goalReached ?? scheme.secondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            hint,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey<String>('session_note_field'),
                  controller: _noteController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Session note (optional)',
                    hintText: 'Chapters read or quick thoughts',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const ValueKey<String>('save_session_button'),
                  onPressed: _isSaving ? null : _save,
                  icon: const Icon(Icons.check),
                  label: Text(
                    _isSaving
                        ? 'Saving...'
                        : (widget.isEditing ? 'Update Session' : 'Save Session'),
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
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
