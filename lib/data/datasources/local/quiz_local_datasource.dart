import 'package:hive_flutter/hive_flutter.dart';
import '../../models/quiz_model.dart';

/// Local datasource for quizzes using Hive
class QuizLocalDatasource {
  static const String _quizzesBoxName = 'quizzes';
  static const String _questionsBoxName = 'quiz_questions';
  static const String _attemptsBoxName = 'quiz_attempts';

  Box<Map>? _quizzesBox;
  Box<Map>? _questionsBox;
  Box<Map>? _attemptsBox;

  Future<void> init() async {
    _quizzesBox = await Hive.openBox<Map>(_quizzesBoxName);
    _questionsBox = await Hive.openBox<Map>(_questionsBoxName);
    _attemptsBox = await Hive.openBox<Map>(_attemptsBoxName);
  }

  Box<Map> get _quizzes {
    if (_quizzesBox == null || !_quizzesBox!.isOpen) {
      throw Exception('Quizzes box not initialized. Call init() first.');
    }
    return _quizzesBox!;
  }

  Box<Map> get _questions {
    if (_questionsBox == null || !_questionsBox!.isOpen) {
      throw Exception('Questions box not initialized. Call init() first.');
    }
    return _questionsBox!;
  }

  Box<Map> get _attempts {
    if (_attemptsBox == null || !_attemptsBox!.isOpen) {
      throw Exception('Attempts box not initialized. Call init() first.');
    }
    return _attemptsBox!;
  }

  // ==================== QUIZZES ====================

