import 'package:flutter/material.dart';
import 'journal_screen.dart'; // Import for JournalEntry and Mood

class JournalEntryScreen extends StatefulWidget {
  final JournalEntry? entry;

  const JournalEntryScreen({super.key, this.entry});

  @override
  State<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends State<JournalEntryScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _textController;
  late final TextEditingController _tagsController;
  late Mood _selectedMood;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _titleController = TextEditingController(text: entry?.title);
    _textController = TextEditingController(text: entry?.text);
    _tagsController = TextEditingController(text: entry?.tags.join(', '));
    _selectedMood = entry?.mood ?? Mood.calm;
    _isFavorite = entry?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _saveEntry() {
    if (_textController.text.isEmpty) return;

    final newEntry = JournalEntry(
      title: _titleController.text.isNotEmpty
          ? _titleController.text
          : 'Untitled Entry',
      text: _textController.text,
      date:
          widget.entry?.date ?? DateTime.now(), // Keep original date if editing
      mood: _selectedMood,
      tags: _tagsController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      isFavorite: _isFavorite,
    );
    Navigator.pop(context, newEntry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'New Entry' : 'Edit Entry'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveEntry,
            tooltip: 'Save',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Field
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // Mood Selector
            Text('Mood', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              children: Mood.values.map((mood) {
                return ChoiceChip(
                  label: Text('${mood.emoji} ${mood.name}'),
                  selected: _selectedMood == mood,
                  onSelected: (isSelected) {
                    if (isSelected) {
                      setState(() {
                        _selectedMood = mood;
                      });
                    }
                  },
                  selectedColor: Theme.of(
                    context,
                  ).colorScheme.secondary.withOpacity(0.7),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Main Text Field
            TextField(
              controller: _textController,
              maxLines: 10,
              decoration: const InputDecoration(
                hintText: 'Write about your experience...',
                labelText: 'Note',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Tags Field
            TextField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags (comma-separated)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Favorite Toggle
            SwitchListTile(
              title: const Text('Mark as Favorite'),
              value: _isFavorite,
              onChanged: (value) {
                setState(() {
                  _isFavorite = value;
                });
              },
              secondary: Icon(
                _isFavorite ? Icons.star : Icons.star_border,
                color: Colors.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
