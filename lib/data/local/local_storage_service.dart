import 'package:hive/hive.dart';
import 'package:logger/logger.dart';
import '../../core/constants/app_constants.dart';

/// Local storage service using Hive
///
/// Provides offline-first data storage for the app.
/// All data is stored locally and synced with Supabase when online.
class LocalStorageService {
  final Logger _logger = Logger();

  /// Get a Hive box by name
  Box _getBox(String boxName) {
    return Hive.box(boxName);
  }

  /// Save data to local storage
  Future<void> save(String boxName, String key, dynamic value) async {
    try {
      final box = _getBox(boxName);
      await box.put(key, value);
      _logger.d('Saved to $boxName: $key');
    } catch (e) {
      _logger.e('Error saving to $boxName: $e');
      rethrow;
    }
  }

  /// Get data from local storage
  dynamic get(String boxName, String key, {dynamic defaultValue}) {
    try {
      final box = _getBox(boxName);
      return box.get(key, defaultValue: defaultValue);
    } catch (e) {
      _logger.e('Error getting from $boxName: $e');
      return defaultValue;
    }
  }

  /// Delete data from local storage
  Future<void> delete(String boxName, String key) async {
    try {
      final box = _getBox(boxName);
      await box.delete(key);
      _logger.d('Deleted from $boxName: $key');
    } catch (e) {
      _logger.e('Error deleting from $boxName: $e');
      rethrow;
    }
  }

  /// Clear all data from a box
  Future<void> clearBox(String boxName) async {
    try {
      final box = _getBox(boxName);
      await box.clear();
      _logger.i('Cleared box: $boxName');
    } catch (e) {
      _logger.e('Error clearing $boxName: $e');
      rethrow;
    }
  }

  /// Get all keys in a box
  List<dynamic> getKeys(String boxName) {
    try {
      final box = _getBox(boxName);
      return box.keys.toList();
    } catch (e) {
      _logger.e('Error getting keys from $boxName: $e');
      return [];
    }
  }

  /// Get all values in a box
  List<dynamic> getValues(String boxName) {
    try {
      final box = _getBox(boxName);
      return box.values.toList();
    } catch (e) {
      _logger.e('Error getting values from $boxName: $e');
      return [];
    }
  }

  /// Check if a key exists
  bool containsKey(String boxName, String key) {
    try {
      final box = _getBox(boxName);
      return box.containsKey(key);
    } catch (e) {
      _logger.e('Error checking key in $boxName: $e');
      return false;
    }
  }

  /// Save user preference
  Future<void> saveUserPreference(String key, dynamic value) async {
    await save(AppConstants.hiveBoxSettings, key, value);
  }

  /// Get user preference
  dynamic getUserPreference(String key, {dynamic defaultValue}) {
    return get(AppConstants.hiveBoxSettings, key, defaultValue: defaultValue);
  }

  /// Save last sync timestamp
  Future<void> saveLastSyncTime(DateTime timestamp) async {
    await saveUserPreference(
      AppConstants.keyLastSync,
      timestamp.toIso8601String(),
    );
  }

  /// Get last sync timestamp
  DateTime? getLastSyncTime() {
    final syncTimeStr = getUserPreference(AppConstants.keyLastSync);
    if (syncTimeStr != null) {
      try {
        return DateTime.parse(syncTimeStr);
      } catch (e) {
        _logger.e('Error parsing last sync time: $e');
        return null;
      }
    }
    return null;
  }

  /// Clear all app data (for logout)
  Future<void> clearAllData() async {
    _logger.w('Clearing all local data');
    await clearBox(AppConstants.hiveBoxSettings);
    // Add other boxes as needed
    _logger.i('All local data cleared');
  }
}
