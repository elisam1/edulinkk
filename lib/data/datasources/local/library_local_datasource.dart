import 'package:hive_flutter/hive_flutter.dart';
import '../../models/book_model.dart';

/// Local datasource for library books using Hive
class LibraryLocalDatasource {
  static const String _boxName = 'library_books';
  static const String _downloadsBoxName = 'book_downloads';

  Box<Map>? _booksBox;
  Box<Map>? _downloadsBox;

  Future<void> init() async {
    _booksBox = await Hive.openBox<Map>(_boxName);
    _downloadsBox = await Hive.openBox<Map>(_downloadsBoxName);
  }

  Box<Map> get _books {
    if (_booksBox == null || !_booksBox!.isOpen) {
      throw Exception('Library books box not initialized. Call init() first.');
    }
    return _booksBox!;
  }

  Box<Map> get _downloads {
    if (_downloadsBox == null || !_downloadsBox!.isOpen) {
      throw Exception('Book downloads box not initialized. Call init() first.');
    }
    return _downloadsBox!;
  }

  /// Get all cached books
  Future<List<BookModel>> getAllBooks() async {
    final books = _books.values.map((data) {
      return BookModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();
    return books;
  }

  /// Get books by category
  Future<List<BookModel>> getBooksByCategory(String category) async {
    final allBooks = await getAllBooks();
    return allBooks.where((book) => book.category == category).toList();
  }

  /// Get books by grade level
  Future<List<BookModel>> getBooksByGradeLevel(int gradeLevel) async {
    final allBooks = await getAllBooks();
    return allBooks
        .where((book) => book.gradeLevels?.contains(gradeLevel) ?? false)
        .toList();
  }

  /// Get a specific book
  Future<BookModel?> getBook(String id) async {
    final data = _books.get(id);
    if (data == null) return null;
    return BookModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// Save a book locally
  Future<void> saveBook(BookModel book) async {
    await _books.put(book.id, book.toJson());
  }

  /// Save multiple books
  Future<void> saveBooks(List<BookModel> books) async {
    final entries = {for (var book in books) book.id: book.toJson()};
    await _books.putAll(entries);
  }

  /// Delete a book
  Future<void> deleteBook(String id) async {
    await _books.delete(id);
  }

  /// Clear all books
  Future<void> clearAllBooks() async {
    await _books.clear();
  }

  /// Get downloaded books
  Future<List<BookModel>> getDownloadedBooks() async {
    final allBooks = await getAllBooks();
    return allBooks.where((book) => book.isDownloaded).toList();
  }

  /// Mark book as downloaded
  Future<void> markAsDownloaded(String bookId, String localFilePath) async {
    final book = await getBook(bookId);
    if (book != null) {
      final updated = book.copyWith(
        isDownloaded: true,
        localFilePath: localFilePath,
      );
      await saveBook(updated);

      // Also save to downloads tracking
      await _downloads.put(bookId, {
        'book_id': bookId,
        'local_file_path': localFilePath,
        'downloaded_at': DateTime.now().toIso8601String(),
      });
    }
  }

  /// Remove download
  Future<void> removeDownload(String bookId) async {
    final book = await getBook(bookId);
    if (book != null) {
      final updated = book.copyWith(
        isDownloaded: false,
        localFilePath: null,
      );
      await saveBook(updated);
      await _downloads.delete(bookId);
    }
  }

  /// Search books locally
  Future<List<BookModel>> searchBooks(String query) async {
    final allBooks = await getAllBooks();
    final lowerQuery = query.toLowerCase();
    return allBooks.where((book) {
      return book.title.toLowerCase().contains(lowerQuery) ||
          (book.author?.toLowerCase().contains(lowerQuery) ?? false) ||
          (book.category?.toLowerCase().contains(lowerQuery) ?? false) ||
          (book.description?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Get all unique categories
  Future<List<String>> getCategories() async {
    final allBooks = await getAllBooks();
    final categories = allBooks
        .map((book) => book.category)
        .where((c) => c != null)
        .cast<String>()
        .toSet()
        .toList();
    categories.sort();
    return categories;
  }

  /// Get last sync time
  Future<DateTime?> getLastSyncTime() async {
    final syncBox = await Hive.openBox('sync_metadata');
    final timestamp = syncBox.get('library_last_sync');
    if (timestamp != null) {
      return DateTime.parse(timestamp as String);
    }
    return null;
  }

  /// Set last sync time
  Future<void> setLastSyncTime(DateTime time) async {
    final syncBox = await Hive.openBox('sync_metadata');
    await syncBox.put('library_last_sync', time.toIso8601String());
  }
}
