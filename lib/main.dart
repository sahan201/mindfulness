import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/journal_screen.dart';

// main function now needs to be async to check for login status before running the app
void main() async {
  // This is required to ensure that plugin services are initialized before runApp()
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(JournalEntryAdapter());
  Hive.registerAdapter(MoodAdapter());

  // Check if a username is already saved
  final prefs = await SharedPreferences.getInstance();
  final String? username = prefs.getString('username');

  runApp(MeditationApp(username: username));
}

class MeditationApp extends StatelessWidget {
  final String? username;

  const MeditationApp({super.key, this.username});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Relax & Meditate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        // Define a base teal color
        primaryColor: const Color(0xFF008080), 
        scaffoldBackgroundColor: const Color(0xFF004D40), // Dark Teal background
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF008080),
          secondary: Color(0xFF4DB6AC), // A lighter teal for accents
        ),
        textTheme: const TextTheme(
          displaySmall: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28.0),
          headlineMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24.0),
          bodyLarge: TextStyle(color: Colors.white70, fontSize: 16.0, height: 1.5),
          bodyMedium: TextStyle(color: Colors.white54, fontSize: 14.0),
          displayMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          headlineSmall: TextStyle(color: Colors.white)
        ),
      ),
      // If a username exists, go to HomeScreen, otherwise go to LoginScreen
      home: username != null && username!.isNotEmpty
          ? HomeScreen(username: username!)
          : const LoginScreen(),
    );
  }
}

