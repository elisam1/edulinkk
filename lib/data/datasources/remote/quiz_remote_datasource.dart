import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/quiz_model.dart';

/// Remote datasource for quizzes using Supabase
class QuizRemoteDatasource {
  final SupabaseClient _client;

  QuizRemoteDatasource(this._client);

  // ==================== QUIZZES ====================

  /// Get all published quizzes
  Future<List<QuizModel>> getPublishedQuizzes({int? gradeLevel}) async {
    var query = _client.from('quizzes').select('''
          *,
          creator:profiles!created_by(full_name)
        ''').eq('is_published', true);

    if (gradeLevel != null) {
      query = query.or('grade_level.is.null,grade_level.eq.$gradeLevel');
    }

    final response = await query.order('created_at', ascending: false);
    return (response as List).map((json) {
      json['creator_name'] = json['creator']?['full_name'];
      return QuizModel.fromJson(json);
    }).toList();
  }

  /// Get quizzes by subject
  Future<List<QuizModel>> getQuizzesBySubject(String subject) async {
    final response = await _client
        .from('quizzes')
        .select('''
          *,
          creator:profiles!created_by(full_name)
        ''')
        .eq('is_published', true)
        .eq('subject', subject)
        .order('created_at', ascending: false);

    return (response as List).map((json) {
      json['creator_name'] = json['creator']?['full_name'];
      return QuizModel.fromJson(json);
    }).toList();
  }

  /// Get competition quizzes
  Future<List<QuizModel>> getCompetitions() async {
    final now = DateTime.now().toIso8601String();
    final response = await _client
        .from('quizzes')
        .select('''
          *,
          creator:profiles!created_by(full_name)
        ''')
        .eq('is_published', true)
        .eq('is_competition', true)
        .or('end_time.is.null,end_time.gt.$now')
        .order('start_time', ascending: true);

    return (response as List).map((json) {
      json['creator_name'] = json['creator']?['full_name'];
      return QuizModel.fromJson(json);
    }).toList();
  }

  /// Get quizzes created by a teacher
  Future<List<QuizModel>> getTeacherQuizzes(String teacherId) async {
    final response = await _client
        .from('quizzes')
        .select()
        .eq('created_by', teacherId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => QuizModel.fromJson(json)).toList();
  }

  /// Get a specific quiz
  Future<QuizModel?> getQuiz(String id) async {
    final response = await _client.from('quizzes').select('''
          *,
          creator:profiles!created_by(full_name)
        ''').eq('id', id).maybeSingle();

    if (response == null) return null;
    response['creator_name'] = response['creator']?['full_name'];
    return QuizModel.fromJson(response);
  }

  /// Get quiz with questions
  Future<QuizModel?> getQuizWithQuestions(String id) async {
    final quiz = await getQuiz(id);
    if (quiz == null) return null;

    final questions = await getQuestions(id);
    return quiz.copyWith(questions: questions);
  }

  /// Create a quiz
  Future<QuizModel> createQuiz(QuizModel quiz) async {
    final response = await _client
        .from('quizzes')
        .insert({
          'title': quiz.title,
          'description': quiz.description,
          'subject': quiz.subject,
          'created_by': quiz.createdBy,
          'school_id': quiz.schoolId,
          'grade_level': quiz.gradeLevel,
          'duration_minutes': quiz.durationMinutes,
          'total_questions': quiz.totalQuestions,
          'total_points': quiz.totalPoints,
          'is_published': quiz.isPublished,
          'is_competition': quiz.isCompetition,
          'start_time': quiz.startTime?.toIso8601String(),
          'end_time': quiz.endTime?.toIso8601String(),
        })
        .select()
        .single();

    return QuizModel.fromJson(response);
  }

