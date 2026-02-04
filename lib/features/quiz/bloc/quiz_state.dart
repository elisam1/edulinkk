import 'package:equatable/equatable.dart';
import '../../../data/models/quiz_model.dart';

/// States for QuizBloc
abstract class QuizState extends Equatable {
  const QuizState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class QuizInitial extends QuizState {
  const QuizInitial();
}

/// Loading state
class QuizLoading extends QuizState {
  const QuizLoading();
}

/// Quizzes loaded (list view)
class QuizzesLoaded extends QuizState {
  final List<QuizModel> quizzes;
  final List<QuizModel> filteredQuizzes;
  final List<QuizModel> competitions;
  final List<QuizAttemptModel> userAttempts;
  final List<String> subjects;
  final String? selectedSubject;
  final int? selectedGradeLevel;
  final bool showCompetitionsOnly;
  final bool isOffline;

  const QuizzesLoaded({
    required this.quizzes,
    required this.filteredQuizzes,
    this.competitions = const [],
    this.userAttempts = const [],
    this.subjects = const [],
    this.selectedSubject,
    this.selectedGradeLevel,
    this.showCompetitionsOnly = false,
    this.isOffline = false,
  });

  /// Get completed quizzes
  List<QuizAttemptModel> get completedAttempts =>
      userAttempts.where((a) => a.isCompleted).toList();

  /// Get in-progress attempts
  List<QuizAttemptModel> get inProgressAttempts =>
      userAttempts.where((a) => !a.isCompleted).toList();

  /// Check if user has attempted a quiz
  bool hasAttempted(String quizId) =>
      userAttempts.any((a) => a.quizId == quizId);

  /// Get attempt for a quiz
  QuizAttemptModel? getAttempt(String quizId) {
    try {
      return userAttempts.firstWhere((a) => a.quizId == quizId);
    } catch (e) {
      return null;
    }
  }

  QuizzesLoaded copyWith({
    List<QuizModel>? quizzes,
    List<QuizModel>? filteredQuizzes,
    List<QuizModel>? competitions,
    List<QuizAttemptModel>? userAttempts,
    List<String>? subjects,
    String? selectedSubject,
    int? selectedGradeLevel,
    bool? showCompetitionsOnly,
    bool? isOffline,
    bool clearSelectedSubject = false,
    bool clearSelectedGradeLevel = false,
  }) {
    return QuizzesLoaded(
      quizzes: quizzes ?? this.quizzes,
      filteredQuizzes: filteredQuizzes ?? this.filteredQuizzes,
      competitions: competitions ?? this.competitions,
      userAttempts: userAttempts ?? this.userAttempts,
      subjects: subjects ?? this.subjects,
      selectedSubject: clearSelectedSubject
          ? null
          : (selectedSubject ?? this.selectedSubject),
      selectedGradeLevel: clearSelectedGradeLevel
          ? null
          : (selectedGradeLevel ?? this.selectedGradeLevel),
      showCompetitionsOnly: showCompetitionsOnly ?? this.showCompetitionsOnly,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [
        quizzes,
        filteredQuizzes,
        competitions,
        userAttempts,
        subjects,
        selectedSubject,
        selectedGradeLevel,
        showCompetitionsOnly,
        isOffline,
      ];
}

/// Taking a quiz state
class QuizTaking extends QuizState {
  final QuizModel quiz;
  final QuizAttemptModel attempt;
  final int currentQuestionIndex;
  final DateTime startTime;
  final Duration? remainingTime;
  final bool isPaused;
  final bool isSubmitting;

  const QuizTaking({
    required this.quiz,
    required this.attempt,
    this.currentQuestionIndex = 0,
    required this.startTime,
    this.remainingTime,
    this.isPaused = false,
    this.isSubmitting = false,
  });

  /// Get current question
  QuestionModel get currentQuestion =>
      (quiz.questions ?? [])[currentQuestionIndex];

  /// Get answer for current question
  dynamic get currentAnswer => attempt.answers[currentQuestion.id];

  /// Is on last question
  bool get isLastQuestion =>
      currentQuestionIndex == (quiz.questions?.length ?? 0) - 1;

  /// Is on first question
  bool get isFirstQuestion => currentQuestionIndex == 0;

  /// Get answered questions count
  int get answeredCount => attempt.answers.length;

  /// Get progress percentage
  double get progressPercentage => (quiz.questions?.isEmpty ?? true)
      ? 0
      : (answeredCount / quiz.questions!.length) * 100;

  /// Check if question is answered
  bool isQuestionAnswered(int index) =>
      attempt.answers.containsKey((quiz.questions ?? [])[index].id);

  QuizTaking copyWith({
    QuizModel? quiz,
    QuizAttemptModel? attempt,
    int? currentQuestionIndex,
    DateTime? startTime,
    Duration? remainingTime,
    bool? isPaused,
    bool? isSubmitting,
  }) {
    return QuizTaking(
      quiz: quiz ?? this.quiz,
      attempt: attempt ?? this.attempt,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      startTime: startTime ?? this.startTime,
      remainingTime: remainingTime ?? this.remainingTime,
      isPaused: isPaused ?? this.isPaused,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
        quiz,
        attempt,
        currentQuestionIndex,
        startTime,
        remainingTime,
        isPaused,
        isSubmitting,
      ];
}

/// Quiz completed state
class QuizCompleted extends QuizState {
  final QuizModel quiz;
  final QuizAttemptModel attempt;
  final List<LeaderboardEntry> leaderboard;

  const QuizCompleted({
    required this.quiz,
    required this.attempt,
    this.leaderboard = const [],
  });

  /// Get score percentage
  double get scorePercentage => attempt.percentage;

  /// Did user pass (above 50%)
  bool get passed => scorePercentage >= 50;

  /// Get grade
  String get grade {
    if (scorePercentage >= 90) return 'A';
    if (scorePercentage >= 80) return 'B';
    if (scorePercentage >= 70) return 'C';
    if (scorePercentage >= 60) return 'D';
    return 'F';
  }

  /// Get user's rank on leaderboard
  int? get userRank {
    final index = leaderboard.indexWhere((e) => e.userId == attempt.userId);
    return index >= 0 ? index + 1 : null;
  }

  @override
  List<Object?> get props => [quiz, attempt, leaderboard];
}

/// Leaderboard loaded state
class LeaderboardLoaded extends QuizState {
  final String quizId;
  final String quizTitle;
  final List<LeaderboardEntry> leaderboard;

  const LeaderboardLoaded({
    required this.quizId,
    required this.quizTitle,
    required this.leaderboard,
  });

  @override
  List<Object?> get props => [quizId, quizTitle, leaderboard];
}

/// Teacher editing quiz state
class QuizEditing extends QuizState {
  final QuizModel quiz;
  final bool isNew;
  final bool isSaving;

  const QuizEditing({
    required this.quiz,
    this.isNew = true,
    this.isSaving = false,
  });

  QuizEditing copyWith({
    QuizModel? quiz,
    bool? isNew,
    bool? isSaving,
  }) {
    return QuizEditing(
      quiz: quiz ?? this.quiz,
      isNew: isNew ?? this.isNew,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [quiz, isNew, isSaving];
}

/// Error state
class QuizError extends QuizState {
  final String message;
  final QuizState? previousState;

  const QuizError(this.message, {this.previousState});

  @override
  List<Object?> get props => [message, previousState];
}
