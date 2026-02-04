import 'dart:async';
import '../datasources/local/quiz_local_datasource.dart';
import '../datasources/remote/quiz_remote_datasource.dart';
import '../models/quiz_model.dart';
import '../../core/services/connectivity_service.dart';

/// Repository for quizzes with offline-first support
class QuizRepository {
  final QuizLocalDatasource _localDatasource;
  final QuizRemoteDatasource _remoteDatasource;

  QuizRepository({
    required QuizLocalDatasource localDatasource,
    required QuizRemoteDatasource remoteDatasource,
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource;

  // ==================== QUIZZES ====================

  /// Get published quizzes with offline-first approach
  Future<List<QuizModel>> getPublishedQuizzes({int? gradeLevel}) async {
    // Get local first
    final localQuizzes =
        await _localDatasource.getPublishedQuizzes(gradeLevel: gradeLevel);
    if (localQuizzes.isNotEmpty) {
      _syncQuizzesInBackground(gradeLevel);
      return localQuizzes;
    }

    if (ConnectivityService.isOnline) {
      try {
        final remoteQuizzes =
            await _remoteDatasource.getPublishedQuizzes(gradeLevel: gradeLevel);
        for (final quiz in remoteQuizzes) {
          await _localDatasource.saveQuiz(quiz);
        }
        return remoteQuizzes;
      } catch (e) {
        return localQuizzes;
      }
    }

    return localQuizzes;
  }

  /// Sync quizzes in background
  Future<void> _syncQuizzesInBackground(int? gradeLevel) async {
    if (!ConnectivityService.isOnline) return;

    try {
      final remoteQuizzes =
          await _remoteDatasource.getPublishedQuizzes(gradeLevel: gradeLevel);
      for (final quiz in remoteQuizzes) {
        await _localDatasource.saveQuiz(quiz);
      }
    } catch (e) {
      // Silently fail
    }
  }

  /// Get quizzes by subject
  Future<List<QuizModel>> getQuizzesBySubject(String subject) async {
    final localQuizzes = await _localDatasource.getQuizzesBySubject(subject);
    if (localQuizzes.isNotEmpty) return localQuizzes;

    if (ConnectivityService.isOnline) {
      try {
        final remoteQuizzes =
            await _remoteDatasource.getQuizzesBySubject(subject);
        for (final quiz in remoteQuizzes) {
          await _localDatasource.saveQuiz(quiz);
        }
        return remoteQuizzes;
      } catch (e) {
        return localQuizzes;
      }
    }

    return localQuizzes;
  }

  /// Get competitions
  Future<List<QuizModel>> getCompetitions() async {
    final localCompetitions = await _localDatasource.getCompetitions();
    if (localCompetitions.isNotEmpty) {
      _syncCompetitionsInBackground();
      return localCompetitions;
    }

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.getCompetitions();
      } catch (e) {
        return localCompetitions;
      }
    }

    return localCompetitions;
  }

  /// Sync competitions in background
  Future<void> _syncCompetitionsInBackground() async {
    if (!ConnectivityService.isOnline) return;

    try {
      final competitions = await _remoteDatasource.getCompetitions();
      for (final competition in competitions) {
        await _localDatasource.saveQuiz(competition);
      }
    } catch (e) {
      // Silently fail
    }
  }