  /// Get all cached quizzes
  Future<List<QuizModel>> getAllQuizzes() async {
    final quizzes = _quizzes.values.map((data) {
      return QuizModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();
    return quizzes..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Get published quizzes for a grade level
  Future<List<QuizModel>> getQuizzesForGrade(int gradeLevel) async {
    final allQuizzes = await getAllQuizzes();
    return allQuizzes
        .where((q) =>
            q.isPublished &&
            (q.gradeLevel == null || q.gradeLevel == gradeLevel))
        .toList();
  }

  /// Get quizzes by subject
  Future<List<QuizModel>> getQuizzesBySubject(String subject) async {
    final allQuizzes = await getAllQuizzes();
    return allQuizzes
        .where((q) =>
            q.isPublished && q.subject.toLowerCase() == subject.toLowerCase())
        .toList();
  }

  /// Get competition quizzes
  Future<List<QuizModel>> getCompetitions() async {
    final allQuizzes = await getAllQuizzes();
    return allQuizzes.where((q) => q.isCompetition && q.isActive).toList();
  }

  /// Get quizzes created by a teacher
  Future<List<QuizModel>> getTeacherQuizzes(String teacherId) async {
    final allQuizzes = await getAllQuizzes();
    return allQuizzes.where((q) => q.createdBy == teacherId).toList();
  }

  /// Get a specific quiz
  Future<QuizModel?> getQuiz(String id) async {
    final data = _quizzes.get(id);
    if (data == null) return null;
    return QuizModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// Get quiz with questions
  Future<QuizModel?> getQuizWithQuestions(String id) async {
    final quiz = await getQuiz(id);
    if (quiz == null) return null;

    final questions = await getQuestionsForQuiz(id);
    return quiz.copyWith(questions: questions);
  }

  /// Save a quiz
  Future<void> saveQuiz(QuizModel quiz) async {
    await _quizzes.put(quiz.id, quiz.toJson());

    // Also save questions if present
    if (quiz.questions != null) {
      for (final question in quiz.questions!) {
        await saveQuestion(question);
      }
    }
  }

  /// Save multiple quizzes
  Future<void> saveQuizzes(List<QuizModel> quizzes) async {
    for (final quiz in quizzes) {
      await saveQuiz(quiz);
    }
  }

  /// Delete a quiz
  Future<void> deleteQuiz(String id) async {
    await _quizzes.delete(id);
    // Also delete questions
    final questions = await getQuestionsForQuiz(id);
    for (final q in questions) {
      await _questions.delete(q.id);
    }
  }

  // ==================== QUESTIONS ====================

  /// Get questions for a quiz
  Future<List<QuestionModel>> getQuestionsForQuiz(String quizId) async {
    final allQuestions = _questions.values.map((data) {
      return QuestionModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();

    return allQuestions.where((q) => q.quizId == quizId).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }

  /// Save a question
  Future<void> saveQuestion(QuestionModel question) async {
    await _questions.put(question.id, question.toJson());
  }

  /// Save multiple questions
  Future<void> saveQuestions(List<QuestionModel> questions) async {
    final entries = {for (var q in questions) q.id: q.toJson()};
    await _questions.putAll(entries);
  }

  // ==================== ATTEMPTS ====================

  /// Get all attempts for a user
  Future<List<QuizAttemptModel>> getUserAttempts(String userId) async {
    final allAttempts = _attempts.values.map((data) {
      return QuizAttemptModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();

    return allAttempts.where((a) => a.userId == userId).toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  /// Get attempt for a specific quiz by a user
  Future<QuizAttemptModel?> getUserQuizAttempt(
      String userId, String quizId) async {
    final allAttempts = _attempts.values.map((data) {
      return QuizAttemptModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();

    try {
      return allAttempts
          .firstWhere((a) => a.userId == userId && a.quizId == quizId);
    } catch (_) {
      return null;
    }
  }

  /// Get completed attempts for a quiz (for leaderboard)
  Future<List<QuizAttemptModel>> getQuizAttempts(String quizId) async {
    final allAttempts = _attempts.values.map((data) {
      return QuizAttemptModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();

    return allAttempts
        .where((a) => a.quizId == quizId && a.isCompleted)
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));
  }

  /// Save an attempt
  Future<void> saveAttempt(QuizAttemptModel attempt) async {
    await _attempts.put(attempt.id, attempt.toJson());
  }

  /// Get in-progress attempt
  Future<QuizAttemptModel?> getInProgressAttempt(String userId) async {
    final attempts = await getUserAttempts(userId);
    try {
      return attempts.firstWhere((a) => !a.isCompleted);
    } catch (_) {
      return null;
    }
  }

  // ==================== PUBLISHED QUIZZES ====================

  /// Get published quizzes with optional grade level filter
  Future<List<QuizModel>> getPublishedQuizzes({int? gradeLevel}) async {
    final allQuizzes = await getAllQuizzes();
    return allQuizzes.where((q) {
      if (!q.isPublished) return false;
      if (gradeLevel != null &&
          q.gradeLevel != null &&
          q.gradeLevel != gradeLevel) {
        return false;
      }
      return true;
    }).toList();
  }

  // ==================== LEADERBOARD ====================

  /// Get leaderboard for a quiz (sorted by score descending)
  Future<List<LeaderboardEntry>> getLeaderboard(String quizId) async {
    final attempts = await getQuizAttempts(quizId);
    return attempts.asMap().entries.map((entry) {
      final attempt = entry.value;
      return LeaderboardEntry(
        rank: entry.key + 1,
        userId: attempt.userId,
        userName: attempt.userName ?? 'Unknown',
        score: attempt.score,
        totalPoints: attempt.totalPoints,
        percentage: attempt.percentage,
        completedAt: attempt.completedAt,
      );
    }).toList();
  }

  /// Save leaderboard for a quiz
  Future<void> saveLeaderboard(
      String quizId, List<LeaderboardEntry> entries) async {
    final leaderboardBox = await Hive.openBox('leaderboards');
    await leaderboardBox.put(quizId, entries.map((e) => e.toJson()).toList());
  }

  // ==================== PENDING SYNC ====================

  /// Add attempt to pending sync queue
  Future<void> addToPendingSync(QuizAttemptModel attempt) async {
    final pendingBox = await Hive.openBox('quiz_pending_sync');
    await pendingBox.put(attempt.id, attempt.toJson());
  }

  /// Get all pending sync attempts
  Future<List<QuizAttemptModel>> getPendingSyncAttempts() async {
    final pendingBox = await Hive.openBox('quiz_pending_sync');
    return pendingBox.values.map((data) {
      return QuizAttemptModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();
  }

  /// Mark attempt as synced
  Future<void> markAsSynced(String attemptId) async {
    final pendingBox = await Hive.openBox('quiz_pending_sync');
    await pendingBox.delete(attemptId);
  }

  // ==================== UTILITY ====================

  /// Clear all quiz data
  Future<void> clearAll() async {
    await _quizzes.clear();
    await _questions.clear();
    await _attempts.clear();
  }

  /// Get last sync time
  Future<DateTime?> getLastSyncTime() async {
    final syncBox = await Hive.openBox('sync_metadata');
    final timestamp = syncBox.get('quiz_last_sync');
    if (timestamp != null) {
      return DateTime.parse(timestamp as String);
    }
    return null;
  }

  /// Set last sync time
  Future<void> setLastSyncTime(DateTime time) async {
    final syncBox = await Hive.openBox('sync_metadata');
    await syncBox.put('quiz_last_sync', time.toIso8601String());
  }

  /// Get all unique subjects
  Future<List<String>> getSubjects() async {
    final allQuizzes = await getAllQuizzes();
    final subjects = allQuizzes.map((q) => q.subject).toSet().toList();
    subjects.sort();
    return subjects;
  }
}
