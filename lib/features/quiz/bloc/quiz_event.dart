import 'package:equatable/equatable.dart';
import '../../../data/models/quiz_model.dart';

/// Events for QuizBloc
abstract class QuizEvent extends Equatable {
  const QuizEvent();

  @override
  List<Object?> get props => [];
}

/// Load published quizzes
class LoadQuizzes extends QuizEvent {
  final int? gradeLevel;
  final bool forceRefresh;

  const LoadQuizzes({this.gradeLevel, this.forceRefresh = false});

  @override
  List<Object?> get props => [gradeLevel, forceRefresh];
}

/// Load quizzes by subject
class LoadQuizzesBySubject extends QuizEvent {
  final String subject;

  const LoadQuizzesBySubject(this.subject);

  @override
  List<Object?> get props => [subject];
}

/// Load competitions
class LoadCompetitions extends QuizEvent {
  const LoadCompetitions();
}

/// Load teacher's quizzes
class LoadTeacherQuizzes extends QuizEvent {
  final String teacherId;

  const LoadTeacherQuizzes(this.teacherId);

  @override
  List<Object?> get props => [teacherId];
}

/// Load a specific quiz with questions
class LoadQuiz extends QuizEvent {
  final String quizId;

  const LoadQuiz(this.quizId);

  @override
  List<Object?> get props => [quizId];
}

/// Start taking a quiz
class StartQuiz extends QuizEvent {
  final String quizId;
  final String userId;

  const StartQuiz({required this.quizId, required this.userId});

  @override
  List<Object?> get props => [quizId, userId];
}

/// Answer a question
class AnswerQuestion extends QuizEvent {
  final String questionId;
  final dynamic answer;

  const AnswerQuestion({required this.questionId, required this.answer});

  @override
  List<Object?> get props => [questionId, answer];
}

/// Go to next question
class NextQuestion extends QuizEvent {
  const NextQuestion();
}

/// Go to previous question
class PreviousQuestion extends QuizEvent {
  const PreviousQuestion();
}

/// Jump to a specific question
class JumpToQuestion extends QuizEvent {
  final int index;

  const JumpToQuestion(this.index);

  @override
  List<Object?> get props => [index];
}

/// Submit quiz
class SubmitQuiz extends QuizEvent {
  const SubmitQuiz();
}

/// Load user's quiz attempts
class LoadUserAttempts extends QuizEvent {
  final String userId;

  const LoadUserAttempts(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Load leaderboard
class LoadLeaderboard extends QuizEvent {
  final String quizId;

  const LoadLeaderboard(this.quizId);

  @override
  List<Object?> get props => [quizId];
}

/// Create a new quiz (teacher only)
class CreateQuiz extends QuizEvent {
  final QuizModel quiz;

  const CreateQuiz(this.quiz);

  @override
  List<Object?> get props => [quiz];
}

/// Update quiz (teacher only)
class UpdateQuiz extends QuizEvent {
  final QuizModel quiz;

  const UpdateQuiz(this.quiz);

  @override
  List<Object?> get props => [quiz];
}

/// Delete quiz (teacher only)
class DeleteQuiz extends QuizEvent {
  final String quizId;

  const DeleteQuiz(this.quizId);

  @override
  List<Object?> get props => [quizId];
}

/// Add question to quiz (teacher only)
class AddQuestion extends QuizEvent {
  final QuestionModel question;

  const AddQuestion(this.question);

  @override
  List<Object?> get props => [question];
}

/// Update question (teacher only)
class UpdateQuestion extends QuizEvent {
  final QuestionModel question;

  const UpdateQuestion(this.question);

  @override
  List<Object?> get props => [question];
}

/// Delete question (teacher only)
class DeleteQuestion extends QuizEvent {
  final String questionId;

  const DeleteQuestion(this.questionId);

  @override
  List<Object?> get props => [questionId];
}

/// Sync quizzes
class SyncQuizzes extends QuizEvent {
  const SyncQuizzes();
}

/// Filter quizzes
class FilterQuizzes extends QuizEvent {
  final String? subject;
  final int? gradeLevel;
  final bool? competitionsOnly;

  const FilterQuizzes({this.subject, this.gradeLevel, this.competitionsOnly});

  @override
  List<Object?> get props => [subject, gradeLevel, competitionsOnly];
}
