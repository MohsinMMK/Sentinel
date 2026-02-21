# Sentinel Flutter - Agent Guide

## Project Overview

**Sentinel** is a comprehensive operational dashboard for building security, concierge desk management, safety protocols, and SOS alerts. Built with Flutter 3.24+ and Material 3 design system.

- **Platform**: Mobile-first (iOS/Android)
- **Architecture**: Single controller state management with ChangeNotifier
- **Design**: Material 3 with glassmorphic UI elements
- **Language**: Dart 3.5+

---

## Table of Contents

1. [Quick Start](#quick-start)
2. [Architecture](#architecture)
3. [Project Structure](#project-structure)
4. [State Management](#state-management)
5. [Design System](#design-system)
6. [Coding Standards](#coding-standards)
7. [Widget Patterns](#widget-patterns)
8. [Common Pitfalls & Fixes](#common-pitfalls--fixes)
9. [Adding Features](#adding-features)
10. [Common Tasks](#common-tasks)
11. [Dependencies](#dependencies)
12. [Testing](#testing)
13. [Performance Guidelines](#performance-guidelines)
14. [Troubleshooting](#troubleshooting)

---

## Quick Start

### Prerequisites

```bash
# Flutter SDK 3.24.0 or higher
flutter --version  # Should be >= 3.24.0

# Dart SDK 3.5.0 or higher
dart --version
```

### Running the App

```bash
# Install dependencies
flutter pub get

# Run in debug mode
flutter run

# Run with specific device
flutter run -d <device_id>
```

### Building

````bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release

### Running on Web

```bash
# Since port 8080 might be in use, specify port 8081
flutter run -d chrome --web-port=8081

# If 'flutter' is not recognized, use the absolute path to your Flutter bin directory:
D:\src\flutter\bin\flutter.bat run -d chrome --web-port=8081
````

---

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         UI Layer                            │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐            │
│  │  Dashboard  │ │   Shifts    │ │  Concierge  │  Safety    │
│  │   Screen    │ │   Screen    │ │   Screen    │  Screen    │
│  └──────┬──────┘ └──────┬──────┘ └──────┬──────┘            │
└─────────┼───────────────┼───────────────┼───────────────────┘
          │               │               │
          └───────────────┼───────────────┘
                          │
┌─────────────────────────▼───────────────────────────────────┐
│                    State Management                         │
│              AppController (ChangeNotifier)                 │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  • Live clock timer                                 │   │
│  │  • Theme state (dark/light)                        │   │
│  │  • Navigation state (4 views)                      │   │
│  │  • Modal states (SOS, Settings, etc.)              │   │
│  │  • Data collections (shifts, logs, protocols)      │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────▼───────────────────────────────┐
│                      Data Layer                             │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐       │
│  │  Shift   │ │ LogEntry │ │ Protocol │ │ Colleague│       │
│  │  Model   │ │  Model   │ │  Model   │ │  Model   │       │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘       │
└─────────────────────────────────────────────────────────────┘
```

### State Flow

1. **User Action** → Triggers controller method
2. **Controller Update** → Modifies internal state
3. **notifyListeners()** → Notifies all listeners
4. **ListenableBuilder Rebuild** → UI updates automatically

---

## Project Structure

### Current Migration Status (As of v1.3.0)

The app is currently midway through transitioning from local placeholder state to a fully real-time Supabase backend.

**Fully Migrated:**

- Authentication & Profiles
- Shifts Board & Swap Requests (Real-time)
- Concierge Logs (Real-time Stream)
- Building Systems & System-Wide SOS (Real-time Stream)

**Pending Migration (See NEXT_PHASES.md):**

- **Safety Protocols & Cameras:** Currently hardcoded local empty lists. Needs Supabase tables and streaming.
- **Shift Tasks:** Stored in local state but not syncing to the Supabase JSONB column.
- **Push Notifications:** Currently local toggles; needs a dedicated real-time notifications engine.
- **Roles & RBAC:** Currently hardcoded `Lead Concierge & Security`; needs UI restriction implementations based on the profile role.

```
lib/
├── controllers/
│   └── app_controller.dart      # Single source of truth for app state
├── models/
│   ├── building_system.dart     # Building system models & enums
│   ├── camera_feed.dart         # Camera feed models
│   ├── colleague.dart           # Colleague & swap request models
│   ├── log_entry.dart           # Log entry models with extensions
│   ├── protocol.dart            # Safety protocol models
│   ├── shift.dart               # Shift & task models
│   └── models.dart              # Barrel file (export all models)
├── screens/
│   ├── dashboard_screen.dart    # Home/dashboard view
│   ├── shifts_screen.dart       # Schedule & swap board
│   ├── concierge_screen.dart    # Desk log view
│   └── safety_screen.dart       # Safety center view
├── utils/
│   └── colors.dart              # Color utilities
├── widgets/
│   ├── add_log_modal.dart       # Add log bottom sheet
│   ├── app_header.dart          # App bar with SOS state
│   ├── bottom_nav.dart          # Material 3 navigation bar
│   ├── glass_card.dart          # Glassmorphic card component
│   ├── settings_modal.dart      # Settings bottom sheet
│   ├── shift_details_modal.dart # Shift details bottom sheet
│   ├── sos_button.dart          # Floating SOS button
│   ├── sos_dialog.dart          # Emergency confirmation dialog
│   ├── status_bar.dart          # System status bar
│   ├── swap_modal.dart          # Swap request modal
│   └── widgets.dart             # Barrel file
├── app.dart                     # App widget & theme configuration
└── main.dart                    # Entry point
```

---

## State Management

### AppController

The `AppController` is a `ChangeNotifier` that manages all application state.

#### Key Enums

```dart
enum ViewType { dashboard, shifts, concierge, safety }
enum SosState { idle, confirming, active }
enum SafetyTab { protocols, cameras }
enum ShiftsTab { schedule, board }
```

#### State Categories

| Category       | State Variables                                            | Purpose                          |
| -------------- | ---------------------------------------------------------- | -------------------------------- |
| **Time**       | `_now`, `_timer`                                           | Live clock updating every second |
| **Theme**      | `_isDarkMode`                                              | Dark/light mode toggle           |
| **Settings**   | `_pushNotifications`, `_criticalAlerts`, `_hapticFeedback` | User preferences                 |
| **Navigation** | `_currentView`                                             | Current screen (4 views)         |
| **Modals**     | `_isSettingsOpen`, `_isAddLogOpen`, `_sosState`            | Modal visibility                 |
| **Data**       | `_upcomingShifts`, `_conciergeLogs`, `_safetyProtocols`    | Collections                      |
| **Selection**  | `_selectedShiftId`, `_selectedScheduleDate`                | Active selections                |

#### Using State in Widgets

**Correct Pattern:**

```dart
@override
Widget build(BuildContext context) {
  return ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      // Access controller state here
      final isDark = controller.isDarkMode;
      return YourWidget();
    },
  );
}
```

**For Screens (Controller passed from parent):**

```dart
class DashboardScreen extends StatelessWidget {
  final AppController controller;

  const DashboardScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        // Build with controller state
      },
    );
  }
}
```

#### Adding New State

1. **Add private field:**

```dart
String _newState = 'default';
```

2. **Add public getter:**

```dart
String get newState => _newState;
```

3. **Add setter method:**

```dart
void updateNewState(String value) {
  _newState = value;
  notifyListeners();  // ALWAYS call this!
}
```

---

## Design System

### Color Palette

| Token                     | Light Mode | Dark Mode | Usage                      |
| ------------------------- | ---------- | --------- | -------------------------- |
| `primary`                 | #6366F1    | #818CF8   | Primary actions, selection |
| `surface`                 | #f8fafc    | #141218   | Background                 |
| `surfaceContainerHighest` | #e2e8f0    | #1e1b24   | Cards, elevated surfaces   |
| `error`                   | #E11D48    | #FB7185   | SOS, errors                |
| `outline`                 | #94a3b8    | #475569   | Borders, dividers          |

### Semantic Colors

Always use `ColorScheme` instead of hardcoded colors:

```dart
// ✅ Correct - Uses theme
final colorScheme = Theme.of(context).colorScheme;
containerColor: colorScheme.primaryContainer
textColor: colorScheme.onPrimaryContainer

// ❌ Incorrect - Hardcoded colors
containerColor: Colors.indigo.shade100
textColor: Colors.indigo.shade700
```

### Typography

Uses Material 3 type scale with Roboto font:

```dart
// Display
Text('Title', style: Theme.of(context).textTheme.headlineMedium)

// Body
Text('Content', style: Theme.of(context).textTheme.bodyMedium)

// Labels
Text('Label', style: Theme.of(context).textTheme.labelSmall)
```

### Spacing

Use the `gap` package for consistent spacing:

```dart
const Gap(8),   // Small
const Gap(16),  // Medium
const Gap(24),  // Large
const Gap(32),  // XLarge
```

### Border Radius

| Component | Radius      |
| --------- | ----------- |
| Cards     | 24          |
| Buttons   | 24          |
| Chips     | 10          |
| Modals    | 32          |
| Avatar    | 20 (circle) |

---

## Coding Standards

### Lint Rules

The project uses strict lint rules defined in `analysis_options.yaml`. Key enforced rules:

- **Error Prevention**: `avoid_print`, `cancel_subscriptions`, `close_sinks`, `use_key_in_widget_constructors`
- **Style**: `prefer_single_quotes`, `prefer_const_constructors`, `prefer_final_locals`
- **Dart 3**: `use_enums`, `use_super_parameters`, `use_pattern_matching`
- **Performance**: `avoid_unnecessary_containers`, `sized_box_for_whitespace`

Run linter:

```bash
flutter analyze
```

### Dart 3 Features (Required)

#### Switch Expressions

```dart
// ✅ Use switch expressions
Color _getStatusColor(BuildingSystemStatus status) {
  return switch (status) {
    BuildingSystemStatus.operational => const Color(0xFF10B981),
    BuildingSystemStatus.warning => const Color(0xFFF59E0B),
    BuildingSystemStatus.error => colorScheme.error,
  };
}

// ❌ Avoid if-else chains
if (status == BuildingSystemStatus.operational) {
  return const Color(0xFF10B981);
} else if (...) { }
```

#### Pattern Matching

```dart
// ✅ Use pattern matching for null checks
if (controller.selectedShiftId case final String _) {
  return ShiftDetailsModal(controller: controller);
}
```

### Widget Conventions

#### StatelessWidget vs StatefulWidget

- **StatelessWidget**: For screens and simple widgets that only display data
- **StatefulWidget**: For modals with form inputs, animations, or local state

#### Constructor Style

```dart
// ✅ Always use const constructors when possible
const GlassCard({
  super.key,
  required this.child,
  this.borderRadius = 24,
})

// ✅ Pass controller as required parameter
const DashboardScreen({super.key, required this.controller})
```

#### Theme Access

```dart
// ✅ Use Theme.of(context) for colors
final theme = Theme.of(context);
final colorScheme = theme.colorScheme;

// ✅ Use colorScheme for semantic colors
color: colorScheme.primary

// ✅ Use theme.textTheme for typography
style: theme.textTheme.headlineMedium
```

### Naming Conventions

| Type           | Convention  | Example                 |
| -------------- | ----------- | ----------------------- |
| Classes        | PascalCase  | `DashboardScreen`       |
| Files          | snake_case  | `dashboard_screen.dart` |
| Private fields | \_camelCase | `_isDarkMode`           |
| Public getters | camelCase   | `isDarkMode`            |
| Methods        | camelCase   | `toggleTheme()`         |
| Enums          | PascalCase  | `ViewType`              |
| Enum values    | camelCase   | `dashboard`             |

---

## Widget Patterns

### GlassCard (Primary Container)

The `GlassCard` is the primary container widget providing glassmorphic effects.

```dart
GlassCard(
  padding: const EdgeInsets.all(20),
  borderRadius: 24,
  child: YourContent(),
)
```

**Props:**

- `padding`: EdgeInsets
- `margin`: EdgeInsets
- `borderRadius`: double (default: 24)
- `backgroundColor`: Color (optional, uses theme default)
- `width`, `height`: double (optional)

### Modal Pattern

All modals follow this structure with standardized backdrop:

```dart
class ExampleModal extends StatelessWidget {
  final AppController controller;

  const ExampleModal({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: () => controller.closeExample(),  // Close on backdrop tap
      child: Container(
        color: colorScheme.scrim.withOpacity(0.5),  // Standard backdrop
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), // Note: DO NOT use const here on Web
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,  // Bottom sheet style
            children: [
              GestureDetector(
                onTap: () {},  // Prevent tap from closing content
                child: GlassCard(
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  borderRadius: 32,
                  padding: const EdgeInsets.all(24),
                  child: YourModalContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### TextEditingController Pattern (CRITICAL)

**NEVER create TextEditingController in build method!** This causes focus loss on every keystroke.

```dart
// ✅ CORRECT: Create controller in StatefulWidget
class _NotesTextField extends StatefulWidget {
  final Shift shift;

  const _NotesTextField({required this.shift});

  @override
  State<_NotesTextField> createState() => _NotesTextFieldState();
}

class _NotesTextFieldState extends State<_NotesTextField> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.shift.notes);
  }

  @override
  void didUpdateWidget(_NotesTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update text when switching to different shift, not on every keystroke
    if (oldWidget.shift.id != widget.shift.id) {
      _textController.text = widget.shift.notes ?? '';
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _textController,
      onChanged: (value) => controller.updateNotes(widget.shift.id, value),
    );
  }
}
```

### List Item Pattern

```dart
GlassCard(
  margin: const EdgeInsets.only(bottom: 12),
  padding: const EdgeInsets.all(16),
  child: Row(
    children: [
      // Leading icon or avatar
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.icon, color: colorScheme.onPrimaryContainer),
      ),
      const Gap(12),
      // Content
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title', style: theme.textTheme.titleMedium),
            Text('Subtitle', style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
      // Trailing
      Text('Info', style: theme.textTheme.bodySmall),
    ],
  ),
)
```

---

## Common Pitfalls & Fixes

### 1. TextEditingController in Build Method

**Problem:** Creating `TextEditingController` in build causes focus loss.

**Fix:** Use StatefulWidget with controller in `initState`/`dispose`.

See [TextEditingController Pattern](#texteditingcontroller-pattern-critical) above.

### 2. Animation Memory Leaks

**Problem:** Using `Future.delayed` to start animations can access disposed controllers.

**Fix:** Use `Timer` and track instances for cancellation:

```dart
class _AnimatedWidgetState extends State<AnimatedWidget>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final List<Timer> _timers = [];  // Track timers

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(...);

    // Use Timer instead of Future.delayed for cancellation
    _timers.add(Timer(Duration(milliseconds: 500), () {
      if (mounted) _controller.forward();
    }));
  }

  @override
  void dispose() {
    // Cancel timers BEFORE disposing controllers
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
    _controller.dispose();
    super.dispose();
  }
}
```

### 3. Hardcoded Colors

**Problem:** Using `Colors.grey`, `Colors.blue` breaks theme consistency.

**Fix:** Always use `ColorScheme`:

```dart
// ❌ Incorrect
Colors.grey.shade100
Colors.indigo.shade500

// ✅ Correct
colorScheme.surfaceContainerHighest
colorScheme.primary
```

### 4. Missing const Constructors

**Problem:** Widgets without const constructors prevent compile-time optimizations.

**Fix:** Add const and make fields final:

```dart
// ❌ Incorrect
class _MyWidget extends StatelessWidget {
  String title;  // Not final
  _MyWidget({required this.title});  // Not const
}

// ✅ Correct
class _MyWidget extends StatelessWidget {
  final String title;  // Final
  const _MyWidget({required this.title});  // Const
}
```

### 5. `const ImageFilter.blur` Compilation Error on Web

**Problem:** Using `const ImageFilter.blur` inside `BackdropFilter` causes compilation errors when targeting Web platforms.

**Fix:** Remove the `const` keyword from `ImageFilter.blur`.

```dart
// ❌ Incorrect (Will fail flutter build web)
BackdropFilter(
  filter: const ImageFilter.blur(sigmaX: 8, sigmaY: 8),
  child: ...
)

// ✅ Correct (Works on all platforms)
BackdropFilter(
  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
  child: ...
)
```

---

## Adding Features

### Adding a New Screen

1. **Create file** in `lib/screens/new_feature_screen.dart`

2. **Implement screen:**

```dart
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../controllers/app_controller.dart';
import '../widgets/glass_card.dart';

class NewFeatureScreen extends StatelessWidget {
  final AppController controller;

  const NewFeatureScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return YourScreenContent();
      },
    );
  }
}
```

3. **Add ViewType enum value** (if needed)

4. **Register in `app.dart`:**

```dart
Widget _buildCurrentView() {
  return switch (controller.currentView) {
    ViewType.dashboard => DashboardScreen(controller: controller),
    ViewType.newFeature => NewFeatureScreen(controller: controller),
    // ...
  };
}
```

### Adding a New Model

1. **Create file** in `lib/models/new_model.dart`

2. **Implement model with copyWith:**

```dart
class NewModel {
  final String id;
  final String name;

  NewModel({required this.id, required this.name});

  NewModel copyWith({String? id, String? name}) {
    return NewModel(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}
```

3. **Export in `models.dart`:**

```dart
export 'new_model.dart';
```

4. **Add to controller:**

```dart
List<NewModel> _newModels = [];
List<NewModel> get newModels => _newModels;

void addNewModel(NewModel model) {
  _newModels.add(model);
  notifyListeners();
}
```

### Adding a Modal

1. **Create widget** in `lib/widgets/new_modal.dart`

2. **Add visibility state to controller:**

```dart
bool _isNewModalOpen = false;
bool get isNewModalOpen => _isNewModalOpen;

void openNewModal() {
  _isNewModalOpen = true;
  notifyListeners();
}

void closeNewModal() {
  _isNewModalOpen = false;
  notifyListeners();
}
```

3. **Add to modal stack in `app.dart`:**

```dart
if (controller.isNewModalOpen)
  NewModal(controller: controller),
```

---

## Common Tasks

### Adding a Button

```dart
FilledButton(
  onPressed: controller.yourMethod,
  child: const Text('Button Text'),
)

// Outlined variant
OutlinedButton(
  onPressed: controller.yourMethod,
  child: const Text('Button Text'),
)

// Text variant
TextButton(
  onPressed: controller.yourMethod,
  child: const Text('Button Text'),
)
```

### Adding an Icon Button

```dart
IconButton(
  onPressed: controller.yourMethod,
  icon: const Icon(Icons.icon_name),
  color: colorScheme.primary,
)
```

### Adding a Filter Chip

```dart
FilterChip(
  selected: isSelected,
  showCheckmark: false,
  backgroundColor: colorScheme.surfaceContainerHighest,
  selectedColor: colorScheme.primary,
  label: Text('Label'),
  onSelected: (_) => controller.updateFilter('value'),
)
```

### Formatting Dates

```dart
// Use controller methods
String formatted = controller.formatDisplayDate('2024-12-25');
String timeFormatted = controller.formatDisplayTime('14:30');

// Or use intl directly
import 'package:intl/intl.dart';
String formatted = DateFormat('MMM d, yyyy').format(date);
```

---

## Dependencies

### Production Dependencies

| Package           | Version | Purpose                |
| ----------------- | ------- | ---------------------- |
| `flutter`         | sdk     | Framework              |
| `intl`            | ^0.19.0 | Date/number formatting |
| `google_fonts`    | ^6.2.1  | Roboto font family     |
| `flutter_animate` | ^4.5.0  | Animations             |
| `gap`             | ^3.0.1  | Spacing widget         |

### Dev Dependencies

| Package         | Version | Purpose            |
| --------------- | ------- | ------------------ |
| `flutter_test`  | sdk     | Testing            |
| `flutter_lints` | ^5.0.0  | Dart/Flutter lints |

### Adding New Dependencies

1. Add to `pubspec.yaml`:

```yaml
dependencies:
  new_package: ^1.0.0
```

2. Run:

```bash
flutter pub get
```

3. Import in files:

```dart
import 'package:new_package/new_package.dart';
```

---

## Testing

### Running Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/app_test.dart
```

### Widget Testing Pattern

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:sentinel/app.dart';
import 'package:sentinel/controllers/app_controller.dart';

void main() {
  group('Dashboard Tests', () {
    late AppController controller;

    setUp(() {
      controller = AppController();
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('should display greeting', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SentinelApp(controller: controller),
        ),
      );

      expect(find.textContaining('Good'), findsOneWidget);
    });
  });
}
```

---

## Performance Guidelines

### Do's

- ✅ Use `const` constructors wherever possible
- ✅ Use `ListenableBuilder` to limit rebuilds
- ✅ Use `Gap` instead of `SizedBox` for spacing
- ✅ Dispose controllers in `dispose()` method
- ✅ Use `Image.network` with proper error handling
- ✅ Cancel timers before disposing animation controllers
- ✅ Use `ColorScheme` for all colors

### Don'ts

- ❌ Don't call `setState` in stateless widgets
- ❌ Don't rebuild entire screen when only part changes
- ❌ Don't forget to call `notifyListeners()` after state changes
- ❌ Don't use `Colors` directly; always use `colorScheme`
- ❌ Don't create `TextEditingController` in build method
- ❌ Don't use `Future.delayed` for animation delays without tracking

---

## Troubleshooting

### Hot Reload Not Working

```bash
# Hot restart instead
flutter run --hot-restart
```

### State Not Updating

Check:

1. Did you call `notifyListeners()` after state change?
2. Is the widget wrapped in `ListenableBuilder`?
3. Is the controller passed correctly?

### Theme Colors Wrong

Ensure you're using `Theme.of(context).colorScheme` not hardcoded colors.

### Text Field Loses Focus

You are creating `TextEditingController` in the build method. Move it to a StatefulWidget's `initState`.

### Animation Errors After Navigation

You have a memory leak - timers are not being cancelled in `dispose()`. Track timers and cancel them before disposing controllers.

---

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Material 3 Design Kit](https://m3.material.io/)
- [Dart 3 Language Features](https://dart.dev/language)
- [Flutter Widget Catalog](https://docs.flutter.dev/ui/widgets)

---

**Last Updated:** 2026-02-21
**Version:** 1.3.0

### Changelog

**v1.3.0 (2026-02-21)**

- Migrated `concierge_logs` and `building_systems` to use `Supabase.stream` for real-time synchronization.
- Decoupled `_sosState` from local state, now dynamically deriving SOS emergencies purely from the `concierge_logs` stream for instant cross-client sync.
- Fixed `created_at` schema requirement for `concierge_logs` table.

**v1.2.0 (2026-02-20)**

- Added instructions for running on Web specifically on port 8081
- Added documentation for Web compilation errors dealing with `const ImageFilter.blur`

**v1.1.0 (2026-02-20)**

- Fixed TextEditingController recreation bug in shift_details_modal
- Standardized modal backdrop colors using ColorScheme.scrim
- Updated analysis_options.yaml with 68 strict lint rules
- Added Common Pitfalls section with fixes for common bugs
- Updated all hardcoded colors to use ColorScheme

**v1.0.0 (2024)**

- Initial release
