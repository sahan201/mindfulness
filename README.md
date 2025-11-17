# Mindfulness & Meditation App

A comprehensive Flutter mobile application for meditation, journaling, sleep stories, and mindfulness practices with a beautiful dark teal theme.

## Features

### 1. App Start & Personalization
- ✅ **First-Time Login:** Welcome screen shown on first app launch
- ✅ **User Name Entry:** Name validation and persistent storage
- ✅ **Persistent Login:** Automatic login on subsequent sessions
- ✅ **Custom Dark Theme:** Consistent dark theme with teal (#008080) and emerald green (#2E8B57) accents

### 2. Main Home Screen
- ✅ **Personalized Greeting:** Time-based greeting (Good Morning/Afternoon/Evening)
- ✅ **Date & Time Display:** Current date formatted beautifully
- ✅ **Motivational Quotes:** Random inspiring quotes with refresh functionality
- ✅ **Quote Refresh:** Button to get new quotes on demand
- ✅ **Central Navigation:** Bottom navigation bar with 4 tabs (Home, Sleep, Tracks, Journal)
- ✅ **Animated Meditation Button:** Breathing circle animation (1.0x to 1.05x scale, 4-second cycle)
- ✅ **Custom Backgrounds:**
  - Pick from predefined solid colors
  - Upload custom images from gallery
  - Persistent background preferences

### 3. Core Meditation
- ✅ **Focused Mantra:** Editable text field for personal mantras
- ✅ **Countdown Timer:** 10-minute default timer in MM:SS format
- ✅ **Breathing Animation:** Pulsing circle visual guide (1.0x to 1.1x scale)
- ✅ **Audio Sound Mixer:**
  - Individual volume sliders for Rain, Wind, Thunder
  - Continuous loop playback
  - Volume range: 0.0 to 1.0
- ✅ **Playback Controls:** Play/Pause toggle on breathing circle
- ✅ **Haptic Feedback:** Tactile response on button presses
- ✅ **Error Handling:** Graceful fallback if audio assets are missing

### 4. Advanced Journaling
- ✅ **Journal Feed:** Chronological list of all entries
- ✅ **Rich Summaries:**
  - Mood emoji indicators
  - Entry title
  - One-line text preview
  - Favorite star icon
- ✅ **Create/Edit Entries:** Full CRUD operations
- ✅ **Detailed Entry Fields:**
  - Title (with "Untitled Entry" default)
  - Multi-line notes
  - Mood selection (Calm 😌, Energized ⚡️, Anxious 😟, Sleepy 😴)
  - Comma-separated tags
  - Favorite toggle
- ✅ **Detailed View:** Read-only view with edit/delete options
- ✅ **Search Functionality:** Search by title, text content, or tags
- ✅ **Persistent Storage:** Hive database for permanent data storage
- ✅ **Delete Functionality:** Confirmation dialog before deletion

### 5. Sleep & Tracks
- ✅ **Sleep Screen:**
  - Curated sleep stories and soundscapes
  - Sample content: "Deep Ocean Slumber", "Enchanted Forest Path", etc.
  - Categories: Soundscape, Sleep Story
  - Duration display
- ✅ **Sound Library:**
  - Tabbed interface (Built-in / My Files)
  - Built-in tracks with duration info
  - Custom audio file picker
  - Swipe-to-delete for custom tracks
  - Persistent storage of custom track paths
  - Permission handling for audio files

## Technical Architecture

### State Management
- Local component state using `StatefulWidget`
- No global state management (Redux/Riverpod)
- Efficient state isolation per screen

### Persistence Layer
- **Hive Database:** Journal entries with type adapters
- **SharedPreferences:** User settings (username, background, audio files)
- **Adapters:** Auto-generated for `JournalEntry` and `Mood` enum

### Audio System
- **just_audio** package (v0.10.5)
- **audio_session** package (v0.2.2)
- 4 independent audio players (main + 3 background)
- Loop mode support
- Individual volume control

### Permissions
- **image_picker:** Gallery access for background images
- **file_picker:** Audio file selection
- **permission_handler:** Runtime permission requests

## Dependencies

```yaml
dependencies:
  flutter: sdk: flutter
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.2.2    # Local key-value storage
  image_picker: ^1.0.4          # Image selection
  intl: ^0.20.2                 # Date formatting
  just_audio: ^0.10.5           # Audio playback
  audio_session: ^0.2.2         # Audio management
  permission_handler: ^12.0.1   # Permissions
  file_picker: ^10.3.3          # File selection
  hive: ^2.2.3                  # NoSQL database
  hive_flutter: ^1.1.0          # Hive Flutter integration

dev_dependencies:
  flutter_lints: ^6.0.0
  build_runner: ^2.4.6          # Code generation
  hive_generator: ^2.0.1        # Hive adapter generation
```

## Project Structure

```
lib/
├── main.dart                          # App entry point, Hive initialization
├── screens/
│   ├── login_screen.dart             # User onboarding
│   ├── home_screen.dart              # Main hub with navigation
│   ├── meditation_screen.dart        # Meditation timer & sound mixer
│   ├── sleep_screen.dart             # Sleep stories library
│   ├── tracks_screen.dart            # Sound library & file picker
│   ├── journal_screen.dart           # Journal list & search
│   ├── journal_screen.g.dart         # Generated Hive adapters
│   ├── journal_entry_screen.dart     # Create/edit entries
│   ├── journal_detail_screen.dart    # View entry details
│   └── settings_screen.dart          # Background customization
└── utils/
    └── fade_route.dart               # Custom page transitions

assets/
├── rain.mp3                          # Rain sound effect
├── wind.mp3                          # Wind sound effect
└── thunder.mp3                       # Thunder sound effect
```

## Color Palette

| Color | Hex Code | Usage |
|-------|----------|-------|
| Dark Teal | `#004D40` | Default background |
| Teal | `#008080` | Primary color |
| Light Teal | `#4DB6AC` | Secondary/accent color |
| Emerald Green | `#2E8B57` | Breathing circle, meditation UI |

## Animations

1. **Home Screen Breathing Circle:**
   - Scale: 1.0 → 1.05
   - Duration: 4 seconds
   - Curve: `Curves.easeInOut`
   - Repeat: Infinite with reverse

2. **Meditation Screen Breathing Circle:**
   - Scale: 1.0 → 1.1
   - Duration: 4 seconds
   - Curve: `Curves.easeInOut`
   - State: Linked to timer (pauses when timer pauses)

## Recent Improvements (Latest Update)

### Critical Fixes
1. **✅ Hive Persistence for Journals**
   - Implemented full Hive database integration
   - Created type adapters for `JournalEntry` and `Mood`
   - Journal entries now persist across app restarts
   - Automatic sample data generation on first launch

2. **✅ Search Functionality**
   - Real-time search in journal entries
   - Search by title, text content, or tags
   - Empty state handling for search results

3. **✅ Delete Functionality**
   - Confirmation dialog before deletion
   - Delete from detail view
   - Automatic list refresh after deletion

4. **✅ File Picker Implementation**
   - Full audio file picker integration
   - Permission handling
   - Persistent storage of file paths
   - Swipe-to-delete for custom tracks
   - Success/error feedback with SnackBars

5. **✅ Audio Error Handling**
   - Try-catch blocks for audio loading
   - Graceful degradation if assets missing
   - App remains functional without audio

6. **✅ Asset Declaration**
   - Added audio assets to pubspec.yaml
   - Created placeholder audio files
   - Proper asset configuration

## Setup & Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd mindfulness
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters (if needed):**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

## Platform Support

- ✅ Android
- ✅ iOS
- ⚠️ Web (limited audio support)
- ⚠️ Desktop (Windows, macOS, Linux - limited testing)

## Future Enhancements

- [ ] Meditation session favorites
- [ ] YouTube track integration
- [ ] Custom meditation durations
- [ ] Statistics and insights
- [ ] Cloud sync
- [ ] Sleep story audio playback
- [ ] Guided meditation tracks
- [ ] Progress tracking
- [ ] Mood analytics

## License

This project is private and proprietary.

## Version

**v1.0.0+1** - Initial release with full feature set