  /// Get quizzes created by a teacher
  Future<List<QuizModel>> getTeacherQuizzes(String teacherId) async {
    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.getTeacherQuizzes(teacherId);
      } catch (e) {
        return [];
      }
    }
    return [];
  }

  /// Get a specific quiz
  Future<QuizModel?> getQuiz(String id) async {
    // Check local first
    final localQuiz = await _localDatasource.getQuiz(id);
    if (localQuiz != null) return localQuiz;

    if (ConnectivityService.isOnline) {
      try {
        final remoteQuiz = await _remoteDatasource.getQuiz(id);
        if (remoteQuiz != null) {
          await _localDatasource.saveQuiz(remoteQuiz);
        }
        return remoteQuiz;
      } catch (e) {
        return null;
      }
    }

    return null;
  }

  /// Get quiz with questions
  Future<QuizModel?> getQuizWithQuestions(String id) async {
    // Check local first
    final localQuiz = await _localDatasource.getQuizWithQuestions(id);
    if (localQuiz != null && (localQuiz.questions?.isNotEmpty ?? false)) {
      return localQuiz;
    }

    if (ConnectivityService.isOnline) {
      try {
        final remoteQuiz = await _remoteDatasource.getQuizWithQuestions(id);
        if (remoteQuiz != null) {
          await _localDatasource.saveQuiz(remoteQuiz);
          if (remoteQuiz.questions != null) {
            for (final question in remoteQuiz.questions!) {
              await _localDatasource.saveQuestion(question);
            }
          }
        }
        return remoteQuiz;
      } catch (e) {
        return localQuiz;
      }
    }

    return localQuiz;
  }

  /// Create a quiz (online only)
  Future<QuizModel?> createQuiz(QuizModel quiz) async {
    if (!ConnectivityService.isOnline) return null;

    try {
      return _remoteDatasource.createQuiz(quiz);
    } catch (e) {
      return null;
    }
  }

  /// Update a quiz (online only)
  Future<QuizModel?> updateQuiz(QuizModel quiz) async {
    if (!ConnectivityService.isOnline) return null;

    try {
      return _remoteDatasource.updateQuiz(quiz);
    } catch (e) {
      return null;
    }
  }

  /// Delete a quiz (online only)
  Future<bool> deleteQuiz(String id) async {
    if (!ConnectivityService.isOnline) return false;

    try {
      await _remoteDatasource.deleteQuiz(id);
      await _localDatasource.deleteQuiz(id);
      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== QUESTIONS ====================

  /// Add a question (online only)
  Future<QuestionModel?> addQuestion(QuestionModel question) async {
    if (!ConnectivityService.isOnline) return null;

    try {
      return _remoteDatasource.addQuestion(question);
    } catch (e) {
      return null;
    }
  }

  /// Update a question (online only)
  Future<QuestionModel?> updateQuestion(QuestionModel question) async {
    if (!ConnectivityService.isOnline) return null;

    try {
      return _remoteDatasource.updateQuestion(question);
    } catch (e) {
      return null;
    }
  }

  /// Delete a question (online only)
  Future<bool> deleteQuestion(String id) async {
    if (!ConnectivityService.isOnline) return false;

    try {
      await _remoteDatasource.deleteQuestion(id);
      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== ATTEMPTS ====================

  /// Get user's quiz attempts
  Future<List<QuizAttemptModel>> getUserAttempts(String userId) async {
    final localAttempts = await _localDatasource.getUserAttempts(userId);
    if (localAttempts.isNotEmpty) {
      _syncAttemptsInBackground(userId);
      return localAttempts;
    }

    if (ConnectivityService.isOnline) {
      try {
        final remoteAttempts = await _remoteDatasource.getUserAttempts(userId);
        for (final attempt in remoteAttempts) {
          await _localDatasource.saveAttempt(attempt);
        }
        return remoteAttempts;
      } catch (e) {
        return localAttempts;
      }
    }

    return localAttempts;
  }

  /// Sync attempts in background
  Future<void> _syncAttemptsInBackground(String userId) async {
    if (!ConnectivityService.isOnline) return;

    try {
      final remoteAttempts = await _remoteDatasource.getUserAttempts(userId);
      for (final attempt in remoteAttempts) {
        await _localDatasource.saveAttempt(attempt);
      }
    } catch (e) {
      // Silently fail
    }
  }

  /// Get user's attempt for a specific quiz
  Future<QuizAttemptModel?> getUserQuizAttempt(
      String userId, String quizId) async {
    final localAttempt =
        await _localDatasource.getUserQuizAttempt(userId, quizId);
    if (localAttempt != null) return localAttempt;

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.getUserQuizAttempt(userId, quizId);
      } catch (e) {
        return null;
      }
    }

    return null;
  }

  /// Start a quiz attempt
  Future<QuizAttemptModel?> startAttempt(String userId, String quizId) async {
    // Create locally first
    final localAttempt = QuizAttemptModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      quizId: quizId,
      userId: userId,
      startedAt: DateTime.now(),
      answers: {},
      isCompleted: false,
    );
    await _localDatasource.saveAttempt(localAttempt);

    if (ConnectivityService.isOnline) {
      try {
        final remoteAttempt =
            await _remoteDatasource.startAttempt(userId, quizId);
        await _localDatasource.saveAttempt(remoteAttempt);
        return remoteAttempt;
      } catch (e) {
        return localAttempt;
      }
    }

    return localAttempt;
  }

  /// Save quiz progress (offline-first)
  Future<QuizAttemptModel> saveProgress(QuizAttemptModel attempt) async {
    await _localDatasource.saveAttempt(attempt);

    if (ConnectivityService.isOnline) {
      try {
        final updated = await _remoteDatasource.updateAttempt(attempt);
        await _localDatasource.saveAttempt(updated);
        return updated;
      } catch (e) {
        await _localDatasource.addToPendingSync(attempt);
        return attempt;
      }
    } else {
      await _localDatasource.addToPendingSync(attempt);
      return attempt;
    }
  }

  /// Submit quiz attempt
  Future<QuizAttemptModel> submitAttempt(
      QuizAttemptModel attempt, QuizModel quiz) async {
    // Calculate score
    int score = 0;
    int totalPoints = 0;

    if (quiz.questions != null) {
      for (final question in quiz.questions!) {
        totalPoints += question.points;
        final userAnswer = attempt.answers[question.id];
        if (userAnswer == question.correctAnswer) {
          score += question.points;
        }
      }
    }

    final completedAttempt = attempt.copyWith(
      score: score,
      totalPoints: totalPoints,
      percentage: totalPoints > 0 ? (score / totalPoints) * 100 : 0,
      completedAt: DateTime.now(),
      isCompleted: true,
    );

    return saveProgress(completedAttempt);
  }

  /// Check if user has attempted a quiz
  Future<bool> hasAttempted(String userId, String quizId) async {
    final localAttempt =
        await _localDatasource.getUserQuizAttempt(userId, quizId);
    if (localAttempt != null) return true;

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.hasAttempted(userId, quizId);
      } catch (e) {
        return false;
      }
    }

    return false;
  }

  // ==================== LEADERBOARD ====================

  /// Get leaderboard for a quiz
  Future<List<LeaderboardEntry>> getLeaderboard(String quizId,
      {int limit = 50}) async {
    final localLeaderboard = await _localDatasource.getLeaderboard(quizId);
    if (localLeaderboard.isNotEmpty) {
      _syncLeaderboardInBackground(quizId);
      return localLeaderboard;
    }

    if (ConnectivityService.isOnline) {
      try {
        final remoteLeaderboard =
            await _remoteDatasource.getLeaderboard(quizId, limit: limit);
        await _localDatasource.saveLeaderboard(quizId, remoteLeaderboard);
        return remoteLeaderboard;
      } catch (e) {
        return localLeaderboard;
      }
    }

    return localLeaderboard;
  }

  /// Sync leaderboard in background
  Future<void> _syncLeaderboardInBackground(String quizId) async {
    if (!ConnectivityService.isOnline) return;

    try {
      final leaderboard = await _remoteDatasource.getLeaderboard(quizId);
      await _localDatasource.saveLeaderboard(quizId, leaderboard);
    } catch (e) {
      // Silently fail
    }
  }

  // ==================== SYNC ====================

  /// Sync pending attempts
  Future<int> syncPendingAttempts() async {
    if (!ConnectivityService.isOnline) return 0;

    final pending = await _localDatasource.getPendingSyncAttempts();
    if (pending.isEmpty) return 0;

    int synced = 0;
    for (final attempt in pending) {
      try {
        await _remoteDatasource.updateAttempt(attempt);
        await _localDatasource.markAsSynced(attempt.id);
        synced++;
      } catch (e) {
        // Continue with next
      }
    }

    return synced;
  }

  /// Get pending sync count
  Future<int> getPendingSyncCount() async {
    final pending = await _localDatasource.getPendingSyncAttempts();
    return pending.length;
  }

  /// Force sync from server
  Future<void> syncFromServer() async {
    if (!ConnectivityService.isOnline) return;

    try {
      final quizzes = await _remoteDatasource.getPublishedQuizzes();
      for (final quiz in quizzes) {
        await _localDatasource.saveQuiz(quiz);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Clear local cache
  Future<void> clearCache() async {
    await _localDatasource.clearAll();
  }
}
