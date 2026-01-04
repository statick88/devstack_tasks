import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:devstack_tasks/firebase_options.dart';
import 'package:devstack_tasks/data/models/task_model.dart';
import 'package:devstack_tasks/injection_container.dart';
import 'package:devstack_tasks/presentation/blocs/task/task_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/pomodoro/pomodoro_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/project/project_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/auth/auth_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/auth/auth_event.dart';
import 'package:devstack_tasks/presentation/navigation/app_router.dart';
import 'package:devstack_tasks/presentation/common/theme/app_theme.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Initialize Hive
    await Hive.initFlutter();
    Hive.registerAdapter(TaskModelAdapter());
    debugPrint('Hive initialized successfully');

    try {
      // Check if Firebase is already initialized
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        debugPrint('Firebase initialized successfully');
      } else {
        debugPrint('Firebase already initialized');
      }

      // Clear local Firestore cache for clean testing
      await FirebaseFirestore.instance.clearPersistence();
      debugPrint('Local Firestore cache cleared');
    } catch (e) {
      if (!e.toString().contains('duplicate-app')) {
        debugPrint('Firebase initialization error: $e');
      } else {
        debugPrint('Firebase already initialized (hot reload)');
      }
    }

    await init();

    debugPrint('Starting MyApp...');
    runApp(const MyApp());
  } catch (e, stackTrace) {
    debugPrint('Error in main(): $e');
    debugPrint('Stack trace: $stackTrace');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TaskBloc>(
          create: (_) {
            debugPrint('Creating TaskBloc...');
            final bloc = sl<TaskBloc>();
            debugPrint('TaskBloc created successfully');
            return bloc;
          },
        ),
        BlocProvider<PomodoroBloc>(
          create: (_) => sl<PomodoroBloc>(),
        ),
        BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>()..add(const AuthCheckStatus()),
        ),
        BlocProvider<ProjectBloc>(
          create: (_) => sl<ProjectBloc>(),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'DevStack Tasks',
        theme: AppTheme.dark,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        routerConfig: appRouter,
      ),
    );
  }
}
