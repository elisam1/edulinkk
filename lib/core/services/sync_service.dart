import 'dart:async';
import '../../data/repositories/attendance_repository.dart';
import '../../data/repositories/message_repository.dart';
import '../../data/repositories/quiz_repository.dart';
import '../../data/repositories/library_repository.dart';
import 'connectivity_service.dart';

/// Service that handles background synchronization of offline data
class SyncService {
  final AttendanceRepository? _attendanceRepository;
  final MessageRepository? _messageRepository;
  final QuizRepository? _quizRepository;
  final LibraryRepository? _libraryRepository;

  Timer? _syncTimer;
  StreamSubscription<bool>? _connectivitySubscription;
  bool _isSyncing = false;

  final StreamController<SyncStatus> _syncStatusController =
      StreamController<SyncStatus>.broadcast();

  /// Stream of sync status updates
  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;

  SyncService({
    ConnectivityService?
        connectivityService, // kept for API compatibility but not used
    AttendanceRepository? attendanceRepository,
    MessageRepository? messageRepository,
    QuizRepository? quizRepository,
    LibraryRepository? libraryRepository,
  })  : _attendanceRepository = attendanceRepository,
        _messageRepository = messageRepository,
        _quizRepository = quizRepository,
        _libraryRepository = libraryRepository;

  /// Initialize sync service
  Future<void> initialize() async {
    // Listen for connectivity changes
    _connectivitySubscription =
        ConnectivityService.onlineStream.listen((isConnected) {
      if (isConnected) {
        // Sync when coming back online
        syncAll();
      }
    });

    // Start periodic sync (every 5 minutes when online)
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      syncAll();
    });

    // Initial sync if online
    if (ConnectivityService.isOnline) {
      syncAll();
    }
  }

  /// Sync all pending data
  Future<SyncResult> syncAll() async {
    if (_isSyncing) {
      return SyncResult(success: false, message: 'Sync already in progress');
    }

    if (!ConnectivityService.isOnline) {
      return SyncResult(success: false, message: 'No internet connection');
    }

    _isSyncing = true;
    _syncStatusController.add(SyncStatus.syncing);

    final result = SyncResult();

    try {
      // Sync attendance
      if (_attendanceRepository != null) {
        try {
          final synced = await _attendanceRepository.syncPendingRecords();
          result.attendanceSynced = synced;
        } catch (e) {
          result.errors.add('Attendance sync failed: $e');
        }
      }

      // Sync messages
      if (_messageRepository != null) {
        try {
          final synced = await _messageRepository.syncPendingMessages();
          result.messagesSynced = synced;
        } catch (e) {
          result.errors.add('Message sync failed: $e');
        }
      }

      // Sync quiz attempts
      if (_quizRepository != null) {
        try {
          final synced = await _quizRepository.syncPendingAttempts();
          result.quizAttemptsSynced = synced;
        } catch (e) {
          result.errors.add('Quiz sync failed: $e');
        }
      }

      result.success = result.errors.isEmpty;
      result.lastSyncTime = DateTime.now();

      _syncStatusController
          .add(result.success ? SyncStatus.synced : SyncStatus.error);
    } catch (e) {
      result.success = false;
      result.errors.add('Sync failed: $e');
      _syncStatusController.add(SyncStatus.error);
    } finally {
      _isSyncing = false;
    }

    return result;
  }

  /// Sync specific module
  Future<int> syncModule(SyncModule module) async {
    if (!ConnectivityService.isOnline) return 0;

    switch (module) {
      case SyncModule.attendance:
        return _attendanceRepository?.syncPendingRecords() ?? Future.value(0);
      case SyncModule.messages:
        return _messageRepository?.syncPendingMessages() ?? Future.value(0);
      case SyncModule.quiz:
        return _quizRepository?.syncPendingAttempts() ?? Future.value(0);
      case SyncModule.library:
        // Library doesn't have pending uploads, just downloads
        await _libraryRepository?.syncFromServer();
        return 0;
    }
  }

  /// Get pending sync counts
  Future<Map<SyncModule, int>> getPendingSyncCounts() async {
    return {
      SyncModule.attendance:
          await _attendanceRepository?.getPendingSyncCount() ?? 0,
      SyncModule.messages: await _messageRepository?.getPendingSyncCount() ?? 0,
      SyncModule.quiz: await _quizRepository?.getPendingSyncCount() ?? 0,
      SyncModule.library: 0, // Library is download-only
    };
  }

  /// Get total pending sync count
  Future<int> getTotalPendingCount() async {
    final counts = await getPendingSyncCounts();
    return counts.values.reduce((a, b) => a + b);
  }

  /// Force sync from server (download fresh data)
  Future<void> forceSyncFromServer() async {
    if (!ConnectivityService.isOnline) return;

    _syncStatusController.add(SyncStatus.syncing);

    try {
      await Future.wait([
        _libraryRepository?.syncFromServer() ?? Future.value(),
        _quizRepository?.syncFromServer() ?? Future.value(),
      ]);
      _syncStatusController.add(SyncStatus.synced);
    } catch (e) {
      _syncStatusController.add(SyncStatus.error);
      rethrow;
    }
  }

  /// Clear all local caches
  Future<void> clearAllCaches() async {
    await Future.wait([
      _libraryRepository?.clearCache() ?? Future.value(),
      _attendanceRepository?.clearCache() ?? Future.value(),
      _messageRepository?.clearCache() ?? Future.value(),
      _quizRepository?.clearCache() ?? Future.value(),
    ]);
  }

  /// Dispose resources
  void dispose() {
    _syncTimer?.cancel();
    _connectivitySubscription?.cancel();
    _syncStatusController.close();
  }
}

/// Sync status enum
enum SyncStatus {
  idle,
  syncing,
  synced,
  error,
}

/// Modules that can be synced
enum SyncModule {
  attendance,
  messages,
  quiz,
  library,
}

/// Result of a sync operation
class SyncResult {
  bool success;
  String? message;
  DateTime? lastSyncTime;
  int attendanceSynced;
  int messagesSynced;
  int quizAttemptsSynced;
  List<String> errors;

  SyncResult({
    this.success = true,
    this.message,
    this.lastSyncTime,
    this.attendanceSynced = 0,
    this.messagesSynced = 0,
    this.quizAttemptsSynced = 0,
    List<String>? errors,
  }) : errors = errors ?? [];

  int get totalSynced => attendanceSynced + messagesSynced + quizAttemptsSynced;

  @override
  String toString() {
    if (!success) return 'Sync failed: ${errors.join(", ")}';
    return 'Synced: $attendanceSynced attendance, $messagesSynced messages, $quizAttemptsSynced quiz attempts';
  }
}
