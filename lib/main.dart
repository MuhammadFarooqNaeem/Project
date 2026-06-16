import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'screens/auth/role_selection_screen.dart';
import 'providers/stock_provider.dart';
import 'providers/payment_provider.dart';
import 'providers/recommendation_provider.dart';
import 'providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 1. Initialize Firebase using the multi-platform configuration file.
    // This is now fully secure and correct for all 5 platforms!
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 2. Enable offline persistence for Firestore
    // This is vital for the seller to operate even with flaky or no internet.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      // Note: cacheSizeBytes is deprecated, using persistenceEnabled is sufficient.
    );

    // 3. Sign in anonymously for Firestore access
    try {
      final userCredential = await FirebaseAuth.instance.signInAnonymously();
      print('Anonymous authentication successful');
      print('User ID: ${userCredential.user?.uid}');
      print('Current user: ${FirebaseAuth.instance.currentUser?.uid}');
    } catch (e) {
      print('Anonymous authentication failed: $e');
      print('Continuing without authentication - app will run in limited mode');
    }

    print('Firebase initialized successfully');
  } catch (e) {
    // If Firebase fails, continue anyway (for UI testing)
    print('Firebase initialization failed: $e');
    print('App will run in demo mode without Firebase');
    print(
        'Note: Firebase features will not work until proper configuration is added');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StockProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => RecommendationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'AR-MOBILE',
            theme: ThemeData(
              primarySwatch: Colors.blue,
              useMaterial3: true,
              brightness: Brightness.light,
            ),
            darkTheme: ThemeData(
              primarySwatch: Colors.blue,
              useMaterial3: true,
              brightness: Brightness.dark,
            ),
            themeMode: themeProvider.themeMode,
            home: const RoleSelectionScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
