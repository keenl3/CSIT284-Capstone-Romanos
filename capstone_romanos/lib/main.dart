import 'package:flutter/material.dart';
import 'screens/nurse_queue_screen.dart';

void main() {
  runApp(const ClinicVisitApp());
}

class ClinicVisitApp extends StatelessWidget {
  const ClinicVisitApp({super.key});

  static const Color charcoal = Color(0xFF242329);
  static const Color mist = Color(0xFFBECFD4);
  static const Color copper = Color(0xFFDF855D);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Clinic Visit Log',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF3F6F7), // Soft mist-tinted white
        colorScheme: ColorScheme.fromSeed(
          seedColor: copper,
          primary: charcoal,
          secondary: copper,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: charcoal,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: copper,
          foregroundColor: charcoal,
          elevation: 2,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: copper,
            foregroundColor: charcoal,
            textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: mist),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: mist),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: copper, width: 2),
          ),
        ),
      ),
      home: const NurseQueueScreen(),
    );
  }
}