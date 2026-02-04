import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

/// Offline storage service using Hive
/// Handles all local data persistence for offline-first functionality
class OfflineStorage {
  static final Logger _logger = Logger();

  // Box names
  static const String _userBox = 'user_data';
  static const String _attendanceBox = 'attendance_data';
  static const String _libraryBox = 'library_data';
  static const String _messagesBox = 'messages_data';
  static const String _syncQueueBox = 'sync_queue';
  static const String _cacheBox = 'cache_data';
  static const String _settingsBox = 'settings';

  static Box? _userBoxInstance;
  static Box? _attendanceBoxInstance;
  static Box? _libraryBoxInstance;
  static Box? _messagesBoxInstance;
  static Box? _syncQueueBoxInstance;
  static Box? _cacheBoxInstance;
  static Box? _settingsBoxInstance;

  /// Initialize all Hive boxes
  static Future<void> initialize() async {
    try {
      _logger.i('Initializing offline storage...');

      await Hive.initFlutter();

      // Open all boxes in parallel for faster startup
      final results = await Future.wait([
        Hive.openBox(_userBox),
        Hive.openBox(_attendanceBox),
        Hive.openBox(_libraryBox),
        Hive.openBox(_messagesBox),
        Hive.openBox(_syncQueueBox),
        Hive.openBox(_cacheBox),
        Hive.openBox(_settingsBox),
      ]);

      _userBoxInstance = results[0];
      _attendanceBoxInstance = results[1];
      _libraryBoxInstance = results[2];
      _messagesBoxInstance = results[3];
      _syncQueueBoxInstance = results[4];
      _cacheBoxInstance = results[5];
      _settingsBoxInstance = results[6];

      _logger.i('Offline storage initialized successfully');
    } catch (e, stackTrace) {
      _logger.e('Failed to initialize offline storage',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  // ============================================
  // USER DATA
  // ============================================

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _userBoxInstance?.put('current_user', userData);
    await _userBoxInstance?.put('last_login', DateTime.now().toIso8601String());
  }

  static Map<String, dynamic>? getUserData() {
    final data = _userBoxInstance?.get('current_user');
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  static Future<void> clearUserData() async {
    await _userBoxInstance?.clear();
  }

  static bool get hasUserData => _userBoxInstance?.get('current_user') != null;

  // ============================================
  // ATTENDANCE DATA
  // ============================================

  static Future<void> saveAttendance(
      String date, String classId, List<Map<String, dynamic>> records) async {
    final key = '${date}_$classId';
    await _attendanceBoxInstance?.put(key, records);

    // Add to sync queue if offline
    await _addToSyncQueue('attendance', key, records);
  }

  static List<Map<String, dynamic>> getAttendance(String date, String classId) {
    final key = '${date}_$classId';
    final data = _attendanceBoxInstance?.get(key);
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(
        data.map((e) => Map<String, dynamic>.from(e)));
  }

  static Future<void> saveAttendanceSummary(
      Map<String, dynamic> summary) async {
    await _attendanceBoxInstance?.put('summary', summary);
  }

  static Map<String, dynamic>? getAttendanceSummary() {
    final data = _attendanceBoxInstance?.get('summary');
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  // ============================================
  // LIBRARY DATA
  // ============================================

  static Future<void> saveBooks(List<Map<String, dynamic>> books) async {
    await _libraryBoxInstance?.put('all_books', books);
    await _libraryBoxInstance?.put(
        'books_updated', DateTime.now().toIso8601String());
  }

  static List<Map<String, dynamic>> getBooks() {
    final data = _libraryBoxInstance?.get('all_books');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(
        data.map((e) => Map<String, dynamic>.from(e)));
  }

  static Future<void> saveDownloadedBook(
      String bookId, Map<String, dynamic> bookData) async {
    await _libraryBoxInstance?.put('book_$bookId', bookData);

    // Track downloaded books
    final downloadedIds = getDownloadedBookIds();
    if (!downloadedIds.contains(bookId)) {
      downloadedIds.add(bookId);
      await _libraryBoxInstance?.put('downloaded_ids', downloadedIds);
    }
  }

  static Map<String, dynamic>? getDownloadedBook(String bookId) {
    final data = _libraryBoxInstance?.get('book_$bookId');
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  static List<String> getDownloadedBookIds() {
    final data = _libraryBoxInstance?.get('downloaded_ids');
    if (data == null) return [];
    return List<String>.from(data);
  }

  // ============================================
  // MESSAGES DATA
  // ============================================

  static Future<void> saveMessages(List<Map<String, dynamic>> messages) async {
    await _messagesBoxInstance?.put('all_messages', messages);
  }

  static List<Map<String, dynamic>> getMessages() {
    final data = _messagesBoxInstance?.get('all_messages');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(
        data.map((e) => Map<String, dynamic>.from(e)));
  }

  static Future<void> saveDraftMessage(Map<String, dynamic> message) async {
    final drafts = getDraftMessages();
    drafts.add(message);
    await _messagesBoxInstance?.put('drafts', drafts);
  }

  static List<Map<String, dynamic>> getDraftMessages() {
    final data = _messagesBoxInstance?.get('drafts');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(
        data.map((e) => Map<String, dynamic>.from(e)));
  }

  // ============================================
  // SYNC QUEUE (for offline actions)
  // ============================================

  static Future<void> _addToSyncQueue(
      String type, String key, dynamic data) async {
    final queue = getSyncQueue();
    queue.add({
      'type': type,
      'key': key,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
    });
    await _syncQueueBoxInstance?.put('queue', queue);
  }

  static List<Map<String, dynamic>> getSyncQueue() {
    final data = _syncQueueBoxInstance?.get('queue');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(
        data.map((e) => Map<String, dynamic>.from(e)));
  }

  static Future<void> clearSyncQueue() async {
    await _syncQueueBoxInstance?.put('queue', []);
  }

  static Future<void> removeFromSyncQueue(int index) async {
    final queue = getSyncQueue();
    if (index < queue.length) {
      queue.removeAt(index);
      await _syncQueueBoxInstance?.put('queue', queue);
    }
  }

  static int get pendingSyncCount => getSyncQueue().length;

  // ============================================
  // CACHE DATA
  // ============================================

  static Future<void> cacheData(String key, dynamic data,
      {Duration? expiry}) async {
    final cacheEntry = {
      'data': data,
      'cached_at': DateTime.now().toIso8601String(),
      'expires_at':
          expiry != null ? DateTime.now().add(expiry).toIso8601String() : null,
    };
    await _cacheBoxInstance?.put(key, cacheEntry);
  }

  static dynamic getCachedData(String key) {
    final entry = _cacheBoxInstance?.get(key);
    if (entry == null) return null;

    final expiresAt = entry['expires_at'];
    if (expiresAt != null) {
      final expiry = DateTime.parse(expiresAt);
      if (DateTime.now().isAfter(expiry)) {
        // Cache expired, remove it
        _cacheBoxInstance?.delete(key);
        return null;
      }
    }

    return entry['data'];
  }

  static Future<void> clearCache() async {
    await _cacheBoxInstance?.clear();
  }

  // ============================================
  // SETTINGS
  // ============================================

  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBoxInstance?.put(key, value);
  }

  static T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBoxInstance?.get(key, defaultValue: defaultValue) as T?;
  }

  static bool get isFirstLaunch =>
      getSetting<bool>('first_launch', defaultValue: true) ?? true;

  static Future<void> setFirstLaunchComplete() async {
    await saveSetting('first_launch', false);
  }

  static String? get lastSyncTime => getSetting<String>('last_sync_time');

  static Future<void> setLastSyncTime() async {
    await saveSetting('last_sync_time', DateTime.now().toIso8601String());
  }

  // ============================================
  // UTILITY
  // ============================================

  static Future<void> clearAllData() async {
    await Future.wait([
      _userBoxInstance?.clear() ?? Future.value(),
      _attendanceBoxInstance?.clear() ?? Future.value(),
      _libraryBoxInstance?.clear() ?? Future.value(),
      _messagesBoxInstance?.clear() ?? Future.value(),
      _syncQueueBoxInstance?.clear() ?? Future.value(),
      _cacheBoxInstance?.clear() ?? Future.value(),
    ]);
  }

  static Future<int> getStorageSize() async {
    // Rough estimate of storage used
    int size = 0;
    size += _userBoxInstance?.length ?? 0;
    size += _attendanceBoxInstance?.length ?? 0;
    size += _libraryBoxInstance?.length ?? 0;
    size += _messagesBoxInstance?.length ?? 0;
    size += _syncQueueBoxInstance?.length ?? 0;
    size += _cacheBoxInstance?.length ?? 0;
    return size;
  }
}
