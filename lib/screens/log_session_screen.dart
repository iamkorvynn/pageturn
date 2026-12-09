import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/date_utils_helper.dart';
import 'package:pageturn/widgets/book_cover_badge.dart';

/// Screen for logging a new reading session or editing an existing session.
///
/// Uses [SingleChildScrollView] + [Column] inside [Expanded] so all form
/// fields remain mounted during validation while keeping the save CTA pinned.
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
        : (widget.appState.stats.dailySeries7.lastOrNull?.date ??
              DateUtilsHelper.startOfLocalDay(DateTime.now()));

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

  void _stepPages(int delta) {
    final current = int.tryParse(_pagesController.text.trim()) ?? 0;
    final next = (current + delta).clamp(1, 50000);
    _pagesController.text = next.toString();
    setState(() {});
  }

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
    final streak = widget.appState.streak;
    final stats = widget.appState.stats;
    final settings = widget.appState.settings;
    final streakColor = custom?.streakAccent ?? scheme.secondary;

    final bool hasBodyForm =
        !(widget.isEditing && book == null) &&
        !(books.isEmpty && !widget.isEditing);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Session' : 'Log Reading Session'),
      ),
      body: SafeArea(
        child: !hasBodyForm
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    widget.isEditing
                        ? 'Book not found for this reading session.'
                        : 'Add a book to your library before logging a reading session.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (lockedBook && book != null)
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      BookCoverBadge(
                                        title: book.title,
                                        coverColor: book.coverColor,
                                        width: 40,
                                        height: 54,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              book.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    fontFamily: 'serif',
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${book.author} • ${book.currentPage} / ${book.totalPages} pp',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: custom?.inkMuted ??
                                                        scheme.onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: scheme.primaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          '${book.progressPercent}%',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color:
                                                    scheme.onPrimaryContainer,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              DropdownButtonFormField<int>(
                                key: const ValueKey<String>(
                                  'session_book_dropdown',
                                ),
                                initialValue: dropdownBookId,
                                decoration: const InputDecoration(
                                  labelText: 'Book',
                                ),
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
                                onChanged: (value) =>
                                    setState(() => _selectedBookId = value),
                                validator: (value) =>
                                    value == null ? 'Please select a book' : null,
                              ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: scheme.outlineVariant.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.local_fire_department_rounded,
                                    color: streakColor,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${streak.currentStreak}-day streak · ${stats.pagesToday} / ${settings.dailyPageGoal} pages today',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        IconButton.filledTonal(
                                          tooltip: 'Decrease pages',
                                          onPressed: () => _stepPages(-1),
                                          icon: const Icon(Icons.remove),
                                        ),
                                        const SizedBox(width: 14),
                                        SizedBox(
                                          width: 124,
                                          child: TextFormField(
                                            key: const ValueKey<String>(
                                              'session_pages_field',
                                            ),
                                            controller: _pagesController,
                                            keyboardType: TextInputType.number,
                                            textAlign: TextAlign.center,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  fontFamily: 'serif',
                                                  fontWeight: FontWeight.w800,
                                                ),
                                            onChanged: (_) => setState(() {}),
                                            decoration: const InputDecoration(
                                              labelText: 'Pages read',
                                              hintText: '0',
                                            ),
                                            validator: (value) {
                                              final parsed = int.tryParse(
                                                value?.trim() ?? '',
                                              );
                                              if (parsed == null ||
                                                  parsed <= 0) {
                                                return 'Enter pages read greater than 0';
                                              }
                                              if (parsed > 50000) {
                                                return 'Enter 50,000 or fewer pages';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        IconButton.filledTonal(
                                          tooltip: 'Increase pages',
                                          onPressed: () => _stepPages(1),
                                          icon: const Icon(Icons.add),
                                        ),
                                      ],
                                    ),
                                    if (!widget.isEditing) ...[
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        alignment: WrapAlignment.center,
                                        children: [
                                          for (final preset
                                              in const <int>[10, 20, 30])
                                            ActionChip(
                                              label: Text('+$preset pp'),
                                              onPressed: () {
                                                _pagesController.text =
                                                    preset.toString();
                                                setState(() {});
                                              },
                                            ),
                                          if (book != null &&
                                              book.remainingPages > 0)
                                            ActionChip(
                                              label: Text(
                                                'Finish (${book.remainingPages} pp)',
                                              ),
                                              onPressed: () {
                                                _pagesController.text = book
                                                    .remainingPages
                                                    .toString();
                                                setState(() {});
                                              },
                                            ),
                                        ],
                                      ),
                                    ],
                                    if (hint != null) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: (custom?.goalReached ??
                                                  scheme.primary)
                                              .withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.check_circle_outline,
                                              size: 18,
                                              color: custom?.goalReached ??
                                                  scheme.primary,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                hint,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    InkWell(
                                      key: const ValueKey<String>(
                                        'session_date_button',
                                      ),
                                      onTap: _pickDate,
                                      borderRadius: BorderRadius.circular(12),
                                      child: InputDecorator(
                                        decoration: const InputDecoration(
                                          labelText: 'Session date',
                                          prefixIcon: Icon(
                                            Icons.calendar_today_outlined,
                                          ),
                                        ),
                                        child: Text(
                                          DateUtilsHelper.formatShortDate(
                                            DateUtilsHelper
                                                .toUtcMillisForLocalDate(
                                                  _selectedLocalDate,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      key: const ValueKey<String>(
                                        'session_note_field',
                                      ),
                                      controller: _noteController,
                                      maxLines: 3,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      decoration: const InputDecoration(
                                        labelText: 'Session note (optional)',
                                        hintText:
                                            'Chapters read or quick thoughts',
                                        alignLabelWithHint: true,
                                      ),
                                    ),
                                  ],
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
                      border: Border(
                        top: BorderSide(color: scheme.outlineVariant),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    child: FilledButton.icon(
                      key: const ValueKey<String>('save_session_button'),
                      onPressed: _isSaving ? null : _save,
                      icon: const Icon(Icons.check),
                      label: Text(
                        _isSaving
                            ? 'Saving...'
                            : (widget.isEditing
                                  ? 'Update Session'
                                  : 'Save Session'),
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
