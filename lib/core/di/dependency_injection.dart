import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/local/library_local_datasource.dart';
import '../../data/datasources/local/attendance_local_datasource.dart';
import '../../data/datasources/local/message_local_datasource.dart';
import '../../data/datasources/local/quiz_local_datasource.dart';

import '../../data/datasources/remote/library_remote_datasource.dart';
import '../../data/datasources/remote/attendance_remote_datasource.dart';
import '../../data/datasources/remote/message_remote_datasource.dart';
import '../../data/datasources/remote/quiz_remote_datasource.dart';

import '../../data/repositories/library_repository.dart';
import '../../data/repositories/attendance_repository.dart';
import '../../data/repositories/message_repository.dart';
import '../../data/repositories/quiz_repository.dart';

import '../../features/library/bloc/library_bloc.dart';
import '../../features/attendance/bloc/attendance_bloc.dart';
import '../../features/messages/bloc/message_bloc.dart';
import '../../features/quiz/bloc/quiz_bloc.dart';

import '../services/connectivity_service.dart';
import '../services/sync_service.dart';

/// Dependency injection container for the app
class DependencyInjection {
  static final DependencyInjection _instance = DependencyInjection._internal();
  factory DependencyInjection() => _instance;
  DependencyInjection._internal();

  // Hive boxes
  late Box _booksBox;
  late Box _attendanceBox;
  late Box _messagesBox;
  late Box _quizzesBox;
  late Box _questionsBox;
  late Box _attemptsBox;
  late Box _leaderboardBox;
  late Box _syncBox;

  // Local datasources
  late LibraryLocalDatasource libraryLocalDatasource;
  late AttendanceLocalDatasource attendanceLocalDatasource;
  late MessageLocalDatasource messageLocalDatasource;
  late QuizLocalDatasource quizLocalDatasource;

  // Remote datasources
  late LibraryRemoteDatasource libraryRemoteDatasource;
  late AttendanceRemoteDatasource attendanceRemoteDatasource;
  late MessageRemoteDatasource messageRemoteDatasource;
  late QuizRemoteDatasource quizRemoteDatasource;

  // Repositories
  late LibraryRepository libraryRepository;
  late AttendanceRepository attendanceRepository;
  late MessageRepository messageRepository;
  late QuizRepository quizRepository;

  // Services
  late SyncService syncService;

  /// Initialize all dependencies
  Future<void> initialize() async {
    // Initialize Hive
    await Hive.initFlutter();

    // Open Hive boxes
    _booksBox = await Hive.openBox('books');
    _attendanceBox = await Hive.openBox('attendance');
    _messagesBox = await Hive.openBox('messages');
    _quizzesBox = await Hive.openBox('quizzes');
    _questionsBox = await Hive.openBox('questions');
    _attemptsBox = await Hive.openBox('attempts');
    _leaderboardBox = await Hive.openBox('leaderboard');
    _syncBox = await Hive.openBox('sync');

    final supabaseClient = Supabase.instance.client;

    // Initialize local datasources
    libraryLocalDatasource = LibraryLocalDatasource();
    await libraryLocalDatasource.init();
    attendanceLocalDatasource = AttendanceLocalDatasource();
    await attendanceLocalDatasource.init();
    messageLocalDatasource = MessageLocalDatasource();
    await messageLocalDatasource.init();
    quizLocalDatasource = QuizLocalDatasource();
    await quizLocalDatasource.init();

    // Initialize remote datasources
    libraryRemoteDatasource = LibraryRemoteDatasource(supabaseClient);
    attendanceRemoteDatasource = AttendanceRemoteDatasource(supabaseClient);
    messageRemoteDatasource = MessageRemoteDatasource(supabaseClient);
    quizRemoteDatasource = QuizRemoteDatasource(supabaseClient);

    // Initialize repositories
    libraryRepository = LibraryRepository(
      localDatasource: libraryLocalDatasource,
      remoteDatasource: libraryRemoteDatasource,
    );

    attendanceRepository = AttendanceRepository(
      localDatasource: attendanceLocalDatasource,
      remoteDatasource: attendanceRemoteDatasource,
    );

    messageRepository = MessageRepository(
      localDatasource: messageLocalDatasource,
      remoteDatasource: messageRemoteDatasource,
    );

    quizRepository = QuizRepository(
      localDatasource: quizLocalDatasource,
      remoteDatasource: quizRemoteDatasource,
    );

    // Initialize sync service
    syncService = SyncService(
      connectivityService: ConnectivityService(),
      attendanceRepository: attendanceRepository,
      messageRepository: messageRepository,
      quizRepository: quizRepository,
      libraryRepository: libraryRepository,
    );

    await syncService.initialize();
  }

  /// Create BLoC providers for the app
  List<BlocProvider> createBlocProviders() {
    return [
      BlocProvider<LibraryBloc>(
        create: (_) => LibraryBloc(repository: libraryRepository),
      ),
      BlocProvider<AttendanceBloc>(
        create: (_) => AttendanceBloc(repository: attendanceRepository),
      ),
      BlocProvider<MessageBloc>(
        create: (_) => MessageBloc(repository: messageRepository),
      ),
      BlocProvider<QuizBloc>(
        create: (_) => QuizBloc(repository: quizRepository),
      ),
    ];
  }

  /// Dispose all resources
  Future<void> dispose() async {
    syncService.dispose();
    messageRepository.dispose();

    await _booksBox.close();
    await _attendanceBox.close();
    await _messagesBox.close();
    await _quizzesBox.close();
    await _questionsBox.close();
    await _attemptsBox.close();
    await _leaderboardBox.close();
    await _syncBox.close();
  }
}

/// Widget that provides all BLoC providers
class AppDependencies extends StatelessWidget {
  final Widget child;
  final DependencyInjection di;

  const AppDependencies({
    super.key,
    required this.child,
    required this.di,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: di.createBlocProviders(),
      child: child,
    );
  }
}
