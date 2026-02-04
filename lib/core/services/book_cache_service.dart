import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

/// Book Cache Service
/// Fetches books from Open Library API and caches them locally
/// Using Open Library's free API for educational book content
class BookCacheService {
  static final Logger _logger = Logger();
  static Box? _booksBox;
  static Box? _userBooksBox;
  static Box? _readingProgressBox;

  static const String _booksBoxName = 'cached_books';
  static const String _userBooksBoxName = 'user_library_books';
  static const String _readingProgressBoxName = 'reading_progress';

  // Open Library API base URL
  static const String _openLibraryApi = 'https://openlibrary.org';

  // Educational subjects to fetch
  static const List<String> educationalSubjects = [
    'mathematics',
    'science',
    'english_language',
    'history',
    'geography',
    'physics',
    'chemistry',
    'biology',
    'computer_science',
    'literature',
  ];

  /// Initialize the book cache service
  static Future<void> initialize() async {
    try {
      _logger.i('Initializing book cache service...');
      _booksBox = await Hive.openBox(_booksBoxName);
      _userBooksBox = await Hive.openBox(_userBooksBoxName);
      _readingProgressBox = await Hive.openBox(_readingProgressBoxName);
      _logger.i('Book cache service initialized');
    } catch (e, stackTrace) {
      _logger.e('Failed to initialize book cache',
          error: e, stackTrace: stackTrace);
    }
  }

