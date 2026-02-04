import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/modern_theme.dart';
import '../../../data/models/book_model.dart';
import '../../auth/bloc/auth_bloc.dart';

/// Digital Library Screen - Amazon-style book store UI
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _sortBy = 'Popular';
  bool _isGridView = true;

  final List<String> _categories = [
    'All',
    'Mathematics',
    'Science',
    'English',
    'History',
    'Geography',
    'Literature',
    'Technology',
  ];

  final List<String> _sortOptions = [
    'Popular',
    'New Arrivals',
    'Title A-Z',
    'Title Z-A',
    'Author',
  ];

  // Demo books data with cover images
  final List<BookModel> _demoBooks = [
    BookModel(
      id: '1',
      title: 'Introduction to Algebra',
      author: 'Dr. Kwame Mensah',
      category: 'Mathematics',
      description:
          'A comprehensive guide to algebraic concepts for middle school students. Learn the fundamentals of equations, variables, and mathematical expressions.',
      coverUrl:
          'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=300',
      isDigital: true,
      fileSizeMb: 2.5,
      totalCopies: 50,
      availableCopies: 42,
      gradeLevels: [5, 6, 7],
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      isFree: true, // Free book
    ),
    BookModel(
      id: '2',
      title: 'Basic Chemistry Principles',
      author: 'Prof. Ama Adjei',
      category: 'Science',
      description:
          'Explore the fascinating world of chemistry with interactive experiments and clear explanations of atomic structure and chemical reactions.',
      coverUrl:
          'https://images.unsplash.com/photo-1532634922-8fe0b757fb13?w=300',
      isDigital: true,
      fileSizeMb: 3.2,
      totalCopies: 40,
      availableCopies: 35,
      gradeLevels: [6, 7, 8],
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      isFree: false, // Premium book
      priceWeekly: 5.0,
      priceMonthly: 15.0,
      currency: 'GHS',
    ),
    BookModel(
      id: '3',
      title: 'English Grammar Mastery',
      author: 'Mrs. Grace Osei',
      category: 'English',
      description:
          'Master English grammar with practical exercises and real-world examples. Perfect for improving writing and communication skills.',
      coverUrl:
          'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?w=300',
      isDigital: true,
      fileSizeMb: 1.8,
      totalCopies: 60,
      availableCopies: 48,
      gradeLevels: [4, 5, 6],
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      isFree: true, // Free book
    ),
    BookModel(
      id: '4',
      title: 'World History: Ancient Civilizations',
      author: 'Dr. Kofi Asante',
      category: 'History',
      description:
          'Journey through time and explore the great ancient civilizations that shaped our world. From Egypt to Greece, discover the stories of our ancestors.',
      coverUrl:
          'https://images.unsplash.com/photo-1461360370896-922624d12a74?w=300',
      isDigital: true,
      fileSizeMb: 4.1,
      totalCopies: 35,
      availableCopies: 28,
      gradeLevels: [7, 8, 9],
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      isFree: false, // Premium book
      priceWeekly: 5.0,
      priceMonthly: 12.0,
      currency: 'GHS',
    ),
    BookModel(
      id: '5',
      title: 'Geography of Africa',
      author: 'Dr. Akua Boateng',
      category: 'Geography',
      description:
          'Discover the diverse landscapes, climates, and cultures of the African continent. Learn about natural resources and environmental challenges.',
      coverUrl:
          'https://images.unsplash.com/photo-1489392191049-fc10c97e64b6?w=300',
      isDigital: true,
      fileSizeMb: 5.3,
      totalCopies: 45,
      availableCopies: 40,
      gradeLevels: [5, 6, 7, 8],
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      isFree: true, // Free book
    ),
    BookModel(
      id: '6',
      title: 'Physics Fundamentals',
      author: 'Prof. Yaw Darko',
      category: 'Science',
      description:
          'Understanding the laws that govern our universe. From motion to energy, explore the principles of physics through engaging content.',
      coverUrl:
          'https://images.unsplash.com/photo-1636466497217-26a8cbeaf0aa?w=300',
      isDigital: true,
      fileSizeMb: 3.8,
      totalCopies: 30,
      availableCopies: 25,
      gradeLevels: [8, 9, 10],
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      isFree: false, // Premium book
      priceWeekly: 5.0,
      priceMonthly: 15.0,
      currency: 'GHS',
    ),
    BookModel(
      id: '7',
      title: 'Creative Writing Workshop',
      author: 'Ms. Efua Annan',
      category: 'Literature',
      description:
          'Unleash your creativity with guided writing exercises and storytelling techniques. Perfect for aspiring young writers.',
      coverUrl:
          'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=300',
      isDigital: true,
      fileSizeMb: 2.1,
      totalCopies: 55,
      availableCopies: 50,
      gradeLevels: [4, 5, 6, 7],
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      isFree: true, // Free book
    ),
    BookModel(
      id: '8',
      title: 'Computer Science Basics',
      author: 'Mr. Samuel Owusu',
      category: 'Technology',
      description:
          'Introduction to programming, algorithms, and computational thinking. Start your journey into the world of technology.',
      coverUrl:
          'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=300',
      isDigital: true,
      fileSizeMb: 4.5,
      totalCopies: 25,
      availableCopies: 18,
      gradeLevels: [7, 8, 9],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      isFree: false, // Premium book
      priceWeekly: 5.0,
      priceMonthly: 18.0,
      currency: 'GHS',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BookModel> _getFilteredBooks() {
    var filtered = _demoBooks;

    // Filter by category
    if (_selectedCategory != 'All') {
      filtered =
          filtered.where((b) => b.category == _selectedCategory).toList();
    }

    // Filter by search
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((b) {
        return b.title.toLowerCase().contains(query) ||
            (b.author?.toLowerCase().contains(query) ?? false) ||
            (b.description?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    // Sort
    switch (_sortBy) {
      case 'New Arrivals':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'Title A-Z':
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'Title Z-A':
        filtered.sort((a, b) => b.title.compareTo(a.title));
        break;
      case 'Author':
        filtered.sort((a, b) => (a.author ?? '').compareTo(b.author ?? ''));
        break;
      default: // Popular
        filtered.sort((a, b) => (b.totalCopies - b.availableCopies)
            .compareTo(a.totalCopies - a.availableCopies));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 1100;
    final isTablet = MediaQuery.of(context).size.width > 700;
    final authState = context.watch<AuthBloc>().state;
    final isTeacherOrAdmin = authState is AuthAuthenticated &&
        (authState.user.role == 'teacher' ||
            authState.user.role == 'school_admin');

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar
          _buildAppBar(context),

          // Hero Section
          SliverToBoxAdapter(child: _buildHeroSection()),

          // Search and Filters
          SliverToBoxAdapter(child: _buildSearchAndFilters()),

          // Category Pills
          SliverToBoxAdapter(child: _buildCategoryPills()),

          // View Controls
          SliverToBoxAdapter(child: _buildViewControls()),

          // Books Grid/List
          _isGridView
              ? _buildBooksGrid(isDesktop, isTablet)
              : _buildBooksList(),
        ],
      ),
      floatingActionButton: isTeacherOrAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showUploadDialog(context),
              backgroundColor: ModernTheme.primaryBlue,
              icon: const Icon(Icons.add),
              label: const Text('Upload Book'),
            )
          : null,
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF1F2937),
      elevation: 1,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: ModernTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.menu_book, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            'Digital Library',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.download_outlined),
          onPressed: () => _showDownloadsSheet(context),
          tooltip: 'My Downloads',
        ),
        IconButton(
          icon: const Icon(Icons.bookmark_outline),
          onPressed: () {},
          tooltip: 'Bookmarks',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHeroSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ModernTheme.primaryBlue,
            ModernTheme.primaryPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ModernTheme.primaryBlue.withAlpha(77),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Discover Knowledge',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Explore ${_demoBooks.length}+ educational resources',
                  style: TextStyle(
                    color: Colors.white.withAlpha(230),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildStatChip(Icons.book, '${_demoBooks.length} Books'),
                    const SizedBox(width: 12),
                    _buildStatChip(
                        Icons.category, '${_categories.length - 1} Categories'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(51),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.auto_stories,
              color: Colors.white,
              size: 50,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(51),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(13),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by title, author, or subject...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() => _searchController.clear());
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
                onChanged: (value) => setState(() {}),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(13),
                  blurRadius: 10,
                ),
              ],
            ),
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.sort),
              tooltip: 'Sort by',
              onSelected: (value) => setState(() => _sortBy = value),
              itemBuilder: (context) => _sortOptions
                  .map((option) => PopupMenuItem(
                        value: option,
                        child: Row(
                          children: [
                            if (_sortBy == option)
                              Icon(Icons.check,
                                  color: ModernTheme.primaryBlue, size: 18),
                            if (_sortBy != option) const SizedBox(width: 18),
                            const SizedBox(width: 8),
                            Text(option),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPills() {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedCategory = category);
              },
              backgroundColor: Colors.white,
              selectedColor: ModernTheme.primaryBlue.withAlpha(38),
              checkmarkColor: ModernTheme.primaryBlue,
              labelStyle: TextStyle(
                color: isSelected ? ModernTheme.primaryBlue : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? ModernTheme.primaryBlue
                      : Colors.grey.shade300,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildViewControls() {
    final filteredBooks = _getFilteredBooks();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Text(
            '${filteredBooks.length} books found',
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                _buildViewToggle(Icons.grid_view, true),
                _buildViewToggle(Icons.view_list, false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewToggle(IconData icon, bool isGrid) {
    final isSelected = _isGridView == isGrid;
    return InkWell(
      onTap: () => setState(() => _isGridView = isGrid),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? ModernTheme.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isSelected ? Colors.white : Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildBooksGrid(bool isDesktop, bool isTablet) {
    final books = _getFilteredBooks();
    final crossAxisCount = isDesktop ? 5 : (isTablet ? 3 : 2);

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: 0.55,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildBookCard(books[index]),
          childCount: books.length,
        ),
      ),
    );
  }

  Widget _buildBooksList() {
    final books = _getFilteredBooks();

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildBookListTile(books[index]),
          childCount: books.length,
        ),
      ),
    );
  }

  Widget _buildBookCard(BookModel book) {
    return GestureDetector(
      onTap: () => _showBookDetails(context, book),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book Cover
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(16)),
                      color: Colors.grey[200],
                    ),
                    child: ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(16)),
                      child: book.coverUrl != null
                          ? Image.network(
                              book.coverUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildPlaceholderCover(book),
                            )
                          : _buildPlaceholderCover(book),
                    ),
                  ),
                  // Category Badge
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(book.category),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        book.category ?? 'General',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  // Digital Badge
                  if (book.isDigital)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(26),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.cloud_download_outlined,
                          size: 16,
                          color: ModernTheme.primaryBlue,
                        ),
                      ),
                    ),
                  // Pricing Badge
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: book.isFree
                            ? ModernTheme.success
                            : ModernTheme.warning,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        book.isFree
                            ? 'FREE'
                            : '${book.currency ?? 'GHS'} ${book.priceWeekly?.toStringAsFixed(0) ?? '5'}/wk',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Book Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author ?? 'Unknown Author',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(Icons.star, size: 14, color: Colors.amber[600]),
                        const SizedBox(width: 4),
                        Text(
                          '4.${(book.id.hashCode % 10).abs()}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        if (book.fileSizeMb != null)
                          Text(
                            '${book.fileSizeMb} MB',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                      ],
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

  Widget _buildBookListTile(BookModel book) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _showBookDetails(context, book),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Cover
              Container(
                width: 80,
                height: 110,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey[200],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: book.coverUrl != null
                      ? Image.network(
                          book.coverUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildPlaceholderCover(book),
                        )
                      : _buildPlaceholderCover(book),
                ),
              ),
              const SizedBox(width: 16),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(book.category).withAlpha(26),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        book.category ?? 'General',
                        style: TextStyle(
                          fontSize: 10,
                          color: _getCategoryColor(book.category),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      book.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author ?? 'Unknown Author',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.star, size: 16, color: Colors.amber[600]),
                        const SizedBox(width: 4),
                        Text(
                          '4.${(book.id.hashCode % 10).abs()}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 16),
                        if (book.fileSizeMb != null) ...[
                          Icon(Icons.storage,
                              size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Text(
                            '${book.fileSizeMb} MB',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Actions
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.bookmark_border),
                    onPressed: () {},
                    color: Colors.grey[600],
                  ),
                  IconButton(
                    icon: const Icon(Icons.download_outlined),
                    onPressed: () => _downloadBook(book),
                    color: ModernTheme.primaryBlue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderCover(BookModel book) {
    return Container(
      color: _getCategoryColor(book.category).withAlpha(51),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getCategoryIcon(book.category),
              size: 40,
              color: _getCategoryColor(book.category),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                book.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: _getCategoryColor(book.category),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBookDetails(BuildContext context, BookModel book) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(24),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Cover
                        Container(
                          width: 120,
                          height: 180,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(51),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: book.coverUrl != null
                                ? Image.network(
                                    book.coverUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            _buildPlaceholderCover(book),
                                  )
                                : _buildPlaceholderCover(book),
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getCategoryColor(book.category)
                                      .withAlpha(26),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  book.category ?? 'General',
                                  style: TextStyle(
                                    color: _getCategoryColor(book.category),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                book.title,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'by ${book.author ?? 'Unknown Author'}',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(Icons.star,
                                      color: Colors.amber[600], size: 20),
                                  const SizedBox(width: 4),
                                  Text(
                                    '4.${(book.id.hashCode % 10).abs()}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '(${50 + book.id.hashCode % 100} reviews)',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Pricing Section (for paid books)
                    if (!book.isFree) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: ModernTheme.warning.withAlpha(26),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: ModernTheme.warning.withAlpha(77)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.lock,
                                    color: ModernTheme.warning, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'Premium Book',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Choose a subscription plan to access this book:',
                              style:
                                  TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildPricingOption(
                                    'Weekly',
                                    '${book.currency ?? 'GHS'} ${book.priceWeekly?.toStringAsFixed(2) ?? '5.00'}',
                                    '7 days access',
                                    ModernTheme.primaryBlue,
                                    () => _subscribeToPlan(book, 'weekly'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildPricingOption(
                                    'Monthly',
                                    '${book.currency ?? 'GHS'} ${book.priceMonthly?.toStringAsFixed(2) ?? '15.00'}',
                                    '30 days access',
                                    ModernTheme.success,
                                    () => _subscribeToPlan(book, 'monthly'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ] else ...[
                      // Free book banner
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: ModernTheme.success.withAlpha(26),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle,
                                color: ModernTheme.success, size: 24),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'This book is FREE! You can read and download it anytime.',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _downloadBook(book),
                            icon: const Icon(Icons.download),
                            label: const Text('Download'),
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
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.bookmark_border),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.share),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Details
                    _buildDetailRow(
                        'File Size', '${book.fileSizeMb ?? 'N/A'} MB'),
                    _buildDetailRow(
                        'Grade Levels', book.gradeLevels?.join(', ') ?? 'All'),
                    _buildDetailRow('Copies',
                        '${book.availableCopies}/${book.totalCopies}'),
                    _buildDetailRow('Format',
                        book.isDigital ? 'Digital (PDF)' : 'Physical'),
                    const SizedBox(height: 24),
                    // Description
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      book.description ?? 'No description available.',
                      style: TextStyle(
                        color: Colors.grey[700],
                        height: 1.6,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingOption(
    String plan,
    String price,
    String duration,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withAlpha(26),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(77)),
        ),
        child: Column(
          children: [
            Text(
              plan,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              duration,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _subscribeToPlan(BookModel book, String plan) {
    Navigator.pop(context); // Close the details sheet
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.payment, color: ModernTheme.primaryBlue),
            const SizedBox(width: 8),
            const Text('Subscribe'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('You selected the $plan plan for:'),
            const SizedBox(height: 8),
            Text(
              book.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ModernTheme.primaryBlue.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Amount:'),
                  Text(
                    plan == 'weekly'
                        ? '${book.currency ?? 'GHS'} ${book.priceWeekly?.toStringAsFixed(2) ?? '5.00'}'
                        : '${book.currency ?? 'GHS'} ${book.priceMonthly?.toStringAsFixed(2) ?? '15.00'}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Payment methods:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildPaymentMethod('Mobile Money', Icons.phone_android),
                const SizedBox(width: 12),
                _buildPaymentMethod('Card', Icons.credit_card),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.info, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Payment integration coming soon! For now, contact your school admin.',
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: ModernTheme.primaryBlue,
                  duration: const Duration(seconds: 4),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Proceed to Pay'),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethod(String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: ModernTheme.primaryBlue),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }

  void _showDownloadsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Downloads',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Icon(Icons.download_done, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'No downloads yet',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showUploadDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _UploadBookSheet(),
    );
  }

  void _downloadBook(BookModel book) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            Text('Downloading "${book.title}"...'),
          ],
        ),
        backgroundColor: ModernTheme.primaryBlue,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Color _getCategoryColor(String? category) {
    switch (category) {
      case 'Mathematics':
        return ModernTheme.primaryBlue;
      case 'Science':
        return ModernTheme.success;
      case 'English':
        return ModernTheme.primaryPurple;
      case 'History':
        return Colors.brown;
      case 'Geography':
        return ModernTheme.accentTeal;
      case 'Literature':
        return Colors.pink;
      case 'Technology':
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String? category) {
    switch (category) {
      case 'Mathematics':
        return Icons.calculate;
      case 'Science':
        return Icons.science;
      case 'English':
        return Icons.text_fields;
      case 'History':
        return Icons.history_edu;
      case 'Geography':
        return Icons.public;
      case 'Literature':
        return Icons.auto_stories;
      case 'Technology':
        return Icons.computer;
      default:
        return Icons.book;
    }
  }
}

/// Upload Book Bottom Sheet
class _UploadBookSheet extends StatefulWidget {
  const _UploadBookSheet();

  @override
  State<_UploadBookSheet> createState() => _UploadBookSheetState();
}

class _UploadBookSheetState extends State<_UploadBookSheet> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategory;
  XFile? _coverImage;
  PlatformFile? _bookFile;
  final List<int> _selectedGrades = [];
  bool _isUploading = false;

  final List<String> _categories = [
    'Mathematics',
    'Science',
    'English',
    'History',
    'Geography',
    'Literature',
    'Technology',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _coverImage = image);
    }
  }

  Future<void> _pickBookFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'epub'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _bookFile = result.files.first);
    }
  }

  void _uploadBook() async {
    if (_titleController.text.isEmpty ||
        _selectedCategory == null ||
        _bookFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    // Simulate upload
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isUploading = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text('"${_titleController.text}" uploaded successfully!'),
            ],
          ),
          backgroundColor: ModernTheme.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Title
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: ModernTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.upload_file, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Upload New Book',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Cover Image Upload
            const Text(
              'Cover Image',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickCoverImage,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey[300]!,
                    width: 2,
                  ),
                ),
                child: _coverImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: kIsWeb
                            ? Image.network(_coverImage!.path,
                                fit: BoxFit.cover)
                            : Image.file(File(_coverImage!.path),
                                fit: BoxFit.cover),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate,
                              size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 8),
                          Text(
                            'Tap to add cover image',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // Book File Upload
            const Text(
              'Book File (PDF/EPUB) *',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickBookFile,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _bookFile != null
                      ? ModernTheme.primaryBlue.withAlpha(26)
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _bookFile != null
                        ? ModernTheme.primaryBlue
                        : Colors.grey[300]!,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _bookFile != null ? Icons.description : Icons.upload_file,
                      color: _bookFile != null
                          ? ModernTheme.primaryBlue
                          : Colors.grey[400],
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _bookFile?.name ?? 'Tap to select file',
                            style: TextStyle(
                              fontWeight: _bookFile != null
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: _bookFile != null
                                  ? ModernTheme.primaryBlue
                                  : Colors.grey[600],
                            ),
                          ),
                          if (_bookFile != null)
                            Text(
                              '${(_bookFile!.size / 1024 / 1024).toStringAsFixed(2)} MB',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_bookFile != null)
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _bookFile = null),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Book Title *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Author
            TextField(
              controller: _authorController,
              decoration: InputDecoration(
                labelText: 'Author',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Category
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: InputDecoration(
                labelText: 'Category *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: _categories
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (value) => setState(() => _selectedCategory = value),
            ),
            const SizedBox(height: 16),

            // Grade Levels
            const Text(
              'Grade Levels',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                12,
                (index) {
                  final grade = index + 1;
                  final isSelected = _selectedGrades.contains(grade);
                  return FilterChip(
                    label: Text('Grade $grade'),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedGrades.add(grade);
                        } else {
                          _selectedGrades.remove(grade);
                        }
                      });
                    },
                    selectedColor: ModernTheme.primaryBlue.withAlpha(51),
                    checkmarkColor: ModernTheme.primaryBlue,
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Description
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Upload Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isUploading ? null : _uploadBook,
                icon: _isUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.cloud_upload),
                label: Text(_isUploading ? 'Uploading...' : 'Upload Book'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ModernTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
