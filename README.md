# Sentinel - Safety & Concierge

A comprehensive operational dashboard for building security, concierge desk management, safety protocols, and SOS alerts. Built with Flutter 3.24+ and Material 3.

## Features

### Dashboard
- Live clock with greeting based on time of day
- Clock in/out widget with duration tracking
- Quick actions: Log Package, New Visitor, Report Issue, Log Incident
- Building systems status monitoring
- Stats overview: Pending Packages, Active Visitors
- Current/next shift display

### Shifts
- Interactive 14-day calendar ribbon
- Shift details with tasks and notes
- Color-coded shift cards (indigo, emerald, amber, rose, purple, slate)
- Task management (add, remove, toggle completion)
- Shift notes editing
- **Swap Board**: Request/approve shift coverage with colleagues

### Concierge (Desk Log)
- Log entries: packages, visitors, maintenance, incidents, requests
- Search and filter by type, date range, status
- Custom date range picker
- Mark logs as completed
- Add new log entries

### Safety Center
- Safety protocols with categories (Emergency, Facility, Security, Resident)
- Favorites system
- Searchable procedures
- Camera feeds grid (live/recording/offline status)
- Server status indicator

### SOS Emergency System
- Floating red SOS button
- Confirmation dialog
- Active emergency state with pulsing red header
- Auto-creates incident log
- Resolve function

## Tech Stack

- **Flutter 3.24+** - Cross-platform UI framework
- **Dart 3.5+** - Programming language with records & patterns
- **Material 3** - Modern design system
- **ValueNotifier/ListenableBuilder** - Lightweight state management
- **Google Fonts** - Typography (Roboto)
- **intl** - Date/number formatting
- **gap** - Clean spacing widget
- **flutter_animate** - Animation utilities

## Modern Flutter Patterns Used

### Dart 3 Features
- **Switch expressions** for cleaner conditional logic
- **Pattern matching** in widget building
- **Records** for type-safe data structures
- **Enhanced enums** with data

### Flutter 3.24+ Features
- **ListenableBuilder** instead of AnimatedBuilder for state changes
- **FilledButton, OutlinedButton** with WidgetStateProperty
- **ColorScheme** for consistent theming
- **Switch expressions** in build methods
- **Gap** widget for clean spacing
- **Material 3** components throughout

### State Management
```dart
// Using ListenableBuilder (Flutter 3.10+)
ListenableBuilder(
  listenable: controller,
  builder: (context, _) => // Build UI
)

// Modern switch expression
return switch (controller.currentView) {
  ViewType.dashboard => DashboardScreen(controller: controller),
  ViewType.shifts => ShiftsScreen(controller: controller),
  // ...
};
```

### Theming
```dart
// Material 3 ColorScheme
final colorScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF6366F1),
  brightness: Brightness.light,
  surface: const Color(0xFFf8fafc),
);

// WidgetStateProperty for interactive states
FilledButton.styleFrom(
  backgroundColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) {
      return colorScheme.surfaceContainerHighest;
    }
    return colorScheme.primary;
  }),
)
```

## Project Structure

```
lib/
├── controllers/
│   └── app_controller.dart     # Main state management with ValueNotifier
├── models/
│   ├── building_system.dart    # Building system models
│   ├── camera_feed.dart        # Camera feed models  
│   ├── colleague.dart          # Colleague & swap request models
│   ├── log_entry.dart          # Log entry models (enhanced enum)
│   ├── protocol.dart           # Safety protocol models
│   ├── shift.dart              # Shift models with records
│   └── models.dart             # Barrel export
├── screens/
│   ├── concierge_screen.dart   # Desk log screen (Material 3)
│   ├── dashboard_screen.dart   # Dashboard/home screen
│   ├── safety_screen.dart      # Safety center screen
│   └── shifts_screen.dart      # Shifts & swap board
├── utils/
│   └── colors.dart             # Color utilities
├── widgets/
│   ├── add_log_modal.dart      # Add log entry modal
│   ├── animated_background.dart # Animated blobs
│   ├── app_header.dart         # App header with title/settings
│   ├── bottom_nav.dart         # Material 3 navigation bar
│   ├── glass_card.dart         # Glassmorphic card with blur
│   ├── settings_modal.dart     # Settings bottom sheet
│   ├── shift_details_modal.dart # Shift details bottom sheet
│   ├── sos_button.dart         # Floating SOS button
│   ├── sos_dialog.dart         # SOS confirmation dialog
│   ├── status_bar.dart         # Status bar (time, icons)
│   ├── swap_modal.dart         # Swap request modal
│   └── widgets.dart            # Barrel exports
├── app.dart                    # Main app with Material 3 theme
└── main.dart                   # Entry point with system UI

pubspec.yaml                    # Latest Flutter dependencies
analysis_options.yaml           # Modern Dart lints
```

## Getting Started

### Prerequisites

- Flutter SDK 3.24.0 or higher
- Dart SDK 3.5.0 or higher
- Android Studio / VS Code with Flutter extension

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd sentinel
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

### Building for Production

**Android:**
```bash
flutter build apk --release
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

**Web:**
```bash
flutter build web --release
```

## Design System

The app follows Material 3 (You) design principles with custom glassmorphic elements:

- **Primary Color**: Indigo (#6366F1)
- **Accent Colors**: Emerald, Amber, Rose, Purple
- **Background**: Light (#f8fafc) / Dark (#141218)
- **Glass Effect**: Backdrop blur with semi-transparent surfaces
- **Border Radius**: Consistent 16-32px rounded corners (Material 3)
- **Typography**: Roboto font family with Material 3 text styles

## Key Improvements Over Original Angular App

| Aspect | Angular | Flutter (Modern) |
|--------|---------|------------------|
| State | Signals | ValueNotifier + ListenableBuilder |
| Reactivity | Zone.js | Native reactive widgets |
| Theming | CSS/Tailwind | ColorScheme + Material 3 |
| Animations | CSS | Flutter animations + flutter_animate |
| Navigation | Router | Navigator + declarative routing |
| Performance | Change detection | Widget rebuild optimization |

## Architecture

```
┌─────────────────────────────────────┐
│           UI Layer                  │
│  Screens → Widgets → Material 3    │
├─────────────────────────────────────┤
│        State Management             │
│   AppController (ValueNotifier)    │
├─────────────────────────────────────┤
│          Data Layer                 │
│   Models → Mock Data → Records     │
└─────────────────────────────────────┘
```

## License

MIT License
