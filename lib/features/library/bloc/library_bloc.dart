import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/library_repository.dart';
import '../../../data/models/book_model.dart';
import '../../../core/services/connectivity_service.dart';
import 'library_event.dart';
import 'library_state.dart';

/// BLoC for managing library state
class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  final LibraryRepository _repository;
  StreamSubscription<bool>? _connectivitySubscription;

  LibraryBloc({required LibraryRepository repository})
      : _repository = repository,
        super(const LibraryInitial()) {
    on<LoadBooks>(_onLoadBooks);
    on<LoadBooksByCategory>(_onLoadBooksByCategory);
    on<LoadBooksByGradeLevel>(_onLoadBooksByGradeLevel);
    on<LoadDigitalBooks>(_onLoadDigitalBooks);
    on<LoadDownloadedBooks>(_onLoadDownloadedBooks);
    on<SearchBooks>(_onSearchBooks);
    on<ClearSearch>(_onClearSearch);
    on<LoadCategories>(_onLoadCategories);
    on<SelectBook>(_onSelectBook);
    on<DownloadBook>(_onDownloadBook);
    on<RemoveDownload>(_onRemoveDownload);
    on<SyncLibrary>(_onSyncLibrary);
    on<ChangeFilter>(_onChangeFilter);

    // Listen for connectivity changes
    _connectivitySubscription =
        ConnectivityService.onlineStream.listen((isOnline) {
      if (isOnline && state is LibraryLoaded) {
        add(const SyncLibrary());
      }
    });
  }

  Future<void> _onLoadBooks(LoadBooks event, Emitter<LibraryState> emit) async {
    emit(const LibraryLoading());

    try {
      final books =
          await _repository.getAllBooks(forceRefresh: event.forceRefresh);
      final categories = await _repository.getCategories();

      emit(LibraryLoaded(
        books: books,
        filteredBooks: books,
        categories: categories,
        isOffline: !ConnectivityService.isOnline,
      ));
    } catch (e) {
      emit(LibraryError('Failed to load books: $e'));
    }
  }

  Future<void> _onLoadBooksByCategory(
      LoadBooksByCategory event, Emitter<LibraryState> emit) async {
    final currentState = state;
    if (currentState is! LibraryLoaded) {
      emit(const LibraryLoading());
    }

    try {
      final books = await _repository.getBooksByCategory(event.category);

      if (currentState is LibraryLoaded) {
        emit(currentState.copyWith(
          filteredBooks: books,
          selectedCategory: event.category,
        ));
      } else {
        final categories = await _repository.getCategories();
        emit(LibraryLoaded(
          books: books,
          filteredBooks: books,
          categories: categories,
          selectedCategory: event.category,
        ));
      }
    } catch (e) {
      emit(LibraryError('Failed to load books: $e',
          previousState: currentState is LibraryLoaded ? currentState : null));
    }
  }

  Future<void> _onLoadBooksByGradeLevel(
      LoadBooksByGradeLevel event, Emitter<LibraryState> emit) async {
    final currentState = state;

    try {
      final books = await _repository.getBooksByGradeLevel(event.gradeLevel);

      if (currentState is LibraryLoaded) {
        emit(currentState.copyWith(filteredBooks: books));
      } else {
        emit(LibraryLoaded(
          books: books,
          filteredBooks: books,
        ));
      }
    } catch (e) {
      emit(LibraryError('Failed to load books: $e'));
    }
  }

  Future<void> _onLoadDigitalBooks(
      LoadDigitalBooks event, Emitter<LibraryState> emit) async {
    final currentState = state;

    try {
      final books = await _repository.getDigitalBooks();

      if (currentState is LibraryLoaded) {
        emit(currentState.copyWith(
          filteredBooks: books,
          currentFilter: LibraryFilter.digital,
        ));
      } else {
        emit(LibraryLoaded(
          books: books,
          filteredBooks: books,
          currentFilter: LibraryFilter.digital,
        ));
      }
    } catch (e) {
      emit(LibraryError('Failed to load digital books: $e'));
    }
  }

  Future<void> _onLoadDownloadedBooks(
      LoadDownloadedBooks event, Emitter<LibraryState> emit) async {
    final currentState = state;

    try {
      final books = await _repository.getDownloadedBooks();

      if (currentState is LibraryLoaded) {
        emit(currentState.copyWith(
          filteredBooks: books,
          currentFilter: LibraryFilter.downloaded,
        ));
      } else {
        emit(LibraryLoaded(
          books: books,
          filteredBooks: books,
          currentFilter: LibraryFilter.downloaded,
        ));
      }
    } catch (e) {
      emit(LibraryError('Failed to load downloaded books: $e'));
    }
  }

  Future<void> _onSearchBooks(
      SearchBooks event, Emitter<LibraryState> emit) async {
    final currentState = state;
    if (currentState is! LibraryLoaded) return;

    emit(currentState.copyWith(isSearching: true, searchQuery: event.query));

    try {
      final books = await _repository.searchBooks(event.query);
      emit(currentState.copyWith(
        filteredBooks: books,
        isSearching: false,
        searchQuery: event.query,
      ));
    } catch (e) {
      emit(currentState.copyWith(isSearching: false));
    }
  }

  void _onClearSearch(ClearSearch event, Emitter<LibraryState> emit) {
    final currentState = state;
    if (currentState is LibraryLoaded) {
      emit(currentState.copyWith(
        filteredBooks: currentState.books,
        clearSearchQuery: true,
        isSearching: false,
      ));
    }
  }

  Future<void> _onLoadCategories(
      LoadCategories event, Emitter<LibraryState> emit) async {
    final currentState = state;

    try {
      final categories = await _repository.getCategories();

      if (currentState is LibraryLoaded) {
        emit(currentState.copyWith(categories: categories));
      }
    } catch (e) {
      // Silently fail
    }
  }

  void _onSelectBook(SelectBook event, Emitter<LibraryState> emit) {
    final currentState = state;
    if (currentState is LibraryLoaded) {
      emit(currentState.copyWith(selectedBook: event.book));
    }
  }

  Future<void> _onDownloadBook(
      DownloadBook event, Emitter<LibraryState> emit) async {
    final currentState = state;
    if (currentState is! LibraryLoaded) return;

    emit(BookDownloading(
      previousState: currentState,
      bookId: event.book.id,
    ));

    try {
      // TODO: Implement actual download logic
      // For now, just mark as downloaded
      await Future.delayed(const Duration(seconds: 2)); // Simulate download
      await _repository.markAsDownloaded(
          event.book.id, '/local/path/${event.book.id}');

      // Reload books to reflect the change
      final books = await _repository.getAllBooks();
      emit(currentState.copyWith(
        books: books,
        filteredBooks: _filterBooks(books, currentState.currentFilter),
      ));
    } catch (e) {
      emit(LibraryError('Failed to download book: $e',
          previousState: currentState));
    }
  }

  Future<void> _onRemoveDownload(
      RemoveDownload event, Emitter<LibraryState> emit) async {
    final currentState = state;
    if (currentState is! LibraryLoaded) return;

    try {
      await _repository.removeDownload(event.bookId);

      // Reload books
      final books = await _repository.getAllBooks();
      emit(currentState.copyWith(
        books: books,
        filteredBooks: _filterBooks(books, currentState.currentFilter),
      ));
    } catch (e) {
      emit(LibraryError('Failed to remove download: $e',
          previousState: currentState));
    }
  }

  Future<void> _onSyncLibrary(
      SyncLibrary event, Emitter<LibraryState> emit) async {
    final currentState = state;

    try {
      await _repository.syncFromServer();

      // Reload books
      final books = await _repository.getAllBooks();
      final categories = await _repository.getCategories();

      if (currentState is LibraryLoaded) {
        emit(currentState.copyWith(
          books: books,
          filteredBooks: _filterBooks(books, currentState.currentFilter),
          categories: categories,
          isOffline: false,
        ));
      } else {
        emit(LibraryLoaded(
          books: books,
          filteredBooks: books,
          categories: categories,
          isOffline: false,
        ));
      }
    } catch (e) {
      // Silently fail sync
    }
  }

  void _onChangeFilter(ChangeFilter event, Emitter<LibraryState> emit) {
    final currentState = state;
    if (currentState is! LibraryLoaded) return;

    final filteredBooks = _filterBooks(currentState.books, event.filter);
    emit(currentState.copyWith(
      filteredBooks: filteredBooks,
      currentFilter: event.filter,
    ));
  }

  List<BookModel> _filterBooks(List<BookModel> books, LibraryFilter filter) {
    switch (filter) {
      case LibraryFilter.all:
        return books;
      case LibraryFilter.digital:
        return books.where((b) => b.isDigital).toList();
      case LibraryFilter.downloaded:
        return books.where((b) => b.isDownloaded).toList();
      case LibraryFilter.favorites:
        // TODO: Implement favorites
        return books;
    }
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }
}
