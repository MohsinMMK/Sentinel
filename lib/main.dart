import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'controllers/app_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://eybqvtggyqfgfreeupyo.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImV5YnF2dGdneXFmZ2ZyZWV1cHlvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE1ODM2NDUsImV4cCI6MjA4NzE1OTY0NX0.iWGmuKSLyRmasE0KJmlyBg7i1ib4iGduuYftU59NfUY',
  );

  // Set preferred orientations to portrait only (mobile app style)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  
  final controller = AppController();
  
  runApp(SentinelApp(controller: controller));
}
