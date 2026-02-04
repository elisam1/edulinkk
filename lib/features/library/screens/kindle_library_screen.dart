import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/modern_theme.dart';
import '../../../core/services/book_cache_service.dart';
import '../../auth/bloc/auth_bloc.dart';
import 'book_reader_screen.dart';

/// Modern Digital Library Screen
/// Features: My Books + Store with real books from Open Library API
/// Uses caching for performance and offline access
class KindleLibraryScreen extends StatefulWidget {
  const KindleLibraryScreen({super.key});

  @override
  State<KindleLibraryScreen> createState() => _KindleLibraryScreenState();
}

class _KindleLibraryScreenState extends State<KindleLibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  String _searchQuery = '';

  // Dynamic data
  List<CachedBook> _myBooks = [];
  List<CachedBook> _storeBooks = [];
  List<CachedBook> _booksInProgress = [];
  bool _isLoadingStore = true;
  bool _isLoadingMyBooks = true;
  String? _currentUserId;

  // Categories
  final List<Map<String, dynamic>> _categories = [
    {'id': 'all', 'name': 'All', 'icon': Icons.apps},
    {'id': 'mathematics', 'name': 'Mathematics', 'icon': Icons.calculate},
    {'id': 'science', 'name': 'Science', 'icon': Icons.science},
    {'id': 'english_language', 'name': 'English', 'icon': Icons.menu_book},
    {'id': 'history', 'name': 'History', 'icon': Icons.history_edu},
    {'id': 'geography', 'name': 'Geography', 'icon': Icons.public},
    {'id': 'literature', 'name': 'Literature', 'icon': Icons.auto_stories},
    {'id': 'computer_science', 'name': 'Technology', 'icon': Icons.computer},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(_onSearchChanged);
    _loadData();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
    if (_searchQuery.length >= 3) {
      _searchBooks(_searchQuery);
    }
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadMyBooks(),
      _loadStoreBooks(),
    ]);
  }

  Future<void> _loadMyBooks() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _currentUserId = authState.user.id;

      final books = BookCacheService.getUserLibrary(_currentUserId!);
      final inProgress = BookCacheService.getBooksInProgress(_currentUserId!);

      if (mounted) {
        setState(() {
          _myBooks = books;
          _booksInProgress = inProgress;
          _isLoadingMyBooks = false;
        });
      }
    } else {
      setState(() {
        _isLoadingMyBooks = false;
      });
    }
  }

  Future<void> _loadStoreBooks() async {
    try {
      // Load books from the selected category
      final subject =
          _selectedCategory == 'all' ? 'education' : _selectedCategory;
      final books =
          await BookCacheService.fetchBooksBySubject(subject, limit: 30);

      if (mounted) {
        setState(() {
          _storeBooks = books;
          _isLoadingStore = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingStore = false;
        });
      }
    }
  }

  Future<void> _searchBooks(String query) async {
    setState(() => _isLoadingStore = true);

    final books = await BookCacheService.searchBooks(query);

    if (mounted) {
      setState(() {
        _storeBooks = books;
        _isLoadingStore = false;
      });
    }
  }

  Future<void> _addToLibrary(CachedBook book) async {
    if (_currentUserId == null) return;

    await BookCacheService.addToUserLibrary(_currentUserId!, book);

    if (mounted) {
      setState(() {
        _myBooks.add(book);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${book.title} added to your library'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: ModernTheme.success,
        ),
      );
    }
  }

  Future<void> _removeFromLibrary(CachedBook book) async {
    if (_currentUserId == null) return;

    await BookCacheService.removeFromUserLibrary(_currentUserId!, book.id);

    if (mounted) {
      setState(() {
        _myBooks.removeWhere((b) => b.id == book.id);
        _booksInProgress.removeWhere((b) => b.id == book.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${book.title} removed from your library'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  bool _isInLibrary(String bookId) {
    return _myBooks.any((b) => b.id == bookId);
  }

  void _openReader(CachedBook book) {
    if (_currentUserId == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookReaderScreen(
          book: book,
          userId: _currentUserId!,
        ),
      ),
    ).then((_) {
      // Refresh progress when returning from reader
      _loadMyBooks();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<CachedBook> _getFilteredStoreBooks() {
    var books = _storeBooks;

    if (_searchQuery.isNotEmpty && _searchQuery.length >= 3) {
      books = books.where((b) {
        return b.title.toLowerCase().contains(_searchQuery) ||
            b.author.toLowerCase().contains(_searchQuery) ||
            b.subject.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    return books;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFC),
      appBar: _buildAppBar(isDark),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyBooksTab(isDark),
          _buildStoreTab(isDark),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: ModernTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child:
                const Icon(Icons.auto_stories, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            'Library',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
      bottom: TabBar(
        controller: _tabController,
        indicatorColor: ModernTheme.primaryBlue,
        indicatorWeight: 3,
        labelColor: ModernTheme.primaryBlue,
        unselectedLabelColor: isDark ? Colors.grey[400] : Colors.grey[600],
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        tabs: [
          Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.book, size: 20),
                const SizedBox(width: 8),
                Text('My Books (${_myBooks.length})'),
              ],
            ),
          ),
          const Tab(text: 'Browse', icon: Icon(Icons.explore, size: 20)),
        ],
      ),
    );
  }

  // ===== MY BOOKS TAB =====
  Widget _buildMyBooksTab(bool isDark) {
    if (_isLoadingMyBooks) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_myBooks.isEmpty) {
      return _buildEmptyMyBooks(isDark);
    }

    return CustomScrollView(
      slivers: [
        // Continue Reading Section
        if (_booksInProgress.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _buildContinueReadingSection(isDark),
            ),
          ),

        // Library Title
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                16, _booksInProgress.isNotEmpty ? 24 : 16, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Library',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                Text(
                  '${_myBooks.length} books',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Books Grid
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.55,
              crossAxisSpacing: 16,
              mainAxisSpacing: 20,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final book = _myBooks[index];
                return _buildMyBookCard(book, isDark);
              },
              childCount: _myBooks.length,
            ),
          ),
        ),

        // Bottom padding
        const SliverToBoxAdapter(
          child: SizedBox(height: 100),
        ),
      ],
    );
  }

  Widget _buildEmptyMyBooks(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.library_books_outlined,
            size: 80,
            color: isDark ? Colors.grey[600] : Colors.grey[400],
          ),
          const SizedBox(height: 24),
          Text(
            'Your Library is Empty',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Browse the store to find books',
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _tabController.animateTo(1),
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.primaryBlue,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            icon: const Icon(Icons.explore, color: Colors.white),
            label: const Text('Browse Books',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueReadingSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Continue Reading',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _booksInProgress.length,
            itemBuilder: (context, index) {
              final book = _booksInProgress[index];
              return _buildContinueReadingCard(book, isDark);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContinueReadingCard(CachedBook book, bool isDark) {
    return GestureDetector(
      onTap: () => _openReader(book),
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: book.coverUrl.isNotEmpty
                  ? Image.network(
                      book.coverUrl,
                      width: 60,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _buildPlaceholderCover(60, 90),
                    )
                  : _buildPlaceholderCover(60, 90),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: book.readProgress / 100,
                    backgroundColor:
                        isDark ? Colors.grey[700] : Colors.grey[200],
                    color: ModernTheme.primaryBlue,
                    minHeight: 3,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${book.readProgress}% complete',
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontSize: 10,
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

  Widget _buildMyBookCard(CachedBook book, bool isDark) {
    return GestureDetector(
      onTap: () => _openReader(book),
      onLongPress: () => _showBookOptions(book),
      child: Column(
        children: [
          // Book Cover
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(2, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    book.coverUrl.isNotEmpty
                        ? Image.network(
                            book.coverUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _buildPlaceholderCover(),
                          )
                        : _buildPlaceholderCover(),

                    // Progress indicator at bottom
                    if (book.readProgress > 0)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 4,
                          color: Colors.black26,
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: book.readProgress / 100,
                            child: Container(color: ModernTheme.primaryBlue),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Book title
          Text(
            book.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  void _showBookOptions(CachedBook book) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: book.coverUrl.isNotEmpty
                          ? Image.network(book.coverUrl,
                              width: 50, height: 75, fit: BoxFit.cover)
                          : _buildPlaceholderCover(50, 75),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1F2937),
                            ),
                          ),
                          Text(
                            book.author,
                            style: TextStyle(
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.chrome_reader_mode),
                title: const Text('Read Now'),
                onTap: () {
                  Navigator.pop(context);
                  _openReader(book);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove from Library',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _removeFromLibrary(book);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  // ===== STORE TAB =====
  Widget _buildStoreTab(bool isDark) {
    return CustomScrollView(
      slivers: [
        // Search Bar
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1F2937)),
                decoration: InputDecoration(
                  hintText: 'Search books, authors...',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.grey[500] : Colors.grey[400]),
                  prefixIcon: Icon(Icons.search,
                      color: isDark ? Colors.grey[400] : Colors.grey[500]),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _loadStoreBooks();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
        ),

        // Categories
        SliverToBoxAdapter(
          child: SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category['id'];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    selected: isSelected,
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          category['icon'] as IconData,
                          size: 16,
                          color: isSelected
                              ? Colors.white
                              : ModernTheme.primaryBlue,
                        ),
                        const SizedBox(width: 6),
                        Text(category['name'] as String),
                      ],
                    ),
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category['id'] as String;
                        _isLoadingStore = true;
                      });
                      _loadStoreBooks();
                    },
                    backgroundColor:
                        isDark ? const Color(0xFF2D2D2D) : Colors.white,
                    selectedColor: ModernTheme.primaryBlue,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white : const Color(0xFF1F2937)),
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? ModernTheme.primaryBlue
                          : Colors.grey.withValues(alpha: 0.3),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 16)),

        // Loading or Books Grid
        if (_isLoadingStore)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_storeBooks.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No books found',
                    style: TextStyle(
                      fontSize: 18,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _selectedCategory = 'all');
                      _loadStoreBooks();
                    },
                    child: const Text('Clear filters'),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final book = _getFilteredStoreBooks()[index];
                  return _buildStoreBookCard(book, isDark);
                },
                childCount: _getFilteredStoreBooks().length,
              ),
            ),
          ),

        // Bottom padding
        const SliverToBoxAdapter(
          child: SizedBox(height: 100),
        ),
      ],
    );
  }

  Widget _buildStoreBookCard(CachedBook book, bool isDark) {
    final inLibrary = _isInLibrary(book.id);

    return GestureDetector(
      onTap: () => _showBookDetails(book),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book Cover
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
                    child: book.coverUrl.isNotEmpty
                        ? Image.network(
                            book.coverUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _buildPlaceholderCover(),
                          )
                        : _buildPlaceholderCover(),
                  ),

                  // In Library badge
                  if (inLibrary)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: ModernTheme.success,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check, color: Colors.white, size: 12),
                            SizedBox(width: 4),
                            Text(
                              'In Library',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Book Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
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

  void _showBookDetails(CachedBook book) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inLibrary = _isInLibrary(book.id);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Handle
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(24),
                      children: [
                        // Book Header
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Cover
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 120,
                                height: 180,
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: book.coverUrl.isNotEmpty
                                    ? Image.network(book.coverUrl,
                                        fit: BoxFit.cover)
                                    : _buildPlaceholderCover(120, 180),
                              ),
                            ),
                            const SizedBox(width: 20),

                            // Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.title,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF1F2937),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'by ${book.author}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildInfoChip(Icons.category, book.subject),
                                  if (book.firstPublishYear != null) ...[
                                    const SizedBox(height: 8),
                                    _buildInfoChip(Icons.calendar_today,
                                        book.firstPublishYear!),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Description
                        if (book.description != null &&
                            book.description!.isNotEmpty) ...[
                          Text(
                            'About this book',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            book.description!,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.6,
                              color:
                                  isDark ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: inLibrary
                                    ? () {
                                        Navigator.pop(context);
                                        _openReader(book);
                                      }
                                    : () {
                                        _addToLibrary(book);
                                        Navigator.pop(context);
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ModernTheme.primaryBlue,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: Icon(
                                  inLibrary
                                      ? Icons.chrome_reader_mode
                                      : Icons.add,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  inLibrary ? 'Read Now' : 'Add to Library',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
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
          },
        );
      },
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ModernTheme.primaryBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: ModernTheme.primaryBlue),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: ModernTheme.primaryBlue,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderCover([double? width, double? height]) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ModernTheme.primaryBlue.withValues(alpha: 0.3),
            ModernTheme.primaryPurple.withValues(alpha: 0.3),
          ],
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.auto_stories,
          size: 32,
          color: Colors.white70,
        ),
      ),
    );
  }
}
