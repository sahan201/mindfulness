import 'package:flutter/material.dart';
import 'journal_entry_screen.dart';
import 'journal_detail_screen.dart';

/// Enum representing different mood types for journal entries
enum Mood { calm, energized, anxious, sleepy }

/// Extension to provide emoji representations for each mood type
extension MoodEmoji on Mood {
  String get emoji {
    switch (this) {
      case Mood.calm:
        return '😌';
      case Mood.energized:
        return '⚡️';
      case Mood.anxious:
        return '😟';
      case Mood.sleepy:
        return '😴';
    }
  }
}

/// Model representing a journal entry with all associated metadata
class JournalEntry {
  /// Title of the journal entry
  String title;

  /// Main content/text of the entry
  String text;

  /// Date and time when the entry was created
  final DateTime date;

  /// Current mood associated with this entry
  Mood mood;

  /// List of tags for categorization and search
  List<String> tags;

  /// Whether this entry is marked as favorite
  bool isFavorite;

  JournalEntry({
    this.title = 'Untitled Entry',
    required this.text,
    required this.date,
    this.mood = Mood.calm,
    this.tags = const [],
    this.isFavorite = false,
  });
}

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  // Updated dummy data with the new model
  final List<JournalEntry> _entries = [
    JournalEntry(
      title: "Post-Rain Session",
      text:
          "Felt very calm today after the 10-minute session. The rain sounds helped a lot.",
      date: DateTime.now().subtract(const Duration(days: 1)),
      mood: Mood.calm,
      tags: ['rain', 'focus'],
      isFavorite: true,
    ),
    JournalEntry(
      text:
          "My mind was a bit scattered, but I managed to focus towards the end. Progress!",
      date: DateTime.now().subtract(const Duration(days: 3)),
      mood: Mood.anxious,
      tags: ['work', 'stress'],
    ),
  ];

  /// Handles navigation to the entry editor for both new and existing entries.
  /// Updates or adds the entry to the list based on the result.
  void _manageEntry(JournalEntry? entry) async {
    if (!mounted) return;

    final result = await Navigator.push<JournalEntry>(
      context,
      MaterialPageRoute(builder: (context) => JournalEntryScreen(entry: entry)),
    );

    if (result != null && mounted) {
      setState(() {
        if (entry != null) {
          // Find the original entry and update it
          final index = _entries.indexWhere((e) => e.date == entry.date);
          if (index != -1) {
            _entries[index] = result;
          }
        } else {
          // Add a new entry
          _entries.insert(0, result);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Journal'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Placeholder for Search and Filter
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search entries...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.withOpacity(0.1),
              ),
            ),
          ),
          Expanded(
            child: _entries.isEmpty
                ? Center(/* ... existing empty state code ... */)
                : ListView.builder(
                    itemCount: _entries.length,
                    itemBuilder: (context, index) {
                      final entry = _entries[index];
                      return Card(
                        color: Colors.grey.withOpacity(0.1),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        child: ListTile(
                          leading: Text(
                            entry.mood.emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                          title: Text(entry.title),
                          subtitle: Text(
                            entry.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: entry.isFavorite
                              ? const Icon(Icons.star, color: Colors.amber)
                              : null,
                          onTap: () async {
                            // Navigate to detail view and wait for a potential update
                            final updatedEntry =
                                await Navigator.push<JournalEntry>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        JournalDetailScreen(entry: entry),
                                  ),
                                );
                            // If the entry was updated on the detail screen, refresh the state
                            if (updatedEntry != null && mounted) {
                              setState(() {
                                _entries[index] = updatedEntry;
                              });
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _manageEntry(null), // Pass null for a new entry
        backgroundColor: Theme.of(context).colorScheme.secondary,
        child: const Icon(Icons.add, color: Color(0xFF0A0E21)),
      ),
    );
  }
}
