import 'package:flutter/material.dart';

class SleepScreen extends StatelessWidget {
  const SleepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample data for sleep sessions
    final List<Map<String, String>> sleepSessions = [
      {
        'title': 'Deep Ocean Slumber',
        'category': 'Soundscape',
        'duration': '45 min',
        'icon': '🌊',
      },
      {
        'title': 'Enchanted Forest Path',
        'category': 'Sleep Story',
        'duration': '25 min',
        'icon': '🌲',
      },
      {
        'title': 'Rainy Night Reading',
        'category': 'Soundscape',
        'duration': '60 min',
        'icon': '🌧️',
      },
      {
        'title': 'The Starlight Voyage',
        'category': 'Sleep Story',
        'duration': '30 min',
        'icon': '✨',
      },
      {
        'title': 'Cozy Campfire Crackle',
        'category': 'Soundscape',
        'duration': '50 min',
        'icon': '🔥',
      },
    ];

    return Scaffold(
      // Use a transparent background to show the home screen's background
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            centerTitle: true,
            expandedHeight: 150.0,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text(
                'Good Night',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                    ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final session = sleepSessions[index];
                  return _buildSleepSessionCard(context, session);
                },
                childCount: sleepSessions.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepSessionCard(BuildContext context, Map<String, String> session) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      color: Colors.black.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      elevation: 0,
      child: InkWell(
        onTap: () {
          // TODO: Implement navigation to a player for this session
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Playing ${session['title']}...'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        borderRadius: BorderRadius.circular(15.0),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Text(
                session['icon']!,
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session['title']!,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session['category']!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Text(
                session['duration']!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

