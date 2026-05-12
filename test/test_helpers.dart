// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

bool _supabaseInitialized = false;

/// Initializes Supabase with dummy values for widget tests.
/// Safe to call multiple times.
Future<void> initializeTestSupabase() async {
  if (_supabaseInitialized) return;
  SharedPreferences.setMockInitialValues({});
  await Supabase.initialize(
    url: 'https://test.supabase.co',
    anonKey: 'test-anon-key',
  );
  _supabaseInitialized = true;
}

/// Pumps a widget wrapped in MaterialApp.
Future<void> pumpMaterialWidget(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: widget),
    ),
  );
}
