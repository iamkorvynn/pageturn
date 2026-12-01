/// Reading status for a book in the user's library.
enum BookStatus {
  wantToRead(storageKey: 'want_to_read', label: 'Want to Read'),
  reading(storageKey: 'reading', label: 'Reading'),
  finished(storageKey: 'finished', label: 'Finished'),
  didNotFinish(storageKey: 'did_not_finish', label: 'Did Not Finish');

  const BookStatus({required this.storageKey, required this.label});

  /// Stable string representation stored in SQLite.
  final String storageKey;

  /// Human-readable display label for UI badges and filters.
  final String label;

  /// Parses a stored SQLite string into a [BookStatus].
  ///
  /// Defaults to [BookStatus.wantToRead] if [key] is null or unrecognized.
  static BookStatus fromStorageKey(String? key) {
    for (final status in BookStatus.values) {
      if (status.storageKey == key) {
        return status;
      }
    }
    return BookStatus.wantToRead;
  }
}
