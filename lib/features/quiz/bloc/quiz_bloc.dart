import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/quiz_repository.dart';
import '../../../data/models/quiz_model.dart';
import '../../../core/services/connectivity_service.dart';
import 'quiz_event.dart';
import 'quiz_state.dart';

/// BLoC for managing quiz state
class QuizBloc extends Bloc<QuizEvent, QuizState> {
  final QuizRepository _repository;
  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _quizTimer;

  QuizBloc({required QuizRepository repository})
      : _repository = repository,
        super(const QuizInitial()) {
    on<LoadQuizzes>(_onLoadQuizzes);
    on<LoadQuizzesBySubject>(_onLoadQuizzesBySubject);
    on<LoadCompetitions>(_onLoadCompetitions);
    on<LoadTeacherQuizzes>(_onLoadTeacherQuizzes);
    on<LoadQuiz>(_onLoadQuiz);
    on<StartQuiz>(_onStartQuiz);
    on<AnswerQuestion>(_onAnswerQuestion);
    on<NextQuestion>(_onNextQuestion);
    on<PreviousQuestion>(_onPreviousQuestion);
    on<JumpToQuestion>(_onJumpToQuestion);
    on<SubmitQuiz>(_onSubmitQuiz);
    on<LoadUserAttempts>(_onLoadUserAttempts);
    on<LoadLeaderboard>(_onLoadLeaderboard);
    on<CreateQuiz>(_onCreateQuiz);
    on<UpdateQuiz>(_onUpdateQuiz);
    on<DeleteQuiz>(_onDeleteQuiz);
    on<AddQuestion>(_onAddQuestion);
    on<UpdateQuestion>(_onUpdateQuestion);
    on<DeleteQuestion>(_onDeleteQuestion);
    on<SyncQuizzes>(_onSyncQuizzes);
    on<FilterQuizzes>(_onFilterQuizzes);

    // Listen for connectivity changes
    _connectivitySubscription =
        ConnectivityService.onlineStream.listen((isOnline) {
      if (isOnline && state is QuizzesLoaded) {
        add(const SyncQuizzes());
      }
    });
  }

  Future<void> _onLoadQuizzes(
      LoadQuizzes event, Emitter<QuizState> emit) async {
    emit(const QuizLoading());

    try {
      final quizzes =
          await _repository.getPublishedQuizzes(gradeLevel: event.gradeLevel);
      final competitions = await _repository.getCompetitions();

      // Extract unique subjects
      final subjects = quizzes.map((q) => q.subject).toSet().toList()..sort();

      emit(QuizzesLoaded(
        quizzes: quizzes,
        filteredQuizzes: quizzes,
        competitions: competitions,
        subjects: subjects,
        selectedGradeLevel: event.gradeLevel,
        isOffline: !ConnectivityService.isOnline,
      ));
    } catch (e) {
      emit(QuizError('Failed to load quizzes: $e'));
    }
  }

  Future<void> _onLoadQuizzesBySubject(
    LoadQuizzesBySubject event,
    Emitter<QuizState> emit,
  ) async {
    final currentState = state;

    try {
      final quizzes = await _repository.getQuizzesBySubject(event.subject);

      if (currentState is QuizzesLoaded) {
        emit(currentState.copyWith(
          filteredQuizzes: quizzes,
          selectedSubject: event.subject,
        ));
      } else {
        emit(QuizzesLoaded(
          quizzes: quizzes,
          filteredQuizzes: quizzes,
          selectedSubject: event.subject,
        ));
      }
    } catch (e) {
      emit(QuizError('Failed to load quizzes: $e'));
    }
  }

  Future<void> _onLoadCompetitions(
    LoadCompetitions event,
    Emitter<QuizState> emit,
  ) async {
    final currentState = state;

    try {
      final competitions = await _repository.getCompetitions();

      if (currentState is QuizzesLoaded) {
        emit(currentState.copyWith(
          competitions: competitions,
          filteredQuizzes: competitions,
          showCompetitionsOnly: true,
        ));
      } else {
        emit(QuizzesLoaded(
          quizzes: competitions,
          filteredQuizzes: competitions,
          competitions: competitions,
          showCompetitionsOnly: true,
        ));
      }
    } catch (e) {
      emit(QuizError('Failed to load competitions: $e'));
    }
  }

  Future<void> _onLoadTeacherQuizzes(
    LoadTeacherQuizzes event,
    Emitter<QuizState> emit,
  ) async {
    emit(const QuizLoading());

    try {
      final quizzes = await _repository.getTeacherQuizzes(event.teacherId);

      emit(QuizzesLoaded(
        quizzes: quizzes,
        filteredQuizzes: quizzes,
      ));
    } catch (e) {
      emit(QuizError('Failed to load your quizzes: $e'));
    }
  }

  Future<void> _onLoadQuiz(LoadQuiz event, Emitter<QuizState> emit) async {
    emit(const QuizLoading());

    try {
      final quiz = await _repository.getQuizWithQuestions(event.quizId);
      if (quiz == null) {
        emit(const QuizError('Quiz not found'));
        return;
      }

      // Check if we were in the middle of editing
      emit(QuizEditing(quiz: quiz, isNew: false));
    } catch (e) {
      emit(QuizError('Failed to load quiz: $e'));
    }
  }

