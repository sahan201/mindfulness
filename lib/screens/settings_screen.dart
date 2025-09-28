import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ImagePicker _picker = ImagePicker();

  // Predefined list of colors for the user to choose from
  final List<Color> _backgroundColors = [
    const Color(0xFF004D40), // Default Dark Teal
    const Color(0xFF1A237E), // Midnight Blue
    const Color(0xFF4A148C), // Deep Purple
    const Color(0xFF880E4F), // Rich Maroon
    const Color(0xFF000000), // Pure Black
  ];

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      // Return the image path to the home screen
      Navigator.of(context).pop({'imagePath': image.path});
    }
  }

  void _selectColor(Color color) {
    // Return the selected color to the home screen
    Navigator.of(context).pop({'color': color});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customize Background'),
        backgroundColor: const Color(0xFF1E2A3A), // A slightly different dark shade for modals
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section for picking an image
            Text(
              'Upload Your Own',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.white.withOpacity(0.1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Colors.white70),
                title: const Text('Choose from Gallery', style: TextStyle(color: Colors.white)),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
                onTap: _pickImage,
              ),
            ),
            const SizedBox(height: 40),

            // Section for picking a solid color
            Text(
              'Choose a Solid Color',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16.0,
              runSpacing: 16.0,
              children: _backgroundColors.map((color) {
                return GestureDetector(
                  onTap: () => _selectColor(color),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24, width: 2),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