  /// Fetch books by subject from Open Library
  static Future<List<CachedBook>> fetchBooksBySubject(String subject,
      {int limit = 20}) async {
    try {
      // Check cache first
      final cacheKey = 'subject_$subject';
      final cachedData = _booksBox?.get(cacheKey);
      final cacheTimestamp = _booksBox?.get('${cacheKey}_timestamp');

      // Return cache if less than 24 hours old
      if (cachedData != null && cacheTimestamp != null) {
        final cacheTime = DateTime.parse(cacheTimestamp);
        if (DateTime.now().difference(cacheTime).inHours < 24) {
          _logger.d('Returning cached books for subject: $subject');
          return _parseBookList(cachedData);
        }
      }

      // Fetch from API
      final url = '$_openLibraryApi/subjects/$subject.json?limit=$limit';
      _logger.i('Fetching books from: $url');

      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 10),
            onTimeout: () => http.Response('Timeout', 408),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final works = data['works'] as List? ?? [];

        final books = works.map<CachedBook>((work) {
          return CachedBook(
            id: work['key']?.toString().replaceAll('/works/', '') ?? '',
            title: work['title'] ?? 'Unknown Title',
            author: (work['authors'] as List?)?.isNotEmpty == true
                ? work['authors'][0]['name'] ?? 'Unknown Author'
                : 'Unknown Author',
            coverId: work['cover_id']?.toString(),
            subject: subject,
            description: work['description']?.toString(),
            firstPublishYear: work['first_publish_year']?.toString(),
            editionCount: work['edition_count'] ?? 0,
          );
        }).toList();

        // Cache the results
        await _booksBox?.put(cacheKey, books.map((b) => b.toJson()).toList());
        await _booksBox?.put(
            '${cacheKey}_timestamp', DateTime.now().toIso8601String());

        _logger.i('Cached ${books.length} books for subject: $subject');
        return books;
      } else {
        _logger.w('Failed to fetch books: ${response.statusCode}');
        // Return cached data if available
        if (cachedData != null) {
          return _parseBookList(cachedData);
        }
        return [];
      }
    } catch (e, stackTrace) {
      _logger.e('Error fetching books', error: e, stackTrace: stackTrace);
      // Return cached data on error
      final cachedData = _booksBox?.get('subject_$subject');
      if (cachedData != null) {
        return _parseBookList(cachedData);
      }
      return [];
    }
  }

  /// Search books
  static Future<List<CachedBook>> searchBooks(String query,
      {int limit = 20}) async {
    try {
      final url =
          '$_openLibraryApi/search.json?q=${Uri.encodeComponent(query)}&limit=$limit';
      _logger.i('Searching books: $url');

      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 10),
            onTimeout: () => http.Response('Timeout', 408),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final docs = data['docs'] as List? ?? [];

        return docs.map<CachedBook>((doc) {
          return CachedBook(
            id: doc['key']?.toString().replaceAll('/works/', '') ?? '',
            title: doc['title'] ?? 'Unknown Title',
            author: (doc['author_name'] as List?)?.isNotEmpty == true
                ? doc['author_name'][0]
                : 'Unknown Author',
            coverId: doc['cover_i']?.toString(),
            subject: (doc['subject'] as List?)?.isNotEmpty == true
                ? doc['subject'][0]
                : 'General',
            description: null,
            firstPublishYear: doc['first_publish_year']?.toString(),
            editionCount: doc['edition_count'] ?? 0,
          );
        }).toList();
      }
      return [];
    } catch (e, stackTrace) {
      _logger.e('Error searching books', error: e, stackTrace: stackTrace);
      return [];
    }
  }

  /// Get book details
  static Future<CachedBook?> getBookDetails(String workId) async {
    try {
      // Check cache
      final cached = _booksBox?.get('book_$workId');
      if (cached != null) {
        return CachedBook.fromJson(Map<String, dynamic>.from(cached));
      }

      final url = '$_openLibraryApi/works/$workId.json';
      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Get author details
        String author = 'Unknown Author';
        if (data['authors'] != null && (data['authors'] as List).isNotEmpty) {
          final authorKey = data['authors'][0]['author']['key'];
          final authorResponse =
              await http.get(Uri.parse('$_openLibraryApi$authorKey.json'));
          if (authorResponse.statusCode == 200) {
            final authorData = json.decode(authorResponse.body);
            author = authorData['name'] ?? 'Unknown Author';
          }
        }

        final book = CachedBook(
          id: workId,
          title: data['title'] ?? 'Unknown Title',
          author: author,
          coverId: data['covers']?.isNotEmpty == true
              ? data['covers'][0].toString()
              : null,
          subject: (data['subjects'] as List?)?.isNotEmpty == true
              ? data['subjects'][0]
              : 'General',
          description: data['description'] is String
              ? data['description']
              : data['description']?['value'],
          firstPublishYear: data['first_publish_date']?.toString(),
          editionCount: 0,
        );

        // Cache book details
        await _booksBox?.put('book_$workId', book.toJson());
        return book;
      }
      return null;
    } catch (e, stackTrace) {
      _logger.e('Error getting book details', error: e, stackTrace: stackTrace);
      return null;
    }
  }

  /// Add book to user's library
  static Future<void> addToUserLibrary(String userId, CachedBook book) async {
    final key = '${userId}_books';
    final userBooks =
        List<Map<String, dynamic>>.from(_userBooksBox?.get(key) ?? []);

    // Check if already in library
    if (userBooks.any((b) => b['id'] == book.id)) {
      return;
    }

    userBooks.add({
      ...book.toJson(),
      'addedAt': DateTime.now().toIso8601String(),
      'readProgress': 0,
    });

    await _userBooksBox?.put(key, userBooks);
    _logger.i('Added book ${book.title} to user library');
  }

  /// Remove book from user's library
  static Future<void> removeFromUserLibrary(
      String userId, String bookId) async {
    final key = '${userId}_books';
    final userBooks =
        List<Map<String, dynamic>>.from(_userBooksBox?.get(key) ?? []);
    userBooks.removeWhere((b) => b['id'] == bookId);
    await _userBooksBox?.put(key, userBooks);
    _logger.i('Removed book $bookId from user library');
  }

  /// Get user's library books
  static List<CachedBook> getUserLibrary(String userId) {
    final key = '${userId}_books';
    final userBooks = _userBooksBox?.get(key);
    if (userBooks == null) return [];
    return List<Map<String, dynamic>>.from(userBooks)
        .map((b) => CachedBook.fromJson(b))
        .toList();
  }

  /// Update reading progress
  static Future<void> updateReadingProgress(
      String userId, String bookId, int progress) async {
    final key = '${userId}_${bookId}_progress';
    await _readingProgressBox?.put(key, {
      'progress': progress,
      'lastRead': DateTime.now().toIso8601String(),
    });

    // Also update in user library
    final libraryKey = '${userId}_books';
    final userBooks =
        List<Map<String, dynamic>>.from(_userBooksBox?.get(libraryKey) ?? []);
    final index = userBooks.indexWhere((b) => b['id'] == bookId);
    if (index != -1) {
      userBooks[index]['readProgress'] = progress;
      userBooks[index]['lastReadAt'] = DateTime.now().toIso8601String();
      await _userBooksBox?.put(libraryKey, userBooks);
    }
  }

  /// Get reading progress
  static Map<String, dynamic>? getReadingProgress(
      String userId, String bookId) {
    final key = '${userId}_${bookId}_progress';
    final data = _readingProgressBox?.get(key);
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  /// Get all books with progress (for continue reading)
  static List<CachedBook> getBooksInProgress(String userId) {
    final userBooks = getUserLibrary(userId);
    return userBooks.where((book) {
      final progress = getReadingProgress(userId, book.id);
      final progressValue = progress?['progress'] ?? 0;
      return progressValue > 0 && progressValue < 100;
    }).toList();
  }

  /// Clear all cached data
  static Future<void> clearCache() async {
    await _booksBox?.clear();
    _logger.i('Book cache cleared');
  }

  /// Clear user library
  static Future<void> clearUserLibrary(String userId) async {
    final key = '${userId}_books';
    await _userBooksBox?.delete(key);
    _logger.i('User library cleared for $userId');
  }

  static List<CachedBook> _parseBookList(dynamic data) {
    return List<Map<String, dynamic>>.from(data)
        .map((b) => CachedBook.fromJson(b))
        .toList();
  }

  /// Get cover URL from cover ID
  static String getCoverUrl(String? coverId, {String size = 'M'}) {
    if (coverId == null || coverId.isEmpty) {
      return '';
    }
    return 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';
  }
}

