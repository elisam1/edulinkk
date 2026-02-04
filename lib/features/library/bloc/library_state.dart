import 'package:equatable/equatable.dart';
import '../../../data/models/book_model.dart';
import 'library_event.dart';

/// States for LibraryBloc
abstract class LibraryState extends Equatable {
  const LibraryState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class LibraryInitial extends LibraryState {
  const LibraryInitial();
}

/// Loading state
class LibraryLoading extends LibraryState {
  const LibraryLoading();
}

/// Loaded state with books
class LibraryLoaded extends LibraryState {
  final List<BookModel> books;
  final List<BookModel> filteredBooks;
  final List<String> categories;
  final String? selectedCategory;
  final BookModel? selectedBook;
  final LibraryFilter currentFilter;
  final String? searchQuery;
  final bool isSearching;
  final bool isOffline;

  const LibraryLoaded({
    required this.books,
    required this.filteredBooks,
    this.categories = const [],
    this.selectedCategory,
    this.selectedBook,
    this.currentFilter = LibraryFilter.all,
    this.searchQuery,
    this.isSearching = false,
    this.isOffline = false,
  });

  int get totalBooks => books.length;
  int get digitalBooks => books.where((b) => b.isDigital).length;
  int get downloadedBooks => books.where((b) => b.isDownloaded).length;

  LibraryLoaded copyWith({
    List<BookModel>? books,
    List<BookModel>? filteredBooks,
    List<String>? categories,
    String? selectedCategory,
    BookModel? selectedBook,
    LibraryFilter? currentFilter,
    String? searchQuery,
    bool? isSearching,
    bool? isOffline,
    bool clearSelectedBook = false,
    bool clearSearchQuery = false,
    bool clearSelectedCategory = false,
  }) {
    return LibraryLoaded(
      books: books ?? this.books,
      filteredBooks: filteredBooks ?? this.filteredBooks,
      categories: categories ?? this.categories,
      selectedCategory: clearSelectedCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      selectedBook:
          clearSelectedBook ? null : (selectedBook ?? this.selectedBook),
      currentFilter: currentFilter ?? this.currentFilter,
      searchQuery: clearSearchQuery ? null : (searchQuery ?? this.searchQuery),
      isSearching: isSearching ?? this.isSearching,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [
        books,
        filteredBooks,
        categories,
        selectedCategory,
        selectedBook,
        currentFilter,
        searchQuery,
        isSearching,
        isOffline,
      ];
}

/// Downloading a book
class BookDownloading extends LibraryState {
  final LibraryLoaded previousState;
  final String bookId;
  final double progress;

  const BookDownloading({
    required this.previousState,
    required this.bookId,
    this.progress = 0,
  });

  @override
  List<Object?> get props => [previousState, bookId, progress];
}

/// Error state
class LibraryError extends LibraryState {
  final String message;
  final LibraryLoaded? previousState;

  const LibraryError(this.message, {this.previousState});

  @override
  List<Object?> get props => [message, previousState];
}
