import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Screen for guided meditation sessions with timer and audio mixing capabilities.
/// Features include:
/// - Customizable meditation timer
/// - Breathing animation circle
/// - Sound mixer for ambient sounds (rain, wind, thunder)
/// - Mantra text display
class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> with SingleTickerProviderStateMixin {
  // State variables for the timer
  final int _selectedDurationMinutes = 10;
  int _remainingSeconds = 10 * 60;
  bool _isTimerRunning = false;
  Timer? _timer;

  // Animation controller for breathing circle
  late AnimationController _animationController;
  late Animation<double> _animation;

  // Mantra text controller
  final _mantraController = TextEditingController(text: 'Breathe in, breathe out.');

  // Audio players for sound mixing
  final AudioPlayer _mainTrackPlayer = AudioPlayer();
  final AudioPlayer _rainPlayer = AudioPlayer();
  final AudioPlayer _windPlayer = AudioPlayer();
  final AudioPlayer _thunderPlayer = AudioPlayer();
  late final List<AudioPlayer> _backgroundPlayers;

  @override
  void initState() {
    super.initState();
    _backgroundPlayers = [_rainPlayer, _windPlayer, _thunderPlayer];
    
    // Setup breathing animation
    _animationController = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _animation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _setupAudioPlayers();
  }

  Future<void> _setupAudioPlayers() async {
    try {
      // In a real app, load a main track. For now, it's silent.
      // await _mainTrackPlayer.setAsset('assets/audio/meditation.mp3');

      // Pre-load background audio files and set them to loop
      // Note: Add your audio files to assets/audio/ directory
      await _rainPlayer.setAsset('assets/audio/rain.mp3');
      await _windPlayer.setAsset('assets/audio/wind.mp3');
      await _thunderPlayer.setAsset('assets/audio/thunder.mp3');

      for (var player in _backgroundPlayers) {
        player.setLoopMode(LoopMode.one);
        player.setVolume(0.0);
      }
    } catch (e) {
      // If audio files are not available, continue without them
      debugPrint('Audio setup failed: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    _mantraController.dispose();
    _mainTrackPlayer.dispose();
    for (var player in _backgroundPlayers) {
      player.dispose();
    }
    super.dispose();
  }

  void _toggleTimer() {
    // Give haptic feedback on tap
    HapticFeedback.lightImpact();

    if (_isTimerRunning) {
      // Pause timer and audio
      _timer?.cancel();
      _animationController.stop();
      _mainTrackPlayer.pause();
      for (var player in _backgroundPlayers) {
        player.pause();
      }
    } else {
      // Start timer and audio
      _animationController.repeat(reverse: true);
      _mainTrackPlayer.play();
      for (var player in _backgroundPlayers) {
        player.play();
      }

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          _resetTimer();
        }
      });
    }
    setState(() => _isTimerRunning = !_isTimerRunning);
  }

  void _resetTimer() {
    _timer?.cancel();
    _animationController.stop();
    _animationController.reset(); // Reset animation to its initial state
    _mainTrackPlayer.stop();
    for (var player in _backgroundPlayers) {
      player.stop();
    }
    
    _setupAudioPlayers(); 

    setState(() {
      _isTimerRunning = false;
      _remainingSeconds = _selectedDurationMinutes * 60;
    });
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _showMixerPanel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E2A3A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sound Mixer', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
              const SizedBox(height: 20),
              _SoundSlider(icon: Icons.water_drop, label: 'Rain', player: _rainPlayer),
              _SoundSlider(icon: Icons.air, label: 'Wind', player: _windPlayer),
              _SoundSlider(icon: Icons.flash_on, label: 'Thunder', player: _thunderPlayer),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meditation Session'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Mantra Input Section
            TextField(
              controller: _mantraController,
              readOnly: _isTimerRunning, // Make it read-only during session
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 18, fontStyle: FontStyle.italic),
              decoration: InputDecoration(
                hintText: 'Write your mantra here...',
                hintStyle: const TextStyle(color: Colors.white38),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
              ),
            ),
            const SizedBox(height: 40),

            // Main Breathing Circle and Side Buttons
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Breathing Circle
                  GestureDetector(
                    onTap: _toggleTimer,
                    child: ScaleTransition(
                      scale: _animation,
                      child: Container(
                        width: 280, height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF2E8B57), // Emerald Green
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2E8B57).withOpacity(0.6),
                              blurRadius: 40, spreadRadius: 5,
                            )
                          ],
                        ),
                        child: Center(
                          child: Text(
                            _formatDuration(_remainingSeconds),
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Favorites Button
                  Positioned(
                    right: 0,
                    child: IconButton(
                      icon: const Icon(Icons.favorite_border),
                      iconSize: 30,
                      color: Colors.white70,
                      onPressed: () {
                        // TODO: Implement 'Save to Favorites' logic
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Favorites feature coming soon!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Control Buttons
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildControlButton(icon: Icons.graphic_eq, label: 'Mixer', onTap: _showMixerPanel),
                  _buildControlButton(icon: Icons.add_to_photos, label: 'Add Track', onTap: () {}),
                  _buildControlButton(icon: Icons.music_note, label: 'YouTube', onTap: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white70, size: 28),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}


// A stateful widget for the sound slider to manage its own state within the bottom sheet
class _SoundSlider extends StatefulWidget {
  final IconData icon;
  final String label;
  final AudioPlayer player;

  const _SoundSlider({ required this.icon, required this.label, required this.player });

  @override
  State<_SoundSlider> createState() => _SoundSliderState();
}

class _SoundSliderState extends State<_SoundSlider> {
  late double _volume;

  @override
  void initState() {
    super.initState();
    // Initialize volume from the player instance
    _volume = widget.player.volume;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(widget.icon, color: Colors.white70),
        const SizedBox(width: 16),
        Expanded(
          child: Slider(
            value: _volume,
            min: 0.0,
            max: 1.0,
            onChanged: (value) {
              setState(() {
                _volume = value;
                widget.player.setVolume(value);
              });
            },
            activeColor: Theme.of(context).colorScheme.secondary,
            inactiveColor: Colors.white30,
          ),
        ),
      ],
    );
  }
}
