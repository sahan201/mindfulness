import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

// Import all the screens for navigation
import 'meditation_screen.dart';
import 'journal_screen.dart';
import 'sleep_screen.dart';
import 'tracks_screen.dart';
import 'settings_screen.dart';
import '../utils/fade_route.dart';


class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0; // Index for BottomNavigationBar

  // Animation controller for the main breathing circle
  late AnimationController _animationController;
  late Animation<double> _animation;

  // State for background customization
  Color _backgroundColor = const Color(0xFF004D40); // Default dark teal
  String? _backgroundImagePath;

  String _greeting = '';
  String _quote = '';
  final List<String> _quotes = [
    "The quieter you become, the more you are able to hear.",
    "Your calm mind is the ultimate weapon against your challenges.",
    "Peace comes from within. Do not seek it without.",
    "The goal of meditation isn't to control your thoughts, it's to stop letting them control you.",
    "Breathe, and let be."
  ];

  // We have removed the _pages variable from here.

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    _loadBackground();
    _setGreeting();
    _setRandomQuote();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  void _setupAnimation() {
    _animationController = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _animation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat(reverse: true);
  }

  Future<void> _loadBackground() async {
    final prefs = await SharedPreferences.getInstance();
    final colorValue = prefs.getInt('backgroundColor');
    final imagePath = prefs.getString('backgroundImagePath');
    setState(() {
      if (imagePath != null) {
        _backgroundImagePath = imagePath;
      } else if (colorValue != null) {
        _backgroundColor = Color(colorValue);
      }
    });
  }
  
  void _setGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) { _greeting = 'Good Morning'; } 
    else if (hour < 18) { _greeting = 'Good Afternoon'; } 
    else { _greeting = 'Good Evening'; }
  }

  void _setRandomQuote() {
    _quote = _quotes[Random().nextInt(_quotes.length)];
  }

  void _onItemTapped(int index) {
    HapticFeedback.lightImpact();
    if (index != _selectedIndex) {
      setState(() => _selectedIndex = index);
    }
  }

  void _navigateToSettings() async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
    if (result != null && mounted) {
      final prefs = await SharedPreferences.getInstance();
      if (result.containsKey('color') && result['color'] is Color) {
        await prefs.setInt('backgroundColor', (result['color'] as Color).value);
        await prefs.remove('backgroundImagePath');
      } else if (result.containsKey('imagePath') && result['imagePath'] is String) {
        await prefs.setString('backgroundImagePath', result['imagePath'] as String);
      }
      _loadBackground(); // Reload to apply changes
    }
  }

  // This is the main content for the "Home" tab (index 0)
  Widget _buildHomePageContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 60),
          // Header Section
          Text('$_greeting, ${widget.username}', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()), style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 40),
          
          // Motivational Quote Section
          Row(
            children: [
              Expanded(
                child: Text(
                  '"$_quote"',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white54),
                onPressed: () => setState(() => _setRandomQuote()),
              ),
            ],
          ),
          
          // Main Meditation Circle
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Navigator.of(context).push(FadeRoute(page: const MeditationScreen()));
                },
                child: ScaleTransition(
                  scale: _animation,
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF2E8B57), // Emerald Green
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2E8B57).withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        )
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        "Let's Meditate",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ++ THE FIX IS HERE ++
    // Initialize the pages list here as a local variable.
    final List<Widget> pages = [
      _buildHomePageContent(),
      const SleepScreen(),
      const TracksScreen(),
      const JournalScreen(),
    ];

    return Scaffold(
      extendBody: true, // Allows body to go behind the transparent nav bar
      appBar: AppBar(
        title: const Text(''), // Hide title, keep for actions
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: _navigateToSettings,
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: _backgroundImagePath == null ? _backgroundColor : null,
          image: _backgroundImagePath != null
              ? DecorationImage(
                  image: FileImage(File(_backgroundImagePath!)),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        // Use an IndexedStack to preserve the state of each page when switching tabs
        child: IndexedStack(
          index: _selectedIndex,
          children: pages, // Use the new local variable here
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: Colors.black.withOpacity(0.3),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.secondary,
        unselectedItemColor: Colors.white54,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.nights_stay_outlined), label: 'Sleep'),
          BottomNavigationBarItem(icon: Icon(Icons.library_music_outlined), label: 'Tracks'),
          BottomNavigationBarItem(icon: Icon(Icons.book_outlined), label: 'Journal'),
        ],
      ),
    );
  }
}

