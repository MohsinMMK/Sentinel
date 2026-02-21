import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'controllers/app_controller.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/shifts_screen.dart';
import 'screens/concierge_screen.dart';
import 'screens/safety_screen.dart';
import 'widgets/status_bar.dart';
import 'widgets/app_header.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/sos_button.dart';
import 'widgets/sos_dialog.dart';
import 'widgets/settings_modal.dart';
import 'widgets/add_log_modal.dart';
import 'widgets/shift_details_modal.dart';
import 'widgets/swap_modal.dart';
import 'widgets/notifications_modal.dart';
import 'widgets/admin_panel_modal.dart';
import 'widgets/create_shift_modal.dart';
import 'widgets/audit_log_modal.dart';
import 'screens/reports_screen.dart';

class SentinelApp extends StatelessWidget {
  final AppController controller;

  const SentinelApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Sentinel',
          debugShowCheckedModeBanner: false,
          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode: controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: StreamBuilder<AuthState>(
            stream: Supabase.instance.client.auth.onAuthStateChange,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              final session = snapshot.data?.session;
              if (session != null) {
                // Initialize the controller with the current user ID
                controller.initializeForUser(session.user.id);
                return _MainScreen(controller: controller);
              }
              return const LoginScreen();
            },
          ),
        );
      },
    );
  }

  ThemeData _buildLightTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6366F1),
      brightness: Brightness.light,
      surface: const Color(0xFFf8fafc),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFf8fafc),
      textTheme: GoogleFonts.robotoTextTheme().apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6366F1),
      brightness: Brightness.dark,
      surface: const Color(0xFF141218),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF141218),
      textTheme: GoogleFonts.robotoTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

class _MainScreen extends StatelessWidget {
  final AppController controller;

  const _MainScreen({required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141218) : const Color(0xFFf8fafc),
        ),
        child: Stack(
          children: [
            // Main Content
            Column(
              children: [
                // Status Bar
                StatusBar(controller: controller),
                // Header
                AppHeader(controller: controller),
                // Content Area
                Expanded(
                  child: _buildCurrentView(),
                ),
                // Bottom Navigation
                BottomNav(controller: controller),
              ],
            ),
            // SOS Button
            SosButton(controller: controller),
            // Modals and Overlays
            if (controller.sosState == SosState.confirming)
              SosDialog(controller: controller),
            if (controller.isSettingsOpen)
              SettingsModal(controller: controller),
            if (controller.isAddLogOpen)
              AddLogModal(controller: controller),
            if (controller.selectedShiftId case final String _)
              ShiftDetailsModal(controller: controller),
            if (controller.activeSwapModalShiftId case final String _)
              SwapModal(controller: controller),
            if (controller.isNotificationPanelOpen)
              NotificationsModal(controller: controller),
            if (controller.isAdminPanelOpen)
              AdminPanelModal(controller: controller),
            if (controller.isCreateShiftOpen)
              CreateShiftModal(controller: controller),
            if (controller.isAuditLogOpen)
              AuditLogModal(controller: controller),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentView() {
    return switch (controller.currentView) {
      ViewType.dashboard => DashboardScreen(controller: controller),
      ViewType.shifts => ShiftsScreen(controller: controller),
      ViewType.concierge => ConciergeScreen(controller: controller),
      ViewType.safety => SafetyScreen(controller: controller),
      ViewType.reports => ReportsScreen(controller: controller),
    };
  }
}