  Future<void> _onStartQuiz(StartQuiz event, Emitter<QuizState> emit) async {
    emit(const QuizLoading());

    try {
      final quiz = await _repository.getQuizWithQuestions(event.quizId);
      if (quiz == null) {
        emit(const QuizError('Quiz not found'));
        return;
      }

      // Check if already attempted
      final existingAttempt =
          await _repository.getUserQuizAttempt(event.userId, event.quizId);
      if (existingAttempt != null && existingAttempt.isCompleted) {
        emit(QuizCompleted(quiz: quiz, attempt: existingAttempt));
        return;
      }

      // Start new attempt or continue existing
      final attempt = existingAttempt ??
          await _repository.startAttempt(event.userId, event.quizId);
      if (attempt == null) {
        emit(const QuizError('Failed to start quiz'));
        return;
      }

      final startTime = existingAttempt?.startedAt ?? DateTime.now();
      Duration? remainingTime;
      if (quiz.durationMinutes > 0) {
        final elapsed = DateTime.now().difference(startTime);
        final totalDuration = Duration(minutes: quiz.durationMinutes);
        remainingTime = totalDuration - elapsed;
        if (remainingTime.isNegative) {
          // Time's up - submit automatically
          final completedAttempt =
              await _repository.submitAttempt(attempt, quiz);
          emit(QuizCompleted(quiz: quiz, attempt: completedAttempt));
          return;
        }
      }

      emit(QuizTaking(
        quiz: quiz,
        attempt: attempt,
        startTime: startTime,
        remainingTime: remainingTime,
      ));

      // Start timer if timed quiz
      _startQuizTimer(quiz, attempt);
    } catch (e) {
      emit(QuizError('Failed to start quiz: $e'));
    }
  }

