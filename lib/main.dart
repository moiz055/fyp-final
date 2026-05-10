import 'Front-End/Main screens/HomeScreen.dart';
import 'Front-End/Main screens/InterviewPrepScreen.dart';
import 'Front-End/Main screens/RecentInterviewScreen.dart';
import 'Front-End/Main screens/ResourcesScreen.dart';
import 'Front-End/Main screens/ProfileScreen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';

import 'Front-End/Starting Screens/OnboardingScreen.dart';
import 'Front-End/Starting Screens/WelcomeScreen.dart';
import 'Front-End/Auth screens/LoginScreen.dart';
import 'Front-End/Auth screens/RegisterScreen.dart';
import 'auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  print('🔥 Starting Firebase initialization...');
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully!');
    print('📱 Firebase app name: ${Firebase.app().name}');
    print('🔧 Firebase options: ${Firebase.app().options.projectId}');
  } catch (e) {
    print('❌ Firebase initialization failed: $e');
  }
  
  final prefs = await SharedPreferences.getInstance();
  final bool seenOnboarding = prefs.getBool('seenOnboarding') ?? false;
  runApp(MyApp(seenOnboarding: seenOnboarding));
}
class MyApp extends StatelessWidget {
  final bool seenOnboarding;
  
  const MyApp({super.key, required this.seenOnboarding});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Interview Assistant',
      theme: AppTheme.getTheme(),
      home: seenOnboarding ? const AuthGate() : const OnboardingScreen(),
      routes: {
        '/welcome': (_) => const WelcomeScreen(), 
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const HomeScreen(),
        '/interview-prep': (_) => const InterviewPrepScreen(),
        '/recentInterview': (_) => const RecentInterviewScreen(),
        '/resources': (_) => const ResourcesScreen(),
        '/profile': (_) => const ProfileScreen(),
      },
    );
  }
}
