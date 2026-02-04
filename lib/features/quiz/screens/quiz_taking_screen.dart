import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/modern_theme.dart';
import '../../../data/models/quiz_model.dart';
import '../bloc/quiz_bloc.dart';
import '../bloc/quiz_event.dart';

/// Quiz Taking Screen - For answering quiz questions
class QuizTakingScreen extends StatefulWidget {
  final QuizModel quiz;

  const QuizTakingScreen({super.key, required this.quiz});

  @override
  State<QuizTakingScreen> createState() => _QuizTakingScreenState();
}

class _QuizTakingScreenState extends State<QuizTakingScreen> {
  int _currentQuestionIndex = 0;
  final Map<int, String> _answers = {};
  late Timer _timer;
  int _remainingSeconds = 0;
  bool _quizCompleted = false;
  int _score = 0;

  // Demo questions if none loaded
  late List<QuestionModel> _questions;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.quiz.durationMinutes * 60;
    _questions = widget.quiz.questions ?? _generateDemoQuestions();
    _startTimer();
    _loadQuizQuestions();
  }

  void _loadQuizQuestions() {
    // Load the quiz with questions using the correct event
    context.read<QuizBloc>().add(LoadQuiz(widget.quiz.id));
  }

  List<QuestionModel> _generateDemoQuestions() {
    return [
      QuestionModel(
        id: '1',
        quizId: widget.quiz.id,
        questionText: 'What is the capital of Ghana?',
        options: ['Accra', 'Kumasi', 'Tamale', 'Cape Coast'],
        correctAnswer: 'Accra',
        points: 10,
        orderIndex: 0,
      ),
      QuestionModel(
        id: '2',
        quizId: widget.quiz.id,
        questionText: 'Which is the largest lake in Africa?',
        options: [
          'Lake Chad',
          'Lake Victoria',
          'Lake Tanganyika',
          'Lake Malawi'
        ],
        correctAnswer: 'Lake Victoria',
        points: 10,
        orderIndex: 1,
      ),
      QuestionModel(
        id: '3',
        quizId: widget.quiz.id,
        questionText: 'What is 15 × 12?',
        options: ['160', '170', '180', '190'],
        correctAnswer: '180',
        points: 10,
        orderIndex: 2,
      ),
      QuestionModel(
        id: '4',
        quizId: widget.quiz.id,
        questionText: 'Which element has the symbol "Au"?',
        options: ['Silver', 'Gold', 'Copper', 'Aluminum'],
        correctAnswer: 'Gold',
        points: 10,
        orderIndex: 3,
      ),
      QuestionModel(
        id: '5',
        quizId: widget.quiz.id,
        questionText: 'Who wrote "Things Fall Apart"?',
        options: [
          'Wole Soyinka',
          'Chinua Achebe',
          'Ngugi wa Thiong\'o',
          'Ama Ata Aidoo'
        ],
        correctAnswer: 'Chinua Achebe',
        points: 10,
        orderIndex: 4,
      ),
    ];
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _submitQuiz();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_quizCompleted) {
      return _buildResultsScreen();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _showExitConfirmation();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.quiz.title),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              if (await _showExitConfirmation() && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            _buildTimerBadge(),
            const SizedBox(width: 16),
          ],
        ),
        body: Column(
          children: [
            // Progress Bar
            _buildProgressBar(),

            // Question Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _buildQuestionCard(),
              ),
            ),

            // Navigation Buttons
            _buildNavigationBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerBadge() {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final isLowTime = _remainingSeconds < 60;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isLowTime
            ? ModernTheme.error.withAlpha(26)
            : ModernTheme.primaryBlue.withAlpha(26),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer,
            size: 18,
            color: isLowTime ? ModernTheme.error : ModernTheme.primaryBlue,
          ),
          const SizedBox(width: 4),
          Text(
            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isLowTime ? ModernTheme.error : ModernTheme.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (_currentQuestionIndex + 1) / _questions.length;
    final answeredCount = _answers.length;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '$answeredCount answered',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor:
                  AlwaysStoppedAnimation<Color>(ModernTheme.primaryBlue),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    final question = _questions[_currentQuestionIndex];
    final selectedAnswer = _answers[_currentQuestionIndex];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question Number Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: ModernTheme.primaryBlue.withAlpha(26),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Question ${_currentQuestionIndex + 1}',
              style: TextStyle(
                color: ModernTheme.primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Question Text
          Text(
            question.questionText,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: context.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),

          // Points
          Text(
            '${question.points} points',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),

          // Options
          ...question.options.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            final isSelected = selectedAnswer == option;
            final optionLetter = String.fromCharCode(65 + index); // A, B, C, D

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _answers[_currentQuestionIndex] = option;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ModernTheme.primaryBlue.withAlpha(26)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? ModernTheme.primaryBlue
                          : Colors.grey.shade200,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? ModernTheme.primaryBlue
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            optionLetter,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          option,
                          style: TextStyle(
                            fontSize: 16,
                            color: isSelected
                                ? ModernTheme.primaryBlue
                                : context.textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          color: ModernTheme.primaryBlue,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNavigationBar() {
    final isFirstQuestion = _currentQuestionIndex == 0;
    final isLastQuestion = _currentQuestionIndex == _questions.length - 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Previous Button
            if (!isFirstQuestion)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _currentQuestionIndex--);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Previous'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              )
            else
              const Spacer(),

            const SizedBox(width: 16),

            // Next/Submit Button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: isLastQuestion
                    ? () => _confirmSubmit()
                    : () {
                        setState(() => _currentQuestionIndex++);
                      },
                icon: Icon(isLastQuestion ? Icons.check : Icons.arrow_forward),
                label: Text(isLastQuestion ? 'Submit' : 'Next'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLastQuestion
                      ? ModernTheme.success
                      : ModernTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsScreen() {
    final percentage = (_score / (_questions.length * 10) * 100).toInt();
    final isPassed = percentage >= 50;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Result Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: (isPassed ? ModernTheme.success : ModernTheme.error)
                        .withAlpha(26),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPassed
                        ? Icons.emoji_events
                        : Icons.sentiment_dissatisfied,
                    size: 60,
                    color: isPassed ? ModernTheme.success : ModernTheme.error,
                  ),
                ),
                const SizedBox(height: 32),

                // Title
                Text(
                  isPassed ? 'Congratulations!' : 'Keep Trying!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isPassed ? ModernTheme.success : ModernTheme.error,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isPassed
                      ? 'You passed the quiz!'
                      : 'You need 50% to pass. Try again!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 32),

                // Score Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(13),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$percentage%',
                        style: TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.bold,
                          color: isPassed
                              ? ModernTheme.success
                              : ModernTheme.error,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildResultStat(
                            'Score',
                            '$_score/${_questions.length * 10}',
                            ModernTheme.primaryBlue,
                          ),
                          _buildResultStat(
                            'Correct',
                            '${_answers.entries.where((e) => _questions[e.key].correctAnswer == e.value).length}/${_questions.length}',
                            ModernTheme.success,
                          ),
                          _buildResultStat(
                            'Time',
                            _formatDuration(widget.quiz.durationMinutes * 60 -
                                _remainingSeconds),
                            ModernTheme.warning,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.home),
                        label: const Text('Back to Quizzes'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _currentQuestionIndex = 0;
                            _answers.clear();
                            _remainingSeconds =
                                widget.quiz.durationMinutes * 60;
                            _quizCompleted = false;
                            _score = 0;
                          });
                          _startTimer();
                        },
                        icon: const Icon(Icons.replay),
                        label: const Text('Try Again'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ModernTheme.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Future<bool> _showExitConfirmation() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Quiz?'),
        content: const Text(
            'Your progress will be lost. Are you sure you want to exit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continue Quiz'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _confirmSubmit() {
    final unanswered = _questions.length - _answers.length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Quiz?'),
        content: Text(
          unanswered > 0
              ? 'You have $unanswered unanswered questions. Are you sure you want to submit?'
              : 'Are you sure you want to submit your answers?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Review Answers'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _submitQuiz();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.success,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _submitQuiz() {
    _timer.cancel();

    // Calculate score
    int score = 0;
    for (final entry in _answers.entries) {
      if (_questions[entry.key].correctAnswer == entry.value) {
        score += _questions[entry.key].points;
      }
    }

    setState(() {
      _score = score;
      _quizCompleted = true;
    });

    // TODO: Submit to backend when API is ready
    // For now, just show results locally
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}m ${secs}s';
  }
}
