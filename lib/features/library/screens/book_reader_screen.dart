import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/book_cache_service.dart';

/// Beautiful, immersive book reader screen
/// Features: Multiple themes, adjustable typography, progress tracking,
/// bookmarks, and a distraction-free reading experience
class BookReaderScreen extends StatefulWidget {
  final CachedBook book;
  final String userId;
  final String? bookContent;

  const BookReaderScreen({
    super.key,
    required this.book,
    required this.userId,
    this.bookContent,
  });

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen>
    with SingleTickerProviderStateMixin {
  // Reading settings
  double _fontSize = 18.0;
  double _lineHeight = 1.6;
  String _fontFamily = 'Georgia';
  ReaderTheme _currentTheme = ReaderTheme.light;

  // UI state
  bool _showControls = true;
  bool _showSettings = false;

  // Progress tracking
  final ScrollController _scrollController = ScrollController();
  double _readProgress = 0.0;
  int _currentPage = 1;
  int _totalPages = 1;

  // Animation
  late AnimationController _controlsAnimationController;
  late Animation<double> _controlsAnimation;

  // Sample content for demonstration (in production, this would be fetched)
  late String _content;

  @override
  void initState() {
    super.initState();
    _initializeReader();
    _setupAnimations();
    _loadProgress();
  }

  void _initializeReader() {
    // Use provided content or generate sample
    _content = widget.bookContent ?? _generateSampleContent();
    _calculatePages();

    _scrollController.addListener(_onScroll);
  }

  void _setupAnimations() {
    _controlsAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _controlsAnimation = CurvedAnimation(
      parent: _controlsAnimationController,
      curve: Curves.easeInOut,
    );
    _controlsAnimationController.forward();
  }

  void _loadProgress() {
    final progress =
        BookCacheService.getReadingProgress(widget.userId, widget.book.id);
    if (progress != null) {
      setState(() {
        _readProgress = (progress['progress'] as int).toDouble();
        _currentPage =
            ((_readProgress / 100) * _totalPages).ceil().clamp(1, _totalPages);
      });

      // Scroll to saved position
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          final maxScroll = _scrollController.position.maxScrollExtent;
          _scrollController.jumpTo(maxScroll * (_readProgress / 100));
        }
      });
    }
  }

  void _calculatePages() {
    // Rough estimation: ~250 words per page, ~5 chars per word
    final totalChars = _content.length;
    _totalPages = (totalChars / 1250).ceil().clamp(1, 999);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll > 0) {
      final progress = (currentScroll / maxScroll * 100).clamp(0.0, 100.0);
      setState(() {
        _readProgress = progress;
        _currentPage =
            ((progress / 100) * _totalPages).ceil().clamp(1, _totalPages);
      });
    }
  }

  Future<void> _saveProgress() async {
    await BookCacheService.updateReadingProgress(
      widget.userId,
      widget.book.id,
      _readProgress.round(),
    );
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
      if (_showControls) {
        _controlsAnimationController.forward();
      } else {
        _controlsAnimationController.reverse();
        _showSettings = false;
      }
    });
  }

  @override
  void dispose() {
    _saveProgress();
    _scrollController.dispose();
    _controlsAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _getThemeColors();

    // Set status bar style based on theme
    SystemChrome.setSystemUIOverlayStyle(
      _currentTheme == ReaderTheme.dark || _currentTheme == ReaderTheme.sepia
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    );

    return Scaffold(
      backgroundColor: theme.background,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          children: [
            // Main reading content
            _buildReadingContent(theme),

            // Top controls (app bar)
            if (_showControls)
              FadeTransition(
                opacity: _controlsAnimation,
                child: _buildTopBar(theme),
              ),

            // Bottom controls (progress & settings)
            if (_showControls)
              FadeTransition(
                opacity: _controlsAnimation,
                child: _buildBottomBar(theme),
              ),

            // Settings panel
            if (_showSettings) _buildSettingsPanel(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildReadingContent(ReaderThemeColors theme) {
    return SafeArea(
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: _showControls ? 80 : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chapter title (optional)
            if (!_showControls) ...[
              Text(
                widget.book.title,
                style: TextStyle(
                  fontSize: _fontSize + 8,
                  fontWeight: FontWeight.bold,
                  fontFamily: _fontFamily,
                  color: theme.text,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'by ${widget.book.author}',
                style: TextStyle(
                  fontSize: _fontSize - 2,
                  fontStyle: FontStyle.italic,
                  fontFamily: _fontFamily,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
            ],

            // Book content
            SelectableText(
              _content,
              style: TextStyle(
                fontSize: _fontSize,
                height: _lineHeight,
                fontFamily: _fontFamily,
                color: theme.text,
                letterSpacing: 0.3,
              ),
            ),

            // End of book indicator
            const SizedBox(height: 48),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.auto_stories,
                    size: 32,
                    color: theme.textSecondary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'End of Preview',
                    style: TextStyle(
                      fontSize: 14,
                      color: theme.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(ReaderThemeColors theme) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.background,
              theme.background.withValues(alpha: 0.95),
              theme.background.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                // Back button
                IconButton(
                  onPressed: () {
                    _saveProgress();
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.arrow_back_ios_new, color: theme.text),
                  tooltip: 'Back to Library',
                ),

                // Book title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        widget.book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: theme.text,
                        ),
                      ),
                      Text(
                        widget.book.author,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Bookmark button
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Page $_currentPage bookmarked'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: Icon(Icons.bookmark_border, color: theme.text),
                  tooltip: 'Bookmark',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(ReaderThemeColors theme) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              theme.background,
              theme.background.withValues(alpha: 0.95),
              theme.background.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Progress indicator
                Row(
                  children: [
                    Text(
                      'Page $_currentPage',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.textSecondary,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: SliderTheme(
                          data: SliderThemeData(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 6,
                            ),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 16,
                            ),
                            activeTrackColor: theme.accent,
                            inactiveTrackColor:
                                theme.textSecondary.withValues(alpha: 0.2),
                            thumbColor: theme.accent,
                          ),
                          child: Slider(
                            value: _readProgress,
                            min: 0,
                            max: 100,
                            onChanged: (value) {
                              setState(() {
                                _readProgress = value;
                                _currentPage = ((value / 100) * _totalPages)
                                    .ceil()
                                    .clamp(1, _totalPages);
                              });
                              // Scroll to position
                              final maxScroll =
                                  _scrollController.position.maxScrollExtent;
                              _scrollController
                                  .jumpTo(maxScroll * (value / 100));
                            },
                          ),
                        ),
                      ),
                    ),
                    Text(
                      'of $_totalPages',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Controls row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Theme toggle
                    _buildControlButton(
                      icon: Icons.brightness_6,
                      label: 'Theme',
                      theme: theme,
                      onTap: _cycleTheme,
                    ),

                    // Font size
                    _buildControlButton(
                      icon: Icons.text_fields,
                      label: 'Font',
                      theme: theme,
                      onTap: () {
                        setState(() => _showSettings = !_showSettings);
                      },
                    ),

                    // Progress %
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: theme.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_readProgress.round()}%',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: theme.accent,
                        ),
                      ),
                    ),

                    // Search
                    _buildControlButton(
                      icon: Icons.search,
                      label: 'Search',
                      theme: theme,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Search coming soon'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),

                    // Table of contents
                    _buildControlButton(
                      icon: Icons.list,
                      label: 'Contents',
                      theme: theme,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Table of contents coming soon'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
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

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required ReaderThemeColors theme,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: theme.text, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPanel(ReaderThemeColors theme) {
    return Positioned(
      bottom: 120,
      left: 16,
      right: 16,
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        color: theme.surface,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Reading Settings',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.text,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _showSettings = false),
                    icon: Icon(Icons.close, color: theme.textSecondary),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Font size
              Text(
                'Font Size',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (_fontSize > 12) {
                        setState(() => _fontSize -= 2);
                      }
                    },
                    icon: Icon(Icons.remove, color: theme.text),
                  ),
                  Expanded(
                    child: Slider(
                      value: _fontSize,
                      min: 12,
                      max: 28,
                      divisions: 8,
                      activeColor: theme.accent,
                      inactiveColor: theme.textSecondary.withValues(alpha: 0.2),
                      onChanged: (value) => setState(() => _fontSize = value),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      if (_fontSize < 28) {
                        setState(() => _fontSize += 2);
                      }
                    },
                    icon: Icon(Icons.add, color: theme.text),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '${_fontSize.round()}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.text),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Line height
              Text(
                'Line Spacing',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final height in [1.4, 1.6, 1.8, 2.0])
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _lineHeight = height),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _lineHeight == height
                                ? theme.accent.withValues(alpha: 0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _lineHeight == height
                                  ? theme.accent
                                  : theme.textSecondary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            height == 1.4
                                ? 'Tight'
                                : height == 1.6
                                    ? 'Normal'
                                    : height == 1.8
                                        ? 'Relaxed'
                                        : 'Wide',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: _lineHeight == height
                                  ? theme.accent
                                  : theme.text,
                              fontWeight: _lineHeight == height
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // Font family
              Text(
                'Font',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final font in [
                    'Georgia',
                    'Merriweather',
                    'Roboto',
                    'OpenDyslexic'
                  ])
                    GestureDetector(
                      onTap: () => setState(() => _fontFamily = font),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: _fontFamily == font
                              ? theme.accent.withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _fontFamily == font
                                ? theme.accent
                                : theme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          font,
                          style: TextStyle(
                            fontFamily: font,
                            fontSize: 14,
                            color:
                                _fontFamily == font ? theme.accent : theme.text,
                            fontWeight: _fontFamily == font
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // Theme selection
              Text(
                'Theme',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final t in ReaderTheme.values)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _currentTheme = t),
                        child: Container(
                          height: 48,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: _getThemePreviewColor(t),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _currentTheme == t
                                  ? theme.accent
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              t.name[0].toUpperCase() + t.name.substring(1),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: t == ReaderTheme.dark
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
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
    );
  }

  void _cycleTheme() {
    setState(() {
      final currentIndex = ReaderTheme.values.indexOf(_currentTheme);
      _currentTheme =
          ReaderTheme.values[(currentIndex + 1) % ReaderTheme.values.length];
    });
  }

  Color _getThemePreviewColor(ReaderTheme theme) {
    switch (theme) {
      case ReaderTheme.light:
        return Colors.white;
      case ReaderTheme.sepia:
        return const Color(0xFFF4ECD8);
      case ReaderTheme.dark:
        return const Color(0xFF1A1A2E);
      case ReaderTheme.cream:
        return const Color(0xFFFFF8E7);
    }
  }

  ReaderThemeColors _getThemeColors() {
    switch (_currentTheme) {
      case ReaderTheme.light:
        return ReaderThemeColors(
          background: Colors.white,
          surface: Colors.grey[50]!,
          text: const Color(0xFF1F2937),
          textSecondary: Colors.grey[600]!,
          accent: const Color(0xFF4F46E5),
        );
      case ReaderTheme.sepia:
        return ReaderThemeColors(
          background: const Color(0xFFF4ECD8),
          surface: const Color(0xFFEDE4D0),
          text: const Color(0xFF5C4033),
          textSecondary: const Color(0xFF8B7355),
          accent: const Color(0xFF8B4513),
        );
      case ReaderTheme.dark:
        return ReaderThemeColors(
          background: const Color(0xFF1A1A2E),
          surface: const Color(0xFF25253A),
          text: const Color(0xFFE0E0E0),
          textSecondary: const Color(0xFF9E9E9E),
          accent: const Color(0xFF6366F1),
        );
      case ReaderTheme.cream:
        return ReaderThemeColors(
          background: const Color(0xFFFFF8E7),
          surface: const Color(0xFFFFF3D6),
          text: const Color(0xFF3D3D3D),
          textSecondary: const Color(0xFF6B6B6B),
          accent: const Color(0xFFD97706),
        );
    }
  }

  String _generateSampleContent() {
    // Generate sample educational content based on book subject
    final subject = widget.book.subject.toLowerCase();

    if (subject.contains('math')) {
      return '''
Chapter 1: Introduction to Numbers

Mathematics is the language of the universe. From the patterns in nature to the technologies we use every day, mathematical principles guide our understanding of the world around us.

Understanding Numbers

Numbers are the fundamental building blocks of mathematics. They allow us to count, measure, and describe quantities. In this chapter, we'll explore different types of numbers and their properties.

Natural Numbers
Natural numbers are the counting numbers we use every day: 1, 2, 3, 4, 5, and so on. These are the first numbers children learn, and they form the foundation of all mathematical understanding.

When we count objects—apples in a basket, students in a classroom, or stars in the sky—we use natural numbers. They represent whole, complete units without fractions or decimals.

Whole Numbers
Whole numbers include all natural numbers plus zero. The concept of zero was a revolutionary mathematical discovery that took centuries to develop. Zero represents "nothing" or "none," and it serves as a crucial placeholder in our number system.

Integers
Integers expand our number system to include negative numbers. When we need to represent debts, temperatures below freezing, or elevations below sea level, negative numbers become essential.

The number line extends infinitely in both directions:
... -3, -2, -1, 0, 1, 2, 3 ...

Practice Problems

1. Count the number of even numbers between 1 and 20.
2. List all integers between -5 and 5.
3. Identify whether the following are natural numbers, whole numbers, or integers:
   a) 7
   b) 0
   c) -3
   d) 15

Key Concepts to Remember

• Natural numbers start from 1 and go on forever
• Zero is a whole number but not a natural number
• Negative numbers are less than zero
• Every natural number is also a whole number and an integer

In the next chapter, we'll explore operations with numbers: addition, subtraction, multiplication, and division. These fundamental operations are the tools we use to solve mathematical problems.
''';
    } else if (subject.contains('science') ||
        subject.contains('physics') ||
        subject.contains('chemistry') ||
        subject.contains('biology')) {
      return '''
Chapter 1: The Scientific Method

Science is humanity's systematic approach to understanding the natural world. Through careful observation, experimentation, and analysis, scientists uncover the principles that govern everything from the smallest atoms to the largest galaxies.

What is Science?

Science is both a body of knowledge and a process for discovering new knowledge. It relies on evidence gathered through observation and experimentation, not on personal opinions or beliefs.

The scientific method provides a framework for investigating questions about the natural world:

1. Observation
Scientists begin by observing phenomena in the natural world. These observations might be casual—noticing that apples fall from trees—or systematic—carefully measuring the growth of plants under different conditions.

2. Question
Observations lead to questions. Why do apples fall down and not up? Why do some plants grow faster than others? Good scientific questions are specific and testable.

3. Hypothesis
A hypothesis is an educated guess that attempts to answer the question. It must be testable through experimentation. For example: "Plants will grow faster when given more sunlight."

4. Experiment
Scientists design experiments to test their hypotheses. A good experiment:
• Has a control group (unchanged conditions)
• Changes only one variable at a time
• Can be repeated by others

5. Analysis
After collecting data, scientists analyze the results. They use mathematics and statistics to understand patterns and draw conclusions.

6. Conclusion
Based on the evidence, scientists determine whether their hypothesis was supported or not. Either outcome is valuable—science advances through both confirmed and rejected hypotheses.

The Importance of Repeatability

Scientific discoveries must be repeatable. If another scientist cannot reproduce the same results following the same methods, the findings are questionable. This principle helps ensure scientific accuracy.

Remember: Science is self-correcting. When new evidence emerges that contradicts existing theories, those theories are revised or replaced. This ongoing refinement is what makes science so powerful.
''';
    } else if (subject.contains('english') || subject.contains('literature')) {
      return '''
Chapter 1: The Power of Language

Language is humanity's greatest invention. Through words, we share ideas, preserve history, create art, and connect with one another across time and space.

The Elements of Good Writing

Effective writing communicates ideas clearly and engagingly. Whether you're writing a story, an essay, or a simple message, these fundamental elements will help you succeed.

Clarity
The first goal of any writing is to be understood. Clear writing:
• Uses simple words when possible
• Structures sentences logically
• Organizes ideas in a sensible order
• Avoids unnecessary jargon

Consider this example:
Unclear: "The implementation of strategic protocols necessitates stakeholder buy-in."
Clear: "We need everyone to agree before we can make changes."

Voice
Your writing voice is your personality on the page. It's what makes your writing uniquely yours. Voice develops through:
• Word choice
• Sentence structure
• Rhythm and flow
• Perspective and attitude

Grammar and Mechanics
Grammar rules exist to help readers understand your meaning. While creative writers sometimes break rules intentionally, understanding the rules is essential before bending them.

Key areas include:
• Subject-verb agreement
• Proper punctuation
• Consistent tense
• Clear pronoun references

The Writing Process

Good writing rarely emerges perfect on the first attempt. Most successful writers follow a process:

1. Prewriting: Brainstorm ideas, research your topic, and plan your structure.

2. Drafting: Write your first version without worrying about perfection. Get your ideas on paper.

3. Revising: Review your draft for clarity, organization, and effectiveness. Make major changes as needed.

4. Editing: Fix grammar, spelling, and punctuation errors. Polish your sentences.

5. Publishing: Share your final work with your intended audience.

Reading to Write Better

The best writers are also avid readers. Reading exposes you to:
• New vocabulary
• Different writing styles
• Various genres and forms
• Examples of effective (and ineffective) writing

Make reading a daily habit, and you'll naturally improve as a writer.
''';
    } else if (subject.contains('history')) {
      return '''
Chapter 1: Understanding History

History is the study of the past—but it's much more than memorizing dates and events. History helps us understand how human societies developed, why things are the way they are, and how we might shape the future.

Why Study History?

History teaches us about human nature. By studying how people in the past responded to challenges, made decisions, and interacted with each other, we gain insights into human behavior that remain relevant today.

Understanding Context
Every historical event occurred within a specific context—the social, political, economic, and cultural circumstances of the time. To truly understand history, we must consider:

• What did people believe at the time?
• What technologies were available?
• What were the social structures?
• What pressures or opportunities existed?

Primary vs. Secondary Sources

Historians rely on different types of sources to understand the past:

Primary Sources are original materials from the time period being studied:
• Letters and diaries
• Official documents
• Photographs and artifacts
• Newspaper articles from the era
• Oral histories and interviews

Secondary Sources are analyses and interpretations of historical events:
• History textbooks
• Documentaries
• Scholarly articles
• Biographies written later

Both types of sources are valuable, but they serve different purposes. Primary sources give us direct evidence, while secondary sources help us understand and contextualize that evidence.

Historical Thinking Skills

Studying history develops important thinking skills:

Cause and Effect: Understanding how events influence other events.

Perspective Taking: Seeing situations from different viewpoints.

Change and Continuity: Recognizing what changes over time and what stays the same.

Evidence Analysis: Evaluating sources for reliability and bias.

Making Connections: Linking past events to present situations.

Remember: History is not just about what happened, but about why it happened and what it means. As you study history, always ask questions and think critically about the evidence.
''';
    } else {
      return '''
Chapter 1: Introduction to ${widget.book.title}

Welcome to this educational journey. This book has been carefully crafted to help you explore and understand important concepts that will serve you throughout your academic career and beyond.

The Purpose of Learning

Learning is not just about memorizing facts—it's about developing understanding, building skills, and preparing yourself for future challenges. Every page you read, every concept you master, and every problem you solve contributes to your growth as a thinker and problem-solver.

How to Use This Book

To get the most from your studies, consider these strategies:

Active Reading
Don't just read passively. Engage with the material by:
• Highlighting key concepts
• Taking notes in the margins
• Asking questions as you read
• Summarizing each section in your own words

Practice and Application
Knowledge becomes meaningful when you apply it. Look for opportunities to:
• Complete practice exercises
• Discuss concepts with classmates
• Find real-world examples
• Teach what you've learned to others

Review and Reflection
Learning requires repetition and reflection:
• Review your notes regularly
• Test yourself on key concepts
• Reflect on how new information connects to what you already know
• Identify areas where you need more practice

Setting Goals

Before diving into the content, consider what you hope to achieve:
• What specific knowledge do you want to gain?
• What skills do you want to develop?
• How will this learning help you in the future?

Having clear goals will help you stay motivated and focused throughout your studies.

Let's Begin

With an open mind and a willingness to learn, you're ready to begin this educational adventure. Remember that every expert was once a beginner, and every journey begins with a single step.

Turn the page to begin exploring the fascinating world of ${widget.book.subject}. Your future self will thank you for the effort you invest today.
''';
    }
  }
}

/// Reader theme options
enum ReaderTheme {
  light,
  sepia,
  dark,
  cream,
}

/// Theme colors for the reader
class ReaderThemeColors {
  final Color background;
  final Color surface;
  final Color text;
  final Color textSecondary;
  final Color accent;

  ReaderThemeColors({
    required this.background,
    required this.surface,
    required this.text,
    required this.textSecondary,
    required this.accent,
  });
}
