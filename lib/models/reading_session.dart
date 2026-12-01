const _unset = Object();

/// Represents a single logged reading session for a book.
///
/// [sessionDate] and [createdAt] are stored as UTC epoch milliseconds in SQLite.
class ReadingSession {
  const ReadingSession({
    this.id,
    required this.bookId,
    required this.sessionDate,
    required this.pagesRead,
    this.note,
    required this.createdAt,
  });

  final int? id;
  final int bookId;
  final int sessionDate;
  final int pagesRead;
  final String? note;
  final int createdAt;

  /// Converts [sessionDate] UTC epoch millis to a local [DateTime].
  DateTime get localDate =>
      DateTime.fromMillisecondsSinceEpoch(sessionDate, isUtc: true).toLocal();

  /// Returns a copy with updated fields.
  ReadingSession copyWith({
    Object? id = _unset,
    int? bookId,
    int? sessionDate,
    int? pagesRead,
    Object? note = _unset,
    int? createdAt,
  }) {
    return ReadingSession(
      id: identical(id, _unset) ? this.id : id as int?,
      bookId: bookId ?? this.bookId,
      sessionDate: sessionDate ?? this.sessionDate,
      pagesRead: pagesRead ?? this.pagesRead,
      note: identical(note, _unset) ? this.note : note as String?,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Serializes this session into a SQLite row map.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'book_id': bookId,
      'session_date': sessionDate,
      'pages_read': pagesRead,
      'note': note,
      'created_at': createdAt,
    };
  }

  /// Hydrates a [ReadingSession] from a SQLite row map.
  factory ReadingSession.fromMap(Map<String, Object?> map) {
    return ReadingSession(
      id: map['id'] as int?,
      bookId: (map['book_id'] as int?) ?? 0,
      sessionDate: (map['session_date'] as int?) ?? 0,
      pagesRead: (map['pages_read'] as int?) ?? 0,
      note: map['note'] as String?,
      createdAt: (map['created_at'] as int?) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReadingSession &&
        other.id == id &&
        other.bookId == bookId &&
        other.sessionDate == sessionDate &&
        other.pagesRead == pagesRead &&
        other.note == note &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, bookId, sessionDate, pagesRead, note, createdAt);
}
