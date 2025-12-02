import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // CRITICAL: For Firebase.initializeApp()
import 'package:provider/provider.dart'; // CRITICAL: For ChangeNotifierProvider

// 1. Import the manually configured options file
import 'firebase_options.dart';
// 2. Import screens and services
import 'screens/welcome_screen.dart';
import 'services/firebase_service.dart';

// --- 1. Main Function: Initialize Firebase ---
void main() async {
  // CRITICAL: Must be called before any Firebase initialization
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase using the manually created options
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("Firebase initialized successfully for project: life-line-e6db2");
  } catch (e) {
    print(
        "FATAL ERROR: Failed to initialize Firebase. Check firebase_options.dart. Error: $e");
    // Handle the initialization error (e.g., show an error screen)
  }

  // 2. Wrap the app with the FirebaseService provider for state management
  runApp(
    ChangeNotifierProvider(
      create: (context) => FirebaseService(),
      child: const LifeLineApp(),
    ),
  );
}

// --- 2. Main App Widget ---
class LifeLineApp extends StatelessWidget {
  const LifeLineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LifeLine App (SDG 3)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Use a consistent red theme based on your design
        primarySwatch: Colors.red,
        fontFamily: 'Inter',
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: Colors.white,
      ),
      // FIX: Removed 'const' to resolve 'Not a constant expression' error.
      home: WelcomeScreen(),
    );
  }
}
