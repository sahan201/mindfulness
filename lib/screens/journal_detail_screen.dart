import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'journal_screen.dart'; // For JournalEntry and Mood
import 'journal_entry_screen.dart'; // To navigate to the editor

class JournalDetailScreen extends StatefulWidget {
  final JournalEntry entry;

  const JournalDetailScreen({super.key, required this.entry});

  @override
  State<JournalDetailScreen> createState() => _JournalDetailScreenState();
}

class _JournalDetailScreenState extends State<JournalDetailScreen> {
  late JournalEntry _currentEntry;

  @override
  void initState() {
    super.initState();
    _currentEntry = widget.entry;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat.yMMMd().format(_currentEntry.date)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push<JournalEntry>(
                context,
                MaterialPageRoute(
                  builder: (context) => JournalEntryScreen(entry: _currentEntry),
                ),
              );
              if (result != null) {
                setState(() {
                  _currentEntry = result;
                });
                // Pop with update action
                Navigator.pop(context, {'action': 'update', 'entry': result});
              }
            },
            tooltip: 'Edit Entry',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              // Show confirmation dialog
              final shouldDelete = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Entry'),
                  content: const Text('Are you sure you want to delete this journal entry? This action cannot be undone.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );

              if (shouldDelete == true && mounted) {
                Navigator.pop(context, {'action': 'delete'});
              }
            },
            tooltip: 'Delete Entry',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _currentEntry.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                if (_currentEntry.isFavorite)
                  const Icon(Icons.star, color: Colors.amber, size: 28),
              ],
            ),
            const SizedBox(height: 16),
            Chip(
              avatar: Text(_currentEntry.mood.emoji, style: const TextStyle(fontSize: 16)),
              label: Text(_currentEntry.mood.name),
              backgroundColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
            ),
            const SizedBox(height: 24),
            Text(
              _currentEntry.text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 32),
            if (_currentEntry.tags.isNotEmpty)
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: _currentEntry.tags
                    .map((tag) => Chip(label: Text(tag)))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}
