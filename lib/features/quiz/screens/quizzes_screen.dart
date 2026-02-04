import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/modern_theme.dart';
import '../../../data/models/quiz_model.dart';
import '../bloc/quiz_bloc.dart';
import '../bloc/quiz_event.dart';
import '../bloc/quiz_state.dart';
import 'quiz_taking_screen.dart';

/// Quizzes List Screen
class QuizzesScreen extends StatefulWidget {
  const QuizzesScreen({super.key});

  @override
  State<QuizzesScreen> createState() => _QuizzesScreenState();
}

class _QuizzesScreenState extends State<QuizzesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedSubject = 'All';

  final List<String> _subjects = [
    'All',
    'Mathematics',
    'Science',
    'English',
    'Social Studies',
    'ICT'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadQuizzes();
  }

  void _loadQuizzes() {
    context.read<QuizBloc>().add(const LoadQuizzes());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quizzes'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: ModernTheme.primaryBlue,
          unselectedLabelColor: Colors.grey.shade600,
          indicatorColor: ModernTheme.primaryBlue,
          tabs: const [
            Tab(text: 'Available'),
            Tab(text: 'Completed'),
            Tab(text: 'Competitions'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Subject Filter
          _buildSubjectFilter(),

          // Quiz Lists
          Expanded(
            child: BlocBuilder<QuizBloc, QuizState>(
              builder: (context, state) {
                if (state is QuizLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is QuizError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(state.message),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadQuizzes,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is QuizzesLoaded) {
                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildQuizList(state.filteredQuizzes),
                      _buildQuizList(state.completedAttempts
                          .map((a) => state.quizzes.firstWhere(
                              (q) => q.id == a.quizId,
                              orElse: () => state.quizzes.first))
                          .toList()),
                      _buildQuizList(state.competitions),
                    ],
                  );
                }

                return _buildEmptyState();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectFilter() {
    return Container(
      height: 50,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _subjects.length,
        itemBuilder: (context, index) {
          final subject = _subjects[index];
          final isSelected = _selectedSubject == subject;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(subject),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedSubject = subject);
              },
              selectedColor: ModernTheme.primaryBlue.withAlpha(51),
              labelStyle: TextStyle(
                color: isSelected
                    ? ModernTheme.primaryBlue
                    : context.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuizList(List<QuizModel> quizzes) {
    final filteredQuizzes = _selectedSubject == 'All'
        ? quizzes
        : quizzes.where((q) => q.subject == _selectedSubject).toList();

    if (filteredQuizzes.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredQuizzes.length,
      itemBuilder: (context, index) {
        return _buildQuizCard(filteredQuizzes[index]);
      },
    );
  }

  Widget _buildQuizCard(QuizModel quiz) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: InkWell(
        onTap: () => _showQuizDetails(quiz),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with subject color
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getSubjectColor(quiz.subject).withAlpha(26),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getSubjectColor(quiz.subject),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getSubjectIcon(quiz.subject),
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quiz.subject,
                          style: TextStyle(
                            color: _getSubjectColor(quiz.subject),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          quiz.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (quiz.isCompetition)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: ModernTheme.warning,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.emoji_events,
                              color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Competition',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (quiz.description != null) ...[
                    Text(
                      quiz.description!,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Stats Row
                  Row(
                    children: [
                      _buildQuizStat(
                        Icons.help_outline,
                        '${quiz.totalQuestions} Questions',
                      ),
                      const SizedBox(width: 16),
                      _buildQuizStat(
                        Icons.timer_outlined,
                        '${quiz.durationMinutes} min',
                      ),
                      const SizedBox(width: 16),
                      _buildQuizStat(
                        Icons.star_outline,
                        '${quiz.totalPoints} pts',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Action Button or Score
                  if (quiz.hasAttempted && quiz.userAttempt != null)
                    _buildScoreRow(quiz)
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _startQuiz(quiz),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _getSubjectColor(quiz.subject),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Start Quiz',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade500),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildScoreRow(QuizModel quiz) {
    final attempt = quiz.userAttempt!;
    final percentage =
        (attempt.score / quiz.totalPoints * 100).toStringAsFixed(0);
    final isPassed = int.parse(percentage) >= 50;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            (isPassed ? ModernTheme.success : ModernTheme.error).withAlpha(26),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isPassed ? Icons.check_circle : Icons.cancel,
            color: isPassed ? ModernTheme.success : ModernTheme.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Score: ${attempt.score}/${quiz.totalPoints}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '$percentage% - ${isPassed ? 'Passed' : 'Failed'}',
                  style: TextStyle(
                    color: isPassed ? ModernTheme.success : ModernTheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _startQuiz(quiz),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: ModernTheme.primaryBlue.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.quiz_outlined,
              size: 64,
              color: ModernTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Quizzes Found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for new quizzes',
            style: TextStyle(
              color: context.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showQuizDetails(QuizModel quiz) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _QuizDetailsSheet(
        quiz: quiz,
        onStart: () => _startQuiz(quiz),
      ),
    );
  }

  void _startQuiz(QuizModel quiz) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QuizTakingScreen(quiz: quiz),
      ),
    );
  }

  Color _getSubjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return ModernTheme.primaryBlue;
      case 'science':
        return ModernTheme.success;
      case 'english':
        return ModernTheme.error;
      case 'social studies':
        return ModernTheme.warning;
      case 'ict':
        return ModernTheme.accentTeal;
      default:
        return ModernTheme.primaryPurple;
    }
  }

  IconData _getSubjectIcon(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return Icons.calculate;
      case 'science':
        return Icons.science;
      case 'english':
        return Icons.menu_book;
      case 'social studies':
        return Icons.public;
      case 'ict':
        return Icons.computer;
      default:
        return Icons.school;
    }
  }
}

/// Quiz Details Bottom Sheet
class _QuizDetailsSheet extends StatelessWidget {
  final QuizModel quiz;
  final VoidCallback onStart;

  const _QuizDetailsSheet({
    required this.quiz,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              quiz.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getSubjectColor(quiz.subject).withAlpha(26),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                quiz.subject,
                style: TextStyle(
                  color: _getSubjectColor(quiz.subject),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Description
            if (quiz.description != null) ...[
              Text(
                quiz.description!,
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Stats Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    Icons.help_outline,
                    '${quiz.totalQuestions}',
                    'Questions',
                    ModernTheme.primaryBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    Icons.timer_outlined,
                    '${quiz.durationMinutes}',
                    'Minutes',
                    ModernTheme.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    Icons.star_outline,
                    '${quiz.totalPoints}',
                    'Points',
                    ModernTheme.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Instructions
            const Text(
              'Instructions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInstruction(
                context, 'Answer all questions within the time limit'),
            _buildInstruction(
                context, 'You cannot go back to previous questions'),
            _buildInstruction(
                context, 'Make sure you have stable internet connection'),
            _buildInstruction(context, '50% or above to pass'),
            const SizedBox(height: 32),

            // Start Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onStart();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ModernTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Start Quiz',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
      IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstruction(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline,
              size: 20, color: ModernTheme.success),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: context.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Color _getSubjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return ModernTheme.primaryBlue;
      case 'science':
        return ModernTheme.success;
      case 'english':
        return ModernTheme.error;
      case 'social studies':
        return ModernTheme.warning;
      case 'ict':
        return ModernTheme.accentTeal;
      default:
        return ModernTheme.primaryPurple;
    }
  }
}
