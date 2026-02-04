import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/modern_theme.dart';
import '../../../data/models/quiz_model.dart';
import '../bloc/quiz_bloc.dart';
import '../bloc/quiz_event.dart';
import '../bloc/quiz_state.dart';
import 'quiz_taking_screen.dart';

/// Modern Quizzes Screen with Local and Public sections
/// Features:
/// - Local quizzes (school-specific)
/// - Public quizzes (inter-school competitions)
/// - Timed challenges
/// - Question bank
/// - Leaderboards and prizes
class ModernQuizzesScreen extends StatefulWidget {
  const ModernQuizzesScreen({super.key});

  @override
  State<ModernQuizzesScreen> createState() => _ModernQuizzesScreenState();
}

class _ModernQuizzesScreenState extends State<ModernQuizzesScreen>
    with TickerProviderStateMixin {
  late TabController _mainTabController;
  late TabController _localTabController;
  late TabController _publicTabController;

  String _selectedSubject = 'All';
  // ignore: unused_field - will be used for search filtering
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _subjects = [
    'All',
    'Mathematics',
    'Science',
    'English',
    'Social Studies',
    'ICT',
    'History',
    'Geography',
  ];

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: 2, vsync: this);
    _localTabController = TabController(length: 3, vsync: this);
    _publicTabController = TabController(length: 3, vsync: this);
    _loadQuizzes();
  }

  void _loadQuizzes() {
    context.read<QuizBloc>().add(const LoadQuizzes());
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _localTabController.dispose();
    _publicTabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor:
          isDark ? ModernTheme.surfaceDark : const Color(0xFFF8FAFC),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          _buildSliverAppBar(isDark),
        ],
        body: Column(
          children: [
            // Main Tabs: Local vs Public
            _buildMainTabs(isDark),

            // Content
            Expanded(
              child: TabBarView(
                controller: _mainTabController,
                children: [
                  _buildLocalSection(isDark),
                  _buildPublicSection(isDark),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showQuestionBank(context),
        backgroundColor: ModernTheme.primaryBlue,
        icon: const Icon(Icons.library_books, color: Colors.white),
        label:
            const Text('Question Bank', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 180,
      floating: false,
      pinned: true,
      backgroundColor: isDark ? ModernTheme.cardDark : Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ModernTheme.primaryBlue,
                ModernTheme.primaryPurple,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.quiz_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Quiz Arena',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Challenge yourself and compete!',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: () => _showSearchSheet(context),
        ),
        IconButton(
          icon: const Icon(Icons.leaderboard, color: Colors.white),
          onPressed: () => _showLeaderboard(context),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMainTabs(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ModernTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: TabBar(
        controller: _mainTabController,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: ModernTheme.primaryGradient,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: context.textSecondary,
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.all(4),
        indicatorSize: TabBarIndicatorSize.tab,
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.school_rounded, size: 20),
                SizedBox(width: 8),
                Text('My School'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.public_rounded, size: 20),
                SizedBox(width: 8),
                Text('Public Arena'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalSection(bool isDark) {
    return Column(
      children: [
        // Local sub-tabs
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: TabBar(
            controller: _localTabController,
            labelColor: ModernTheme.primaryBlue,
            unselectedLabelColor: context.textSecondary,
            indicatorColor: ModernTheme.primaryBlue,
            dividerColor: context.dividerColor,
            tabs: const [
              Tab(text: 'Available'),
              Tab(text: 'Completed'),
              Tab(text: 'My Quizzes'),
            ],
          ),
        ),

        // Subject filter
        _buildSubjectFilter(isDark),

        // Quiz list
        Expanded(
          child: BlocBuilder<QuizBloc, QuizState>(
            builder: (context, state) {
              if (state is QuizLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is QuizError) {
                return _buildErrorState(state.message);
              }

              if (state is QuizzesLoaded) {
                // Filter for local (school-specific) quizzes
                final localQuizzes = state.quizzes
                    .where((q) => !q.isCompetition && q.schoolId != null)
                    .toList();
                final availableQuizzes = localQuizzes
                    .where((q) => !q.hasAttempted && q.isPublished)
                    .toList();
                final completedQuizzes =
                    localQuizzes.where((q) => q.hasAttempted).toList();

                return TabBarView(
                  controller: _localTabController,
                  children: [
                    _buildQuizGrid(availableQuizzes, isDark, isLocal: true),
                    _buildQuizGrid(completedQuizzes, isDark, isLocal: true),
                    _buildMyQuizzesSection(isDark),
                  ],
                );
              }

              return _buildEmptyState(isDark, 'No quizzes available');
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPublicSection(bool isDark) {
    return Column(
      children: [
        // Public sub-tabs
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: TabBar(
            controller: _publicTabController,
            labelColor: ModernTheme.accentTeal,
            unselectedLabelColor: context.textSecondary,
            indicatorColor: ModernTheme.accentTeal,
            dividerColor: context.dividerColor,
            tabs: const [
              Tab(text: 'Competitions'),
              Tab(text: 'Challenges'),
              Tab(text: 'Rankings'),
            ],
          ),
        ),

        // Featured competition banner
        _buildFeaturedCompetition(isDark),

        // Quiz list
        Expanded(
          child: BlocBuilder<QuizBloc, QuizState>(
            builder: (context, state) {
              if (state is QuizLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is QuizError) {
                return _buildErrorState(state.message);
              }

              if (state is QuizzesLoaded) {
                // Filter for public (inter-school) quizzes
                final publicQuizzes =
                    state.quizzes.where((q) => q.isCompetition).toList();
                final activeCompetitions = publicQuizzes
                    .where((q) => _isCompetitionActive(q))
                    .toList();
                final upcomingChallenges =
                    publicQuizzes.where((q) => _isUpcoming(q)).toList();

                return TabBarView(
                  controller: _publicTabController,
                  children: [
                    _buildCompetitionList(activeCompetitions, isDark),
                    _buildChallengesList(upcomingChallenges, isDark),
                    _buildRankingsSection(isDark),
                  ],
                );
              }

              return _buildEmptyState(isDark, 'No competitions available');
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectFilter(bool isDark) {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
              selectedColor: ModernTheme.primaryBlue.withValues(alpha: 0.2),
              backgroundColor: isDark ? ModernTheme.cardDark : Colors.white,
              labelStyle: TextStyle(
                color: isSelected
                    ? ModernTheme.primaryBlue
                    : context.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? ModernTheme.primaryBlue
                      : context.dividerColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedCompetition(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ModernTheme.accentTeal,
            ModernTheme.accentCyan,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ModernTheme.accentTeal.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.emoji_events,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🔥 National STEM Challenge',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Win prizes up to GH₵ 5,000!',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildCountdownChip('2d'),
                    const SizedBox(width: 8),
                    _buildCountdownChip('14h'),
                    const SizedBox(width: 8),
                    _buildCountdownChip('32m'),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Join Now',
                        style: TextStyle(
                          color: ModernTheme.accentTeal,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownChip(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildQuizGrid(List<QuizModel> quizzes, bool isDark,
      {bool isLocal = false}) {
    final filteredQuizzes = _selectedSubject == 'All'
        ? quizzes
        : quizzes.where((q) => q.subject == _selectedSubject).toList();

    if (filteredQuizzes.isEmpty) {
      return _buildEmptyState(
        isDark,
        isLocal ? 'No school quizzes found' : 'No quizzes found',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: filteredQuizzes.length,
      itemBuilder: (context, index) {
        return _buildQuizCard(filteredQuizzes[index], isDark);
      },
    );
  }

  Widget _buildQuizCard(QuizModel quiz, bool isDark) {
    final subjectColor = _getSubjectColor(quiz.subject);

    return GestureDetector(
      onTap: () => _showQuizDetails(quiz),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? ModernTheme.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 15,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with subject color
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: subjectColor.withValues(alpha: 0.15),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getSubjectIcon(quiz.subject),
                    color: subjectColor,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      quiz.subject,
                      style: TextStyle(
                        color: subjectColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (quiz.hasAttempted)
                    Icon(
                      Icons.check_circle,
                      color: ModernTheme.success,
                      size: 18,
                    ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title,
                      style: TextStyle(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 14,
                          color: context.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${quiz.durationMinutes} min',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.help_outline,
                          size: 14,
                          color: context.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${quiz.totalQuestions} Q',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Points badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ModernTheme.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star,
                            size: 14,
                            color: ModernTheme.primaryBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${quiz.totalPoints} pts',
                            style: TextStyle(
                              fontSize: 12,
                              color: ModernTheme.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompetitionList(List<QuizModel> competitions, bool isDark) {
    if (competitions.isEmpty) {
      return _buildEmptyState(isDark, 'No active competitions');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: competitions.length,
      itemBuilder: (context, index) {
        return _buildCompetitionCard(competitions[index], isDark);
      },
    );
  }

  Widget _buildCompetitionCard(QuizModel quiz, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? ModernTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ModernTheme.accentTeal.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _showCompetitionDetails(quiz),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ModernTheme.accentTeal.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.emoji_events,
                      color: ModernTheme.accentTeal,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quiz.title,
                          style: TextStyle(
                            color: context.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          quiz.subject,
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildLiveBadge(),
                ],
              ),
              const SizedBox(height: 16),

              // Stats row
              Row(
                children: [
                  _buildStatItem(Icons.people, '2,450', 'Participants'),
                  _buildStatItem(Icons.school, '156', 'Schools'),
                  _buildStatItem(
                      Icons.star, '${quiz.totalPoints}', 'Max Points'),
                ],
              ),

              const SizedBox(height: 16),

              // Prize info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ModernTheme.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.workspace_premium,
                      color: ModernTheme.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Prize Pool: GH₵ 5,000',
                      style: TextStyle(
                        color: ModernTheme.warning,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '🥇🥈🥉 + More',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Action button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _startQuiz(quiz),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ModernTheme.accentTeal,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Enter Competition',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ModernTheme.error,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: context.textSecondary, size: 18),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: context.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengesList(List<QuizModel> challenges, bool isDark) {
    // Show upcoming timed challenges
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildDailyChallengeCard(isDark),
        const SizedBox(height: 16),
        _buildWeeklyChallengeCard(isDark),
        const SizedBox(height: 16),
        ...challenges.map((q) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildChallengeItem(q, isDark),
            )),
      ],
    );
  }

  Widget _buildDailyChallengeCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ModernTheme.primaryBlue,
            ModernTheme.primaryPurple,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.bolt, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily Challenge',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '10 questions in 5 minutes',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: ModernTheme.primaryBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Play'),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChallengeCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ModernTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ModernTheme.warning.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ModernTheme.warning.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.calendar_today,
                color: ModernTheme.warning, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly Marathon',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '50 questions across all subjects',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                '3 days',
                style: TextStyle(
                  color: ModernTheme.warning,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                'left',
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeItem(QuizModel quiz, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? ModernTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor:
              _getSubjectColor(quiz.subject).withValues(alpha: 0.15),
          child: Icon(
            _getSubjectIcon(quiz.subject),
            color: _getSubjectColor(quiz.subject),
            size: 20,
          ),
        ),
        title: Text(
          quiz.title,
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${quiz.totalQuestions} questions • ${quiz.durationMinutes} min',
          style: TextStyle(
            color: context.textSecondary,
            fontSize: 12,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: context.textSecondary,
        ),
      ),
    );
  }

  Widget _buildRankingsSection(bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Top 3 podium
        _buildPodium(isDark),
        const SizedBox(height: 24),

        // Full rankings
        Text(
          'Full Rankings',
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 12),

        ...List.generate(10, (index) => _buildRankingItem(index + 4, isDark)),
      ],
    );
  }

  Widget _buildPodium(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ModernTheme.primaryBlue.withValues(alpha: 0.1),
            ModernTheme.primaryPurple.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildPodiumPlace(2, 'Sarah A.', '9,450', '🥈', 80, isDark),
          _buildPodiumPlace(1, 'Kofi M.', '10,200', '🥇', 100, isDark),
          _buildPodiumPlace(3, 'Ama K.', '8,890', '🥉', 60, isDark),
        ],
      ),
    );
  }

  Widget _buildPodiumPlace(int place, String name, String points, String medal,
      double height, bool isDark) {
    return Column(
      children: [
        Text(medal, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 8),
        CircleAvatar(
          radius: place == 1 ? 30 : 24,
          backgroundColor: ModernTheme.primaryBlue,
          child: Text(
            name[0],
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: place == 1 ? 20 : 16,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        Text(
          points,
          style: TextStyle(
            color: ModernTheme.primaryBlue,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ModernTheme.primaryBlue,
                ModernTheme.primaryPurple,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Center(
            child: Text(
              '#$place',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRankingItem(int rank, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? ModernTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: context.dividerColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: context.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 18,
            backgroundColor: ModernTheme.primaryBlue.withValues(alpha: 0.2),
            child: Text(
              'S',
              style: TextStyle(
                color: ModernTheme.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Student $rank',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'School $rank',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${8500 - (rank * 100)} pts',
            style: TextStyle(
              color: ModernTheme.primaryBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyQuizzesSection(bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Create quiz button for teachers
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? ModernTheme.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: ModernTheme.primaryBlue.withValues(alpha: 0.3),
              width: 2,
              style: BorderStyle.solid,
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.add_circle_outline,
                size: 48,
                color: ModernTheme.primaryBlue,
              ),
              const SizedBox(height: 12),
              Text(
                'Create New Quiz',
                style: TextStyle(
                  color: context.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Design custom quizzes for your students',
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _showCreateQuizDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ModernTheme.primaryBlue,
                ),
                child: const Text(
                  'Get Started',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        Text(
          'Your Created Quizzes',
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 12),

        _buildEmptyState(isDark, 'No quizzes created yet'),
      ],
    );
  }

  Widget _buildEmptyState(bool isDark, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.quiz_outlined,
            size: 64,
            color: context.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: ModernTheme.error),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: context.textSecondary)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadQuizzes,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // Helper methods
  Color _getSubjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return ModernTheme.primaryBlue;
      case 'science':
        return ModernTheme.success;
      case 'english':
        return ModernTheme.primaryPurple;
      case 'social studies':
        return ModernTheme.warning;
      case 'ict':
        return ModernTheme.accentCyan;
      case 'history':
        return const Color(0xFF8B4513);
      case 'geography':
        return ModernTheme.accentTeal;
      default:
        return Colors.grey;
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
        return Icons.groups;
      case 'ict':
        return Icons.computer;
      case 'history':
        return Icons.history_edu;
      case 'geography':
        return Icons.public;
      default:
        return Icons.quiz;
    }
  }

  bool _isCompetitionActive(QuizModel quiz) {
    final now = DateTime.now();
    if (quiz.startTime != null && quiz.endTime != null) {
      return now.isAfter(quiz.startTime!) && now.isBefore(quiz.endTime!);
    }
    return quiz.isPublished;
  }

  bool _isUpcoming(QuizModel quiz) {
    if (quiz.startTime != null) {
      return quiz.startTime!.isAfter(DateTime.now());
    }
    return false;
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

  void _showCompetitionDetails(QuizModel quiz) {
    _showQuizDetails(quiz);
  }

  void _startQuiz(QuizModel quiz) {
    Navigator.of(context).pop(); // Close details sheet
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QuizTakingScreen(quiz: quiz),
      ),
    );
  }

  void _showSearchSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search quizzes...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value.toLowerCase());
                },
              ),
            ),
            const Expanded(
              child: Center(
                child: Text('Search results will appear here'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLeaderboard(BuildContext context) {
    _mainTabController.animateTo(1); // Switch to public tab
    _publicTabController.animateTo(2); // Switch to rankings sub-tab
  }

  void _showQuestionBank(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _QuestionBankSheet(),
    );
  }

  void _showCreateQuizDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Quiz'),
        content: const Text('Quiz creation feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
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
    final isDark = context.isDarkMode;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: isDark ? ModernTheme.cardDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  quiz.title,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  quiz.description ?? 'No description available',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),

                // Quiz stats
                Row(
                  children: [
                    _buildStatCard(
                      icon: Icons.timer,
                      value: '${quiz.durationMinutes}',
                      label: 'Minutes',
                      color: ModernTheme.primaryBlue,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      icon: Icons.help_outline,
                      value: '${quiz.totalQuestions}',
                      label: 'Questions',
                      color: ModernTheme.success,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      icon: Icons.star,
                      value: '${quiz.totalPoints}',
                      label: 'Points',
                      color: ModernTheme.warning,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Instructions
                Text(
                  'Instructions',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildInstructionItem('Read each question carefully'),
                _buildInstructionItem('Select the best answer'),
                _buildInstructionItem('You cannot go back once answered'),
                _buildInstructionItem('Timer starts when you begin'),

                const SizedBox(height: 24),
              ],
            ),
          ),

          // Start button
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onStart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ModernTheme.primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Start Quiz',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: ModernTheme.success,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: ModernTheme.textMuted,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Question Bank Bottom Sheet
class _QuestionBankSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: isDark ? ModernTheme.cardDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  Icons.library_books,
                  color: ModernTheme.primaryBlue,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Question Bank',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildSubjectCategory('Mathematics', 250, Icons.calculate,
                    ModernTheme.primaryBlue),
                _buildSubjectCategory(
                    'Science', 180, Icons.science, ModernTheme.success),
                _buildSubjectCategory(
                    'English', 200, Icons.menu_book, ModernTheme.primaryPurple),
                _buildSubjectCategory(
                    'Social Studies', 150, Icons.groups, ModernTheme.warning),
                _buildSubjectCategory(
                    'ICT', 120, Icons.computer, ModernTheme.accentCyan),
                _buildSubjectCategory(
                    'History', 100, Icons.history_edu, const Color(0xFF8B4513)),
                _buildSubjectCategory(
                    'Geography', 90, Icons.public, ModernTheme.accentTeal),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCategory(
      String subject, int count, IconData icon, Color color) {
    return Builder(
      builder: (context) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color),
            ),
            title: Text(
              subject,
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              '$count questions',
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 12,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: context.textSecondary,
            ),
            onTap: () {
              // Navigate to subject questions
            },
          ),
        );
      },
    );
  }
}