  void _startQuizTimer(QuizModel quiz, QuizAttemptModel attempt) {
    if (quiz.durationMinutes <= 0) return;

    _quizTimer?.cancel();
    _quizTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentState = state;
      if (currentState is QuizTaking && !currentState.isPaused) {
        if (currentState.remainingTime != null) {
          final newRemaining =
              currentState.remainingTime! - const Duration(seconds: 1);
          if (newRemaining.isNegative || newRemaining == Duration.zero) {
            // Time's up - auto submit
            timer.cancel();
            add(const SubmitQuiz());
          }
        }
      }
    });
  }

  void _onAnswerQuestion(AnswerQuestion event, Emitter<QuizState> emit) {
    final currentState = state;
    if (currentState is! QuizTaking) return;

    final updatedAnswers =
        Map<String, String>.from(currentState.attempt.answers);
    updatedAnswers[event.questionId] = event.answer.toString();

    final updatedAttempt =
        currentState.attempt.copyWith(answers: updatedAnswers);
    emit(currentState.copyWith(attempt: updatedAttempt));

    // Save progress
    _repository.saveProgress(updatedAttempt);
  }

  void _onNextQuestion(NextQuestion event, Emitter<QuizState> emit) {
    final currentState = state;
    if (currentState is! QuizTaking) return;
    if (currentState.isLastQuestion) return;

    emit(currentState.copyWith(
      currentQuestionIndex: currentState.currentQuestionIndex + 1,
    ));
  }

  void _onPreviousQuestion(PreviousQuestion event, Emitter<QuizState> emit) {
    final currentState = state;
    if (currentState is! QuizTaking) return;
    if (currentState.isFirstQuestion) return;

    emit(currentState.copyWith(
      currentQuestionIndex: currentState.currentQuestionIndex - 1,
    ));
  }

  void _onJumpToQuestion(JumpToQuestion event, Emitter<QuizState> emit) {
    final currentState = state;
    if (currentState is! QuizTaking) return;
    final questionsLength = currentState.quiz.questions?.length ?? 0;
    if (event.index < 0 || event.index >= questionsLength) return;

    emit(currentState.copyWith(currentQuestionIndex: event.index));
  }

  Future<void> _onSubmitQuiz(SubmitQuiz event, Emitter<QuizState> emit) async {
    final currentState = state;
    if (currentState is! QuizTaking) return;

    _quizTimer?.cancel();
    emit(currentState.copyWith(isSubmitting: true));

    try {
      final completedAttempt = await _repository.submitAttempt(
        currentState.attempt,
        currentState.quiz,
      );

      // Load leaderboard if it's a competition
      List<LeaderboardEntry> leaderboard = [];
      if (currentState.quiz.isCompetition) {
        leaderboard = await _repository.getLeaderboard(currentState.quiz.id);
      }

      emit(QuizCompleted(
        quiz: currentState.quiz,
        attempt: completedAttempt,
        leaderboard: leaderboard,
      ));
    } catch (e) {
      emit(QuizError('Failed to submit quiz: $e', previousState: currentState));
    }
  }

  Future<void> _onLoadUserAttempts(
    LoadUserAttempts event,
    Emitter<QuizState> emit,
  ) async {
    final currentState = state;

    try {
      final attempts = await _repository.getUserAttempts(event.userId);

      if (currentState is QuizzesLoaded) {
        emit(currentState.copyWith(userAttempts: attempts));
      }
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> _onLoadLeaderboard(
    LoadLeaderboard event,
    Emitter<QuizState> emit,
  ) async {
    try {
      final leaderboard = await _repository.getLeaderboard(event.quizId);
      final quiz = await _repository.getQuiz(event.quizId);

      emit(LeaderboardLoaded(
        quizId: event.quizId,
        quizTitle: quiz?.title ?? 'Quiz',
        leaderboard: leaderboard,
      ));
    } catch (e) {
      emit(QuizError('Failed to load leaderboard: $e'));
    }
  }

  Future<void> _onCreateQuiz(CreateQuiz event, Emitter<QuizState> emit) async {
    final currentState = state;
    if (currentState is QuizEditing) {
      emit(currentState.copyWith(isSaving: true));
    }

    try {
      final created = await _repository.createQuiz(event.quiz);
      if (created == null) {
        emit(const QuizError('Failed to create quiz'));
        return;
      }

      emit(QuizEditing(quiz: created, isNew: false));
    } catch (e) {
      emit(QuizError('Failed to create quiz: $e'));
    }
  }

  Future<void> _onUpdateQuiz(UpdateQuiz event, Emitter<QuizState> emit) async {
    final currentState = state;
    if (currentState is QuizEditing) {
      emit(currentState.copyWith(isSaving: true));
    }

    try {
      final updated = await _repository.updateQuiz(event.quiz);
      if (updated == null) {
        emit(const QuizError('Failed to update quiz'));
        return;
      }

      emit(QuizEditing(quiz: updated, isNew: false, isSaving: false));
    } catch (e) {
      emit(QuizError('Failed to update quiz: $e'));
    }
  }

  Future<void> _onDeleteQuiz(DeleteQuiz event, Emitter<QuizState> emit) async {
    try {
      final success = await _repository.deleteQuiz(event.quizId);
      if (!success) {
        emit(const QuizError('Failed to delete quiz'));
        return;
      }

      // Reload quizzes
      add(const LoadQuizzes());
    } catch (e) {
      emit(QuizError('Failed to delete quiz: $e'));
    }
  }

  Future<void> _onAddQuestion(
      AddQuestion event, Emitter<QuizState> emit) async {
    try {
      final added = await _repository.addQuestion(event.question);
      if (added == null) {
        emit(const QuizError('Failed to add question'));
        return;
      }

      // Reload quiz
      add(LoadQuiz(event.question.quizId));
    } catch (e) {
      emit(QuizError('Failed to add question: $e'));
    }
  }

  Future<void> _onUpdateQuestion(
    UpdateQuestion event,
    Emitter<QuizState> emit,
  ) async {
    try {
      final updated = await _repository.updateQuestion(event.question);
      if (updated == null) {
        emit(const QuizError('Failed to update question'));
        return;
      }

      // Reload quiz
      add(LoadQuiz(event.question.quizId));
    } catch (e) {
      emit(QuizError('Failed to update question: $e'));
    }
  }

  Future<void> _onDeleteQuestion(
    DeleteQuestion event,
    Emitter<QuizState> emit,
  ) async {
    try {
      final success = await _repository.deleteQuestion(event.questionId);
      if (!success) {
        emit(const QuizError('Failed to delete question'));
      }
    } catch (e) {
      emit(QuizError('Failed to delete question: $e'));
    }
  }

  Future<void> _onSyncQuizzes(
      SyncQuizzes event, Emitter<QuizState> emit) async {
    final currentState = state;

    try {
      await _repository.syncPendingAttempts();
      await _repository.syncFromServer();

      if (currentState is QuizzesLoaded) {
        // Reload
        add(LoadQuizzes(gradeLevel: currentState.selectedGradeLevel));
      }
    } catch (e) {
      // Silently fail sync
    }
  }

  void _onFilterQuizzes(FilterQuizzes event, Emitter<QuizState> emit) {
    final currentState = state;
    if (currentState is! QuizzesLoaded) return;

    var filtered = currentState.quizzes;

    if (event.subject != null) {
      filtered = filtered.where((q) => q.subject == event.subject).toList();
    }

    if (event.gradeLevel != null) {
      filtered = filtered
          .where(
              (q) => q.gradeLevel == null || q.gradeLevel == event.gradeLevel)
          .toList();
    }

    if (event.competitionsOnly == true) {
      filtered = filtered.where((q) => q.isCompetition).toList();
    }

    emit(currentState.copyWith(
      filteredQuizzes: filtered,
      selectedSubject: event.subject,
      selectedGradeLevel: event.gradeLevel,
      showCompetitionsOnly: event.competitionsOnly ?? false,
      clearSelectedSubject: event.subject == null,
      clearSelectedGradeLevel: event.gradeLevel == null,
    ));
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    _quizTimer?.cancel();
    return super.close();
  }
}
