import 'package:flutter/material.dart';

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
  final List<String> _localFiles = [];

  // This function will be called to pick files from the device
  Future<void> _pickAudioFile() async {
    // NOTE: This requires the file_picker package
    // For now, it just adds a placeholder.
    setState(() {
      _localFiles.add('My Custom Track ${_localFiles.length + 1}.mp3');
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("File picking functionality needs to be implemented."),
        backgroundColor: Colors.blueGrey,
      ),
    );
    
    /*
    // REAL IMPLEMENTATION (uncomment after adding packages)
    
    // Request permission
    var status = await Permission.audio.status;
    if (status.isDenied) {
      await Permission.audio.request();
    }

    // Pick file
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );

    if (result != null) {
      setState(() {
        // We only care about the path
        _localFiles.add(result.files.single.name);
      });
    } else {
      // User canceled the picker
    }
    */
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
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Playing ${track['title']}...'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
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
                final fileName = _localFiles[index];
                return _buildTrackCard(
                  context: context,
                  title: fileName,
                  subtitle: 'Local File',
                  icon: '🎵',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Playing $fileName...'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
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

