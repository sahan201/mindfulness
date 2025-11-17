import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'journal_entry_screen.dart';
import 'journal_detail_screen.dart'; // New detail screen import

part 'journal_screen.g.dart';

// An enum for the different mood types
@HiveType(typeId: 1)
enum Mood {
  @HiveField(0)
  calm,
  @HiveField(1)
  energized,
  @HiveField(2)
  anxious,
  @HiveField(3)
  sleepy
}

// Extension to get the emoji for a mood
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

// Updated model to hold all the new data
@HiveType(typeId: 0)
class JournalEntry extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String text;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  Mood mood;

  @HiveField(4)
  List<String> tags;

  @HiveField(5)
  bool isFavorite;

  JournalEntry({
    this.title = 'Untitled Entry',
    required this.text,
    required this.date,
    this.mood = Mood.calm,
    List<String>? tags,
    this.isFavorite = false,
  }) : tags = tags ?? [];
}

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  List<JournalEntry> _entries = [];
  List<JournalEntry> _filteredEntries = [];
  String _searchQuery = '';
  late Box<JournalEntry> _journalBox;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    _journalBox = await Hive.openBox<JournalEntry>('journal_entries');

    // If box is empty, add sample entries
    if (_journalBox.isEmpty) {
      final sampleEntries = [
        JournalEntry(
          title: "Post-Rain Session",
          text: "Felt very calm today after the 10-minute session. The rain sounds helped a lot.",
          date: DateTime.now().subtract(const Duration(days: 1)),
          mood: Mood.calm,
          tags: ['rain', 'focus'],
          isFavorite: true,
        ),
        JournalEntry(
          text: "My mind was a bit scattered, but I managed to focus towards the end. Progress!",
          date: DateTime.now().subtract(const Duration(days: 3)),
          mood: Mood.anxious,
          tags: ['work', 'stress'],
        ),
      ];

      for (var entry in sampleEntries) {
        await _journalBox.add(entry);
      }
    }

    setState(() {
      _entries = _journalBox.values.toList();
      _filteredEntries = _entries;
    });
  }

  void _filterEntries(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      if (_searchQuery.isEmpty) {
        _filteredEntries = _entries;
      } else {
        _filteredEntries = _entries.where((entry) {
          return entry.title.toLowerCase().contains(_searchQuery) ||
                 entry.text.toLowerCase().contains(_searchQuery) ||
                 entry.tags.any((tag) => tag.toLowerCase().contains(_searchQuery));
        }).toList();
      }
    });
  }

  // This function now handles navigation to the entry editor for both new and existing entries
  Future<void> _manageEntry(JournalEntry? entry) async {
    final result = await Navigator.push<JournalEntry>(
      context,
      MaterialPageRoute(builder: (context) => JournalEntryScreen(entry: entry)),
    );

    if (result != null) {
      if (entry != null) {
        // Update existing entry
        await entry.save();
        setState(() {
          _entries = _journalBox.values.toList();
          _filterEntries(_searchQuery);
        });
      } else {
        // Add new entry
        await _journalBox.add(result);
        setState(() {
          _entries = _journalBox.values.toList();
          _filterEntries(_searchQuery);
        });
      }
    }
  }

  Future<void> _deleteEntry(JournalEntry entry) async {
    await entry.delete();
    setState(() {
      _entries = _journalBox.values.toList();
      _filterEntries(_searchQuery);
    });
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
          // Search and Filter
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: _filterEntries,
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
            child: _filteredEntries.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.book_outlined, size: 80, color: Colors.white38),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty
                            ? 'No journal entries yet.\nTap + to create your first entry!'
                            : 'No entries found.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white54, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredEntries.length,
                    itemBuilder: (context, index) {
                      final entry = _filteredEntries[index];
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
                            // Navigate to detail view and wait for a potential update or delete
                            final result = await Navigator.push<Map<String, dynamic>>(
                              context,
                              MaterialPageRoute(
                                builder: (context) => JournalDetailScreen(entry: entry),
                              ),
                            );

                            // Handle the result
                            if (result != null) {
                              if (result['action'] == 'delete') {
                                await _deleteEntry(entry);
                              } else if (result['action'] == 'update') {
                                setState(() {
                                  _entries = _journalBox.values.toList();
                                  _filterEntries(_searchQuery);
                                });
                              }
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
