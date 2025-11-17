import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TracksScreen extends StatefulWidget {
  const TracksScreen({super.key});

  @override
  State<TracksScreen> createState() => _TracksScreenState();
}

class _TracksScreenState extends State<TracksScreen> {
  // Sample data for built-in tracks
  final List<Map<String, String>> _builtInTracks = [
    {'title': 'Gentle Morning', 'duration': '10 min', 'icon': '☀️'},
    {'title': 'Mindful Focus', 'duration': '15 min', 'icon': '🧠'},
    {'title': 'River Journey', 'duration': '20 min', 'icon': '🏞️'},
    {'title': 'Evening Gratitude', 'duration': '10 min', 'icon': '🌙'},
  ];

  // This list will hold the paths of the user's local audio files
  List<String> _localFiles = [];

  @override
  void initState() {
    super.initState();
    _loadLocalFiles();
  }

  Future<void> _loadLocalFiles() async {
    final prefs = await SharedPreferences.getInstance();
    final files = prefs.getStringList('local_audio_files') ?? [];
    setState(() {
      _localFiles = files;
    });
  }

  Future<void> _saveLocalFiles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('local_audio_files', _localFiles);
  }

  // This function will be called to pick files from the device
  Future<void> _pickAudioFile() async {
    try {
      // Request permission for audio files
      var status = await Permission.audio.status;
      if (!status.isGranted) {
        status = await Permission.audio.request();
        if (!status.isGranted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Audio permission is required to add custom tracks."),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
      }

      // Pick audio file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final fileName = result.files.single.name;

        setState(() {
          _localFiles.add(filePath);
        });

        await _saveLocalFiles();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Added: $fileName"),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error picking file: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _removeLocalFile(int index) async {
    setState(() {
      _localFiles.removeAt(index);
    });
    await _saveLocalFiles();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Track removed"),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: const Text('Sound Library'),
          bottom: TabBar(
            indicatorColor: Theme.of(context).colorScheme.secondary,
            labelColor: Theme.of(context).colorScheme.secondary,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(text: 'Built-in'),
              Tab(text: 'My Files'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTrackList(_builtInTracks),
            _buildLocalFilesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackList(List<Map<String, String>> tracks) {
    if (tracks.isEmpty) {
      return const Center(child: Text('No tracks found.', style: TextStyle(color: Colors.white70)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: tracks.length,
      itemBuilder: (context, index) {
        final track = tracks[index];
        return _buildTrackCard(
          context: context,
          title: track['title']!,
          subtitle: track['duration']!,
          icon: track['icon']!,
          onTap: () => print('Playing ${track['title']}'),
        );
      },
    );
  }

  Widget _buildLocalFilesList() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _localFiles.isEmpty
          ? const Center(
              child: Text(
                'You haven\'t added any files yet.\nTap the + button to add your own audio.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _localFiles.length,
              itemBuilder: (context, index) {
                final filePath = _localFiles[index];
                final fileName = filePath.split('/').last;
                return Dismissible(
                  key: Key(filePath),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20.0),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) => _removeLocalFile(index),
                  child: _buildTrackCard(
                    context: context,
                    title: fileName,
                    subtitle: 'Local File',
                    icon: '🎵',
                    onTap: () => print('Playing local file: $fileName'),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickAudioFile,
        backgroundColor: Theme.of(context).colorScheme.secondary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTrackCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String icon,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      color: Colors.black.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_outline, color: Colors.white70, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}

