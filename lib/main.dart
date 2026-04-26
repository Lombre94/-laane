import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/language_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/user_provider.dart';
import 'screens/blocked_screen.dart';
import 'screens/class_selection_screen.dart';
import 'screens/subjects_screen.dart';
import 'services/notification_service.dart';
import 'models/class_level.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService().init();
  runApp(const LaaneApp());
}

class LaaneApp extends StatelessWidget {
  const LaaneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()..init()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
      ],
      child: MaterialApp(
        title: 'Laane',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4A3AFF),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        home: const _AppRouter(),
      ),
    );
  }
}

class _AppRouter extends StatefulWidget {
  const _AppRouter();

  @override
  State<_AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<_AppRouter> {
  @override
  void initState() {
    super.initState();
    // Listen to notification navigation events
    NotificationService().navigationStream.listen((payload) {
      if (!mounted) return;
      // Navigation from notification tap is handled here via the payload
      // The BlockedScreen / ClassSelectionScreen will be shown by _build based on state
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    // Blocked: force registration
    if (userProvider.isBlocked && !userProvider.isRegistered) {
      return const BlockedScreen();
    }

    // Class already selected: go straight to subjects
    final classId = userProvider.classId;
    if (classId != null) {
      final classLevel = ClassLevel.all.firstWhere(
        (c) => c.id == classId,
        orElse: () => ClassLevel.all.first,
      );
      return SubjectsScreen(classLevel: classLevel);
    }

    return const ClassSelectionScreen();
  }
}