/// Cached book model
class CachedBook {
  final String id;
  final String title;
  final String author;
  final String? coverId;
  final String subject;
  final String? description;
  final String? firstPublishYear;
  final int editionCount;
  final int readProgress;
  final DateTime? addedAt;
  final DateTime? lastReadAt;

  CachedBook({
    required this.id,
    required this.title,
    required this.author,
    this.coverId,
    required this.subject,
    this.description,
    this.firstPublishYear,
    this.editionCount = 0,
    this.readProgress = 0,
    this.addedAt,
    this.lastReadAt,
  });

  String get coverUrl => BookCacheService.getCoverUrl(coverId, size: 'M');
  String get coverUrlLarge => BookCacheService.getCoverUrl(coverId, size: 'L');

  factory CachedBook.fromJson(Map<String, dynamic> json) {
    return CachedBook(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Unknown Title',
      author: json['author'] ?? 'Unknown Author',
      coverId: json['coverId'],
      subject: json['subject'] ?? 'General',
      description: json['description'],
      firstPublishYear: json['firstPublishYear'],
      editionCount: json['editionCount'] ?? 0,
      readProgress: json['readProgress'] ?? 0,
      addedAt: json['addedAt'] != null ? DateTime.parse(json['addedAt']) : null,
      lastReadAt: json['lastReadAt'] != null
          ? DateTime.parse(json['lastReadAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'coverId': coverId,
      'subject': subject,
      'description': description,
      'firstPublishYear': firstPublishYear,
      'editionCount': editionCount,
      'readProgress': readProgress,
      'addedAt': addedAt?.toIso8601String(),
      'lastReadAt': lastReadAt?.toIso8601String(),
    };
  }

  CachedBook copyWith({
    String? id,
    String? title,
    String? author,
    String? coverId,
    String? subject,
    String? description,
    String? firstPublishYear,
    int? editionCount,
    int? readProgress,
    DateTime? addedAt,
    DateTime? lastReadAt,
  }) {
    return CachedBook(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      coverId: coverId ?? this.coverId,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      firstPublishYear: firstPublishYear ?? this.firstPublishYear,
      editionCount: editionCount ?? this.editionCount,
      readProgress: readProgress ?? this.readProgress,
      addedAt: addedAt ?? this.addedAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
    );
  }
}
