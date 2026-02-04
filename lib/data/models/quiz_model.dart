import 'package:equatable/equatable.dart';

/// Quiz model
class QuizModel extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String subject;
  final String createdBy;
  final String? schoolId;
  final int? gradeLevel;
  final int durationMinutes;
  final int totalQuestions;
  final int totalPoints;
  final bool isPublished;
  final bool isCompetition;
  final DateTime? startTime;
  final DateTime? endTime;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Joined data
  final String? creatorName;
  final List<QuestionModel>? questions;

  // User-specific data
  final QuizAttemptModel? userAttempt;
  final bool hasAttempted;

  const QuizModel({
    required this.id,
    required this.title,
    this.description,
    required this.subject,
    required this.createdBy,
    this.schoolId,
    this.gradeLevel,
    this.durationMinutes = 30,
    this.totalQuestions = 0,
    this.totalPoints = 0,
    this.isPublished = false,
    this.isCompetition = false,
    this.startTime,
    this.endTime,
    required this.createdAt,
    this.updatedAt,
    this.creatorName,
    this.questions,
    this.userAttempt,
    this.hasAttempted = false,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      subject: json['subject'] as String,
      createdBy: json['created_by'] as String,
      schoolId: json['school_id'] as String?,
      gradeLevel: json['grade_level'] as int?,
      durationMinutes: json['duration_minutes'] as int? ?? 30,
      totalQuestions: json['total_questions'] as int? ?? 0,
      totalPoints: json['total_points'] as int? ?? 0,
      isPublished: json['is_published'] as bool? ?? false,
      isCompetition: json['is_competition'] as bool? ?? false,
      startTime: json['start_time'] != null
          ? DateTime.parse(json['start_time'] as String)
          : null,
      endTime: json['end_time'] != null
          ? DateTime.parse(json['end_time'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      creatorName: json['creator_name'] as String?,
      questions: json['questions'] != null
          ? (json['questions'] as List)
              .map((q) => QuestionModel.fromJson(q as Map<String, dynamic>))
              .toList()
          : null,
      hasAttempted: json['has_attempted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'created_by': createdBy,
      'school_id': schoolId,
      'grade_level': gradeLevel,
      'duration_minutes': durationMinutes,
      'total_questions': totalQuestions,
      'total_points': totalPoints,
      'is_published': isPublished,
      'is_competition': isCompetition,
      'start_time': startTime?.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'creator_name': creatorName,
      'questions': questions?.map((q) => q.toJson()).toList(),
      'has_attempted': hasAttempted,
    };
  }

  QuizModel copyWith({
    String? id,
    String? title,
    String? description,
    String? subject,
    String? createdBy,
    String? schoolId,
    int? gradeLevel,
    int? durationMinutes,
    int? totalQuestions,
    int? totalPoints,
    bool? isPublished,
    bool? isCompetition,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? creatorName,
    List<QuestionModel>? questions,
    QuizAttemptModel? userAttempt,
    bool? hasAttempted,
  }) {
    return QuizModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      createdBy: createdBy ?? this.createdBy,
      schoolId: schoolId ?? this.schoolId,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      totalPoints: totalPoints ?? this.totalPoints,
      isPublished: isPublished ?? this.isPublished,
      isCompetition: isCompetition ?? this.isCompetition,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      creatorName: creatorName ?? this.creatorName,
      questions: questions ?? this.questions,
      userAttempt: userAttempt ?? this.userAttempt,
      hasAttempted: hasAttempted ?? this.hasAttempted,
    );
  }

  /// Check if quiz is currently active
  bool get isActive {
    final now = DateTime.now();
    if (startTime != null && now.isBefore(startTime!)) return false;
    if (endTime != null && now.isAfter(endTime!)) return false;
    return isPublished;
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        subject,
        createdBy,
        schoolId,
        gradeLevel,
        durationMinutes,
        totalQuestions,
        totalPoints,
        isPublished,
        isCompetition,
        startTime,
        endTime,
        createdAt,
        updatedAt,
        creatorName,
        questions,
        userAttempt,
        hasAttempted,
      ];
}

/// Question model
class QuestionModel extends Equatable {
  final String id;
  final String quizId;
  final String questionText;
  final String questionType; // 'multiple_choice', 'true_false', 'short_answer'
  final List<String> options;
  final String correctAnswer;
  final int points;
  final int orderIndex;
  final String? explanation;
  final String? imageUrl;

  const QuestionModel({
    required this.id,
    required this.quizId,
    required this.questionText,
    this.questionType = 'multiple_choice',
    required this.options,
    required this.correctAnswer,
    this.points = 1,
    this.orderIndex = 0,
    this.explanation,
    this.imageUrl,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      quizId: json['quiz_id'] as String,
      questionText: json['question_text'] as String,
      questionType: json['question_type'] as String? ?? 'multiple_choice',
      options: (json['options'] as List<dynamic>).cast<String>(),
      correctAnswer: json['correct_answer'] as String,
      points: json['points'] as int? ?? 1,
      orderIndex: json['order_index'] as int? ?? 0,
      explanation: json['explanation'] as String?,
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quiz_id': quizId,
      'question_text': questionText,
      'question_type': questionType,
      'options': options,
      'correct_answer': correctAnswer,
      'points': points,
      'order_index': orderIndex,
      'explanation': explanation,
      'image_url': imageUrl,
    };
  }

  @override
  List<Object?> get props => [
        id,
        quizId,
        questionText,
        questionType,
        options,
        correctAnswer,
        points,
        orderIndex,
        explanation,
        imageUrl,
      ];
}

/// Quiz attempt model
class QuizAttemptModel extends Equatable {
  final String id;
  final String quizId;
  final String userId;
  final String? userName; // For leaderboard display
  final DateTime startedAt;
  final DateTime? completedAt;
  final int score;
  final int totalPoints;
  final double percentage;
  final Map<String, String> answers; // questionId -> answer
  final bool isCompleted;

  const QuizAttemptModel({
    required this.id,
    required this.quizId,
    required this.userId,
    this.userName,
    required this.startedAt,
    this.completedAt,
    this.score = 0,
    this.totalPoints = 0,
    this.percentage = 0,
    this.answers = const {},
    this.isCompleted = false,
  });

  factory QuizAttemptModel.fromJson(Map<String, dynamic> json) {
    // Handle nested user data if present
    final user = json['user'] as Map<String, dynamic>?;

    return QuizAttemptModel(
      id: json['id'] as String,
      quizId: json['quiz_id'] as String,
      userId: json['user_id'] as String,
      userName: user?['full_name'] as String? ?? json['user_name'] as String?,
      startedAt: DateTime.parse(json['started_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      score: json['score'] as int? ?? 0,
      totalPoints: json['total_points'] as int? ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
      answers:
          (json['answers'] as Map<String, dynamic>?)?.cast<String, String>() ??
              {},
      isCompleted: json['is_completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quiz_id': quizId,
      'user_id': userId,
      'user_name': userName,
      'started_at': startedAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'score': score,
      'total_points': totalPoints,
      'percentage': percentage,
      'answers': answers,
      'is_completed': isCompleted,
    };
  }

  QuizAttemptModel copyWith({
    String? id,
    String? quizId,
    String? userId,
    String? userName,
    DateTime? startedAt,
    DateTime? completedAt,
    int? score,
    int? totalPoints,
    double? percentage,
    Map<String, String>? answers,
    bool? isCompleted,
  }) {
    return QuizAttemptModel(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      score: score ?? this.score,
      totalPoints: totalPoints ?? this.totalPoints,
      percentage: percentage ?? this.percentage,
      answers: answers ?? this.answers,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        quizId,
        userId,
        userName,
        startedAt,
        completedAt,
        score,
        totalPoints,
        percentage,
        answers,
        isCompleted,
      ];
}

/// Leaderboard entry for quiz competitions
class LeaderboardEntry extends Equatable {
  final int rank;
  final String userId;
  final String userName;
  final String? schoolName;
  final int score;
  final int totalPoints;
  final double percentage;
  final Duration? completionTime;
  final DateTime? completedAt;

  const LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.userName,
    this.schoolName,
    required this.score,
    this.totalPoints = 0,
    required this.percentage,
    this.completionTime,
    this.completedAt,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: json['rank'] as int,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      schoolName: json['school_name'] as String?,
      score: json['score'] as int,
      totalPoints: json['total_points'] as int? ?? 0,
      percentage: (json['percentage'] as num).toDouble(),
      completionTime: json['completion_time_seconds'] != null
          ? Duration(seconds: json['completion_time_seconds'] as int)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rank': rank,
      'user_id': userId,
      'user_name': userName,
      'school_name': schoolName,
      'score': score,
      'total_points': totalPoints,
      'percentage': percentage,
      'completion_time_seconds': completionTime?.inSeconds,
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        rank,
        userId,
        userName,
        schoolName,
        score,
        totalPoints,
        percentage,
        completionTime,
        completedAt,
      ];
}