  /// Update a quiz
  Future<QuizModel> updateQuiz(QuizModel quiz) async {
    final response = await _client
        .from('quizzes')
        .update({
          'title': quiz.title,
          'description': quiz.description,
          'subject': quiz.subject,
          'grade_level': quiz.gradeLevel,
          'duration_minutes': quiz.durationMinutes,
          'total_questions': quiz.totalQuestions,
          'total_points': quiz.totalPoints,
          'is_published': quiz.isPublished,
          'is_competition': quiz.isCompetition,
          'start_time': quiz.startTime?.toIso8601String(),
          'end_time': quiz.endTime?.toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', quiz.id)
        .select()
        .single();

    return QuizModel.fromJson(response);
  }

  /// Delete a quiz
  Future<void> deleteQuiz(String id) async {
    await _client.from('quizzes').delete().eq('id', id);
  }

  // ==================== QUESTIONS ====================

  /// Get questions for a quiz
  Future<List<QuestionModel>> getQuestions(String quizId) async {
    final response = await _client
        .from('quiz_questions')
        .select()
        .eq('quiz_id', quizId)
        .order('order_index', ascending: true);

    return (response as List)
        .map((json) => QuestionModel.fromJson(json))
        .toList();
  }

  /// Add a question
  Future<QuestionModel> addQuestion(QuestionModel question) async {
    final response = await _client
        .from('quiz_questions')
        .insert(question.toJson()..remove('id'))
        .select()
        .single();

    return QuestionModel.fromJson(response);
  }

  /// Update a question
  Future<QuestionModel> updateQuestion(QuestionModel question) async {
    final response = await _client
        .from('quiz_questions')
        .update(question.toJson())
        .eq('id', question.id)
        .select()
        .single();

    return QuestionModel.fromJson(response);
  }

  /// Delete a question
  Future<void> deleteQuestion(String id) async {
    await _client.from('quiz_questions').delete().eq('id', id);
  }

  // ==================== ATTEMPTS ====================

  /// Get user's quiz attempts
  Future<List<QuizAttemptModel>> getUserAttempts(String userId) async {
    final response = await _client
        .from('quiz_attempts')
        .select()
        .eq('user_id', userId)
        .order('started_at', ascending: false);

    return (response as List)
        .map((json) => QuizAttemptModel.fromJson(json))
        .toList();
  }

  /// Get user's attempt for a specific quiz
  Future<QuizAttemptModel?> getUserQuizAttempt(
      String userId, String quizId) async {
    final response = await _client
        .from('quiz_attempts')
        .select()
        .eq('user_id', userId)
        .eq('quiz_id', quizId)
        .maybeSingle();

    if (response == null) return null;
    return QuizAttemptModel.fromJson(response);
  }

  /// Start a quiz attempt
  Future<QuizAttemptModel> startAttempt(String userId, String quizId) async {
    final response = await _client
        .from('quiz_attempts')
        .insert({
          'quiz_id': quizId,
          'user_id': userId,
          'started_at': DateTime.now().toIso8601String(),
          'answers': {},
          'is_completed': false,
        })
        .select()
        .single();

    return QuizAttemptModel.fromJson(response);
  }

  /// Update attempt (save progress)
  Future<QuizAttemptModel> updateAttempt(QuizAttemptModel attempt) async {
    final response = await _client
        .from('quiz_attempts')
        .update({
          'answers': attempt.answers,
          'score': attempt.score,
          'total_points': attempt.totalPoints,
          'percentage': attempt.percentage,
          'completed_at': attempt.completedAt?.toIso8601String(),
          'is_completed': attempt.isCompleted,
        })
        .eq('id', attempt.id)
        .select()
        .single();

    return QuizAttemptModel.fromJson(response);
  }

  /// Get leaderboard for a quiz
  Future<List<LeaderboardEntry>> getLeaderboard(String quizId,
      {int limit = 50}) async {
    final response = await _client
        .from('quiz_attempts')
        .select('''
          *,
          user:profiles!user_id(full_name, school_id),
          user_school:profiles!user_id(schools(name))
        ''')
        .eq('quiz_id', quizId)
        .eq('is_completed', true)
        .order('score', ascending: false)
        .order('completed_at', ascending: true)
        .limit(limit);

    return (response as List).asMap().entries.map((entry) {
      final json = entry.value;
      final startedAt = DateTime.parse(json['started_at']);
      final completedAt = DateTime.parse(json['completed_at']);

      return LeaderboardEntry(
        rank: entry.key + 1,
        userId: json['user_id'],
        userName: json['user']?['full_name'] ?? 'Unknown',
        schoolName: json['user_school']?['schools']?['name'],
        score: json['score'] ?? 0,
        totalPoints: json['total_points'] ?? 0,
        percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
        completionTime: completedAt.difference(startedAt),
        completedAt: completedAt,
      );
    }).toList();
  }

  /// Check if user has attempted a quiz
  Future<bool> hasAttempted(String userId, String quizId) async {
    final response = await _client
        .from('quiz_attempts')
        .select('id')
        .eq('user_id', userId)
        .eq('quiz_id', quizId)
        .maybeSingle();

    return response != null;
  }

  /// Get quizzes updated after a certain time (for sync)
  Future<List<QuizModel>> getQuizzesUpdatedAfter(DateTime time) async {
    final response = await _client
        .from('quizzes')
        .select()
        .gt('updated_at', time.toIso8601String())
        .order('updated_at', ascending: true);

    return (response as List).map((json) => QuizModel.fromJson(json)).toList();
  }
}
