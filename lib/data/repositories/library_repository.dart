import 'dart:async';
import '../datasources/local/library_local_datasource.dart';
import '../datasources/remote/library_remote_datasource.dart';
import '../models/book_model.dart';
import '../../core/services/connectivity_service.dart';

/// Repository for library books with offline-first support
class LibraryRepository {
  final LibraryLocalDatasource _localDatasource;
  final LibraryRemoteDatasource _remoteDatasource;

  LibraryRepository({
    required LibraryLocalDatasource localDatasource,
    required LibraryRemoteDatasource remoteDatasource,
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource;

  /// Get all books with offline-first approach
  Future<List<BookModel>> getAllBooks({bool forceRefresh = false}) async {
    // First, try to get from local storage
    if (!forceRefresh) {
      final localBooks = await _localDatasource.getAllBooks();
      if (localBooks.isNotEmpty) {
        // Return local data immediately, then sync in background
        _syncBooksInBackground();
        return localBooks;
      }
    }

    // If online, fetch from remote
    if (ConnectivityService.isOnline) {
      try {
        final remoteBooks = await _remoteDatasource.getAllBooks();
        // Save to local storage
        await _localDatasource.saveBooks(remoteBooks);
        return remoteBooks;
      } catch (e) {
        // If remote fails, fall back to local
        return _localDatasource.getAllBooks();
      }
    }

    // Offline - return local data
    return _localDatasource.getAllBooks();
  }

  /// Sync books in background
  Future<void> _syncBooksInBackground() async {
    if (!ConnectivityService.isOnline) return;

    try {
      final lastSync = await _localDatasource.getLastSyncTime();
      List<BookModel> updatedBooks;

      if (lastSync != null) {
        updatedBooks = await _remoteDatasource.getBooksUpdatedAfter(lastSync);
      } else {
        updatedBooks = await _remoteDatasource.getAllBooks();
      }

      if (updatedBooks.isNotEmpty) {
        await _localDatasource.saveBooks(updatedBooks);
      }
    } catch (e) {
      // Silently fail background sync
    }
  }

  /// Get books by school
  Future<List<BookModel>> getBooksBySchool(String? schoolId) async {
    if (ConnectivityService.isOnline) {
      try {
        final books = await _remoteDatasource.getBooksBySchool(schoolId);
        await _localDatasource.saveBooks(books);
        return books;
      } catch (e) {
        return _localDatasource.getAllBooks();
      }
    }
    return _localDatasource.getAllBooks();
  }

  /// Get books by category
  Future<List<BookModel>> getBooksByCategory(String category) async {
    // Try local first
    final localBooks = await _localDatasource.getBooksByCategory(category);
    if (localBooks.isNotEmpty) return localBooks;

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.getBooksByCategory(category);
      } catch (e) {
        return localBooks;
      }
    }
    return localBooks;
  }

  /// Get books for a grade level
  Future<List<BookModel>> getBooksByGradeLevel(int gradeLevel) async {
    final localBooks = await _localDatasource.getBooksByGradeLevel(gradeLevel);
    if (localBooks.isNotEmpty) return localBooks;

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.getBooksByGradeLevel(gradeLevel);
      } catch (e) {
        return localBooks;
      }
    }
    return localBooks;
  }

  /// Get digital books
  Future<List<BookModel>> getDigitalBooks() async {
    final allBooks = await _localDatasource.getAllBooks();
    final localBooks = allBooks.where((b) => b.isDigital).toList();
    if (localBooks.isNotEmpty) return localBooks;

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.getDigitalBooks();
      } catch (e) {
        return localBooks;
      }
    }
    return localBooks;
  }

  /// Get downloaded books (always local)
  Future<List<BookModel>> getDownloadedBooks() async {
    return _localDatasource.getDownloadedBooks();
  }

  /// Get a specific book
  Future<BookModel?> getBook(String id) async {
    // Check local first
    final localBook = await _localDatasource.getBook(id);
    if (localBook != null) return localBook;

    if (ConnectivityService.isOnline) {
      try {
        final remoteBook = await _remoteDatasource.getBook(id);
        if (remoteBook != null) {
          await _localDatasource.saveBooks([remoteBook]);
        }
        return remoteBook;
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  /// Search books
  Future<List<BookModel>> searchBooks(String query) async {
    // Search locally first
    final localResults = await _localDatasource.searchBooks(query);
    if (localResults.isNotEmpty) return localResults;

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.searchBooks(query);
      } catch (e) {
        return localResults;
      }
    }
    return localResults;
  }

  /// Get all categories
  Future<List<String>> getCategories() async {
    final localCategories = await _localDatasource.getCategories();
    if (localCategories.isNotEmpty) return localCategories;

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.getCategories();
      } catch (e) {
        return localCategories;
      }
    }
    return localCategories;
  }

  /// Mark book as downloaded
  Future<void> markAsDownloaded(String bookId, String localPath) async {
    await _localDatasource.markAsDownloaded(bookId, localPath);
  }

  /// Remove downloaded book
  Future<void> removeDownload(String bookId) async {
    await _localDatasource.removeDownload(bookId);
  }

  /// Record download on server
  Future<void> recordDownload(String userId, String bookId) async {
    if (ConnectivityService.isOnline) {
      try {
        await _remoteDatasource.recordDownload(userId, bookId);
      } catch (e) {
        // Silently fail - this is just analytics
      }
    }
  }

  /// Force sync from server
  Future<void> syncFromServer() async {
    if (!ConnectivityService.isOnline) return;

    try {
      final remoteBooks = await _remoteDatasource.getAllBooks();
      await _localDatasource.saveBooks(remoteBooks);
    } catch (e) {
      rethrow;
    }
  }

  /// Clear local cache
  Future<void> clearCache() async {
    await _localDatasource.clearAllBooks();
  }
}
