import 'package:pageturn/models/book_status.dart';

const _unset = Object();

/// Represents a book in the user's local library.
class Book {
  const Book({
    this.id,
    required this.title,
    required this.author,
    required this.totalPages,
    this.currentPage = 0,
    this.status = BookStatus.wantToRead,
    this.coverColor,
    this.rating,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.startedAt,
    this.finishedAt,
  });

  final int? id;
  final String title;
  final String author;
  final int totalPages;
  final int currentPage;
  final BookStatus status;
  final int? coverColor;
  final int? rating;
  final String? notes;
  final int createdAt;
  final int updatedAt;
  final int? startedAt;
  final int? finishedAt;

  /// Normalized reading progress from 0.0 to 1.0.
  double get progress {
    if (totalPages <= 0) return 0.0;
    return (currentPage / totalPages).clamp(0.0, 1.0);
  }

  /// Rounded percentage progress from 0 to 100.
  int get progressPercent => (progress * 100).round();

  /// Remaining pages before finishing the book.
  int get remainingPages {
    if (totalPages <= 0) return 0;
    return (totalPages - currentPage).clamp(0, totalPages);
  }

  /// Whether this book is marked as finished.
  bool get isFinished => status == BookStatus.finished;

  /// Creates a copy of this book with updated fields.
  Book copyWith({
    Object? id = _unset,
    String? title,
    String? author,
    int? totalPages,
    int? currentPage,
    BookStatus? status,
    Object? coverColor = _unset,
    Object? rating = _unset,
    Object? notes = _unset,
    int? createdAt,
    int? updatedAt,
    Object? startedAt = _unset,
    Object? finishedAt = _unset,
  }) {
    final nextTotal = totalPages ?? this.totalPages;
    final safeTotal = nextTotal < 0 ? 0 : nextTotal;
    final nextCurrent = (currentPage ?? this.currentPage).clamp(0, safeTotal);
    return Book(
      id: identical(id, _unset) ? this.id : id as int?,
      title: title ?? this.title,
      author: author ?? this.author,
      totalPages: nextTotal,
      currentPage: nextCurrent,
      status: status ?? this.status,
      coverColor: identical(coverColor, _unset)
          ? this.coverColor
          : coverColor as int?,
      rating: identical(rating, _unset) ? this.rating : rating as int?,
      notes: identical(notes, _unset) ? this.notes : notes as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      startedAt: identical(startedAt, _unset)
          ? this.startedAt
          : startedAt as int?,
      finishedAt: identical(finishedAt, _unset)
          ? this.finishedAt
          : finishedAt as int?,
    );
  }

  /// Converts this book into a SQLite row map.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'title': title,
      'author': author,
      'total_pages': totalPages,
      'current_page': currentPage.clamp(0, totalPages < 0 ? 0 : totalPages),
      'status': status.storageKey,
      'cover_color': coverColor,
      'rating': rating,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'started_at': startedAt,
      'finished_at': finishedAt,
    };
  }

  /// Hydrates a [Book] from a SQLite row map.
  factory Book.fromMap(Map<String, Object?> map) {
    final totalPages = (map['total_pages'] as int?) ?? 1;
    final rawCurrent = (map['current_page'] as int?) ?? 0;
    return Book(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      author: (map['author'] as String?) ?? '',
      totalPages: totalPages,
      currentPage: rawCurrent.clamp(0, totalPages < 0 ? 0 : totalPages),
      status: BookStatus.fromStorageKey(map['status'] as String?),
      coverColor: map['cover_color'] as int?,
      rating: map['rating'] as int?,
      notes: map['notes'] as String?,
      createdAt: (map['created_at'] as int?) ?? 0,
      updatedAt: (map['updated_at'] as int?) ?? 0,
      startedAt: map['started_at'] as int?,
      finishedAt: map['finished_at'] as int?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Book &&
        other.id == id &&
        other.title == title &&
        other.author == author &&
        other.totalPages == totalPages &&
        other.currentPage == currentPage &&
        other.status == status &&
        other.coverColor == coverColor &&
        other.rating == rating &&
        other.notes == notes &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.startedAt == startedAt &&
        other.finishedAt == finishedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    author,
    totalPages,
    currentPage,
    status,
    coverColor,
    rating,
    notes,
    createdAt,
    updatedAt,
    startedAt,
    finishedAt,
  );
}
