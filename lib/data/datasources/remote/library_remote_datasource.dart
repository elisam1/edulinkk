import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/book_model.dart';

/// Remote datasource for library books using Supabase
class LibraryRemoteDatasource {
  final SupabaseClient _client;

  LibraryRemoteDatasource(this._client);

  /// Get all books
  Future<List<BookModel>> getAllBooks({int? limit, int? offset}) async {
    dynamic response;

    if (limit != null && offset != null) {
      response = await _client
          .from('library_books')
          .select()
          .range(offset, offset + limit - 1)
          .order('title', ascending: true);
    } else if (limit != null) {
      response = await _client
          .from('library_books')
          .select()
          .limit(limit)
          .order('title', ascending: true);
    } else {
      response = await _client
          .from('library_books')
          .select()
          .order('title', ascending: true);
    }

    return (response as List).map((json) => BookModel.fromJson(json)).toList();
  }

  /// Get books by school
  Future<List<BookModel>> getBooksBySchool(String? schoolId) async {
    final response = await _client
        .from('library_books')
        .select()
        .or('school_id.is.null,school_id.eq.$schoolId')
        .order('title', ascending: true);

    return (response as List).map((json) => BookModel.fromJson(json)).toList();
  }

  /// Get books by category
  Future<List<BookModel>> getBooksByCategory(String category) async {
    final response = await _client
        .from('library_books')
        .select()
        .eq('category', category)
        .order('title', ascending: true);

    return (response as List).map((json) => BookModel.fromJson(json)).toList();
  }

  /// Get books for a grade level
  Future<List<BookModel>> getBooksByGradeLevel(int gradeLevel) async {
    final response = await _client
        .from('library_books')
        .select()
        .contains('grade_levels', [gradeLevel]).order('title', ascending: true);

    return (response as List).map((json) => BookModel.fromJson(json)).toList();
  }

  /// Get digital books (available for download)
  Future<List<BookModel>> getDigitalBooks() async {
    final response = await _client
        .from('library_books')
        .select()
        .eq('is_digital', true)
        .order('title', ascending: true);

    return (response as List).map((json) => BookModel.fromJson(json)).toList();
  }

  /// Get books available for offline reading
  Future<List<BookModel>> getOfflineAvailableBooks() async {
    final response = await _client
        .from('library_books')
        .select()
        .eq('is_available_offline', true)
        .order('title', ascending: true);

    return (response as List).map((json) => BookModel.fromJson(json)).toList();
  }

  /// Get a specific book
  Future<BookModel?> getBook(String id) async {
    final response =
        await _client.from('library_books').select().eq('id', id).maybeSingle();

    if (response == null) return null;
    return BookModel.fromJson(response);
  }

  /// Search books
  Future<List<BookModel>> searchBooks(String query) async {
    final response = await _client
        .from('library_books')
        .select()
        .or('title.ilike.%$query%,author.ilike.%$query%,description.ilike.%$query%')
        .order('title', ascending: true);

    return (response as List).map((json) => BookModel.fromJson(json)).toList();
  }

  /// Get all categories
  Future<List<String>> getCategories() async {
    final response = await _client
        .from('library_books')
        .select('category')
        .not('category', 'is', null);

    final categories =
        (response as List).map((r) => r['category'] as String).toSet().toList();
    categories.sort();
    return categories;
  }

  /// Record book download
  Future<void> recordDownload(String userId, String bookId) async {
    await _client.from('book_downloads').upsert({
      'user_id': userId,
      'book_id': bookId,
      'downloaded_at': DateTime.now().toIso8601String(),
    });
  }

  /// Remove download record
  Future<void> removeDownload(String oderId, String bookId) async {
    await _client
        .from('book_downloads')
        .delete()
        .eq('user_id', oderId)
        .eq('book_id', bookId);
  }

  /// Get user's downloaded books
  Future<List<BookModel>> getUserDownloads(String userId) async {
    final response = await _client
        .from('book_downloads')
        .select('book_id, library_books(*)')
        .eq('user_id', userId);

    return (response as List).map((r) {
      return BookModel.fromJson(r['library_books']);
    }).toList();
  }

  /// Get books updated after a certain time (for sync)
  Future<List<BookModel>> getBooksUpdatedAfter(DateTime time) async {
    final response = await _client
        .from('library_books')
        .select()
        .gt('updated_at', time.toIso8601String())
        .order('updated_at', ascending: true);

    return (response as List).map((json) => BookModel.fromJson(json)).toList();
  }

  /// Add a new book (for admins)
  Future<BookModel> addBook(BookModel book) async {
    final response = await _client
        .from('library_books')
        .insert(book.toJson()
          ..remove('id')
          ..remove('is_downloaded')
          ..remove('local_file_path'))
        .select()
        .single();

    return BookModel.fromJson(response);
  }

  /// Update a book
  Future<BookModel> updateBook(BookModel book) async {
    final response = await _client
        .from('library_books')
        .update(book.toJson()
          ..remove('is_downloaded')
          ..remove('local_file_path'))
        .eq('id', book.id)
        .select()
        .single();

    return BookModel.fromJson(response);
  }

  /// Delete a book
  Future<void> deleteBook(String id) async {
    await _client.from('library_books').delete().eq('id', id);
  }
}
