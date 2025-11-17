import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

/// Main entry point for the Mindfulness & Meditation app.
/// Initializes the app and checks for existing user login.
void main() async {
  // Ensure Flutter binding is initialized before accessing platform channels
  WidgetsFlutterBinding.ensureInitialized();

  // Check if a username is already saved from previous session
  final prefs = await SharedPreferences.getInstance();
  final String? username = prefs.getString('username');

  runApp(MeditationApp(username: username));
}

/// Root widget of the application.
/// Configures the app theme and determines initial route based on login status.
class MeditationApp extends StatelessWidget {
  /// Username from previous session, null if user hasn't logged in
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

