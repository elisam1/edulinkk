import 'package:equatable/equatable.dart';
import '../../../data/models/book_model.dart';

/// Events for LibraryBloc
abstract class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object?> get props => [];
}

/// Load all books
class LoadBooks extends LibraryEvent {
  final bool forceRefresh;

  const LoadBooks({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

/// Load books by category
class LoadBooksByCategory extends LibraryEvent {
  final String category;

  const LoadBooksByCategory(this.category);

  @override
  List<Object?> get props => [category];
}

/// Load books by grade level
class LoadBooksByGradeLevel extends LibraryEvent {
  final int gradeLevel;

  const LoadBooksByGradeLevel(this.gradeLevel);

  @override
  List<Object?> get props => [gradeLevel];
}

/// Load digital books
class LoadDigitalBooks extends LibraryEvent {
  const LoadDigitalBooks();
}

/// Load downloaded books
class LoadDownloadedBooks extends LibraryEvent {
  const LoadDownloadedBooks();
}

/// Search books
class SearchBooks extends LibraryEvent {
  final String query;

  const SearchBooks(this.query);

  @override
  List<Object?> get props => [query];
}

/// Clear search
class ClearSearch extends LibraryEvent {
  const ClearSearch();
}

/// Load categories
class LoadCategories extends LibraryEvent {
  const LoadCategories();
}

/// Select a book
class SelectBook extends LibraryEvent {
  final BookModel book;

  const SelectBook(this.book);

  @override
  List<Object?> get props => [book];
}

/// Download a book
class DownloadBook extends LibraryEvent {
  final BookModel book;

  const DownloadBook(this.book);

  @override
  List<Object?> get props => [book];
}

/// Remove downloaded book
class RemoveDownload extends LibraryEvent {
  final String bookId;

  const RemoveDownload(this.bookId);

  @override
  List<Object?> get props => [bookId];
}

/// Sync library
class SyncLibrary extends LibraryEvent {
  const SyncLibrary();
}

/// Change filter
class ChangeFilter extends LibraryEvent {
  final LibraryFilter filter;

  const ChangeFilter(this.filter);

  @override
  List<Object?> get props => [filter];
}

/// Library filter options
enum LibraryFilter {
  all,
  digital,
  downloaded,
  favorites,
}
