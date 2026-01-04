import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart'
    show InternetConnectionChecker;

import 'package:devstack_tasks/data/local/hive_service.dart';
import 'package:devstack_tasks/data/datasources/firebase_task_datasource.dart';
import 'package:devstack_tasks/data/datasources/local_task_datasource.dart';
import 'package:devstack_tasks/data/datasources/firebase_pomodoro_datasource.dart';
import 'package:devstack_tasks/data/datasources/firebase_auth_datasource.dart';
import 'package:devstack_tasks/data/datasources/firebase_project_datasource.dart';
import 'package:devstack_tasks/data/datasources/firebase_sprint_datasource.dart';
import 'package:devstack_tasks/data/datasources/firebase_user_points_datasource.dart';
import 'package:devstack_tasks/data/repositories/local_first_task_repository_impl.dart';
import 'package:devstack_tasks/data/repositories/pomodoro_repository_impl.dart';
import 'package:devstack_tasks/data/repositories/auth_repository_impl.dart';
import 'package:devstack_tasks/data/repositories/project_repository_impl.dart';
import 'package:devstack_tasks/data/repositories/user_points_repository_impl.dart';
import 'package:devstack_tasks/data/sync/offline_sync_manager.dart';
import 'package:devstack_tasks/core/network/network_info.dart';
import 'package:devstack_tasks/domain/repositories/task_repository.dart';
import 'package:devstack_tasks/domain/repositories/pomodoro_repository.dart';
import 'package:devstack_tasks/domain/repositories/auth_repository.dart';
import 'package:devstack_tasks/domain/repositories/project_repository.dart';
import 'package:devstack_tasks/domain/repositories/user_points_repository.dart';
import 'package:devstack_tasks/presentation/blocs/task/task_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/pomodoro/pomodoro_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/auth/auth_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/project/project_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  await HiveService.init();

  // External dependencies
  sl.registerLazySingleton<firebase_auth.FirebaseAuth>(
    () => firebase_auth.FirebaseAuth.instance,
  );

  sl.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  if (!kIsWeb) {
    sl.registerLazySingleton<InternetConnectionChecker>(
      () => InternetConnectionChecker(),
    );
  }

  // Core
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(kIsWeb ? null : sl<InternetConnectionChecker>()),
  );

  // Data sources
  sl.registerLazySingleton<FirebaseAuthDataSource>(
    () => FirebaseAuthDataSource(sl(), sl()),
  );

  sl.registerLazySingleton<FirebaseTaskDataSource>(
    () => FirebaseTaskDataSource(sl()),
  );

  sl.registerLazySingleton<LocalTaskDataSource>(
    () => LocalTaskDataSource(),
  );

  sl.registerLazySingleton<FirebasePomodoroDataSource>(
    () => FirebasePomodoroDataSource(sl()),
  );

  sl.registerLazySingleton<FirebaseProjectDataSource>(
    () => FirebaseProjectDataSource(sl()),
  );

  sl.registerLazySingleton<FirebaseSprintDataSource>(
    () => FirebaseSprintDataSource(sl()),
  );

  sl.registerLazySingleton<FirebaseUserPointsDataSource>(
    () => FirebaseUserPointsDataSource(sl()),
  );

  // Repositories
  sl.registerLazySingleton<TaskRepository>(
    () => LocalFirstTaskRepositoryImpl(sl(), sl(), sl()),
  );

  sl.registerLazySingleton<PomodoroRepository>(
    () => PomodoroRepositoryImpl(sl(), sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );

  sl.registerLazySingleton<ProjectRepository>(
    () => ProjectRepositoryImpl(sl()),
  );

  sl.registerLazySingleton<UserPointsRepository>(
    () => UserPointsRepositoryImpl(sl()),
  );

  // Sync Manager
  sl.registerLazySingleton<OfflineSyncManager>(
    () => OfflineSyncManager(sl()),
  );

  // BLoCs
  sl.registerFactory<TaskBloc>(
    () => TaskBloc(sl(), kIsWeb ? null : sl()),
  );

  sl.registerFactory<PomodoroBloc>(
    () => PomodoroBloc(sl()),
  );

  sl.registerFactory<AuthBloc>(
    () => AuthBloc(sl()),
  );

  sl.registerFactory<ProjectBloc>(
    () => ProjectBloc(sl()),
  );
}

void dispose() {
  sl.reset();
}
