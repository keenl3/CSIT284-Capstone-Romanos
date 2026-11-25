import 'package:flutter/material.dart';
import 'screens/nurse_queue_screen.dart';

void main() {
  runApp(const ClinicVisitApp());
}

class ClinicVisitApp extends StatelessWidget {
  const ClinicVisitApp({super.key});

static const Color graphite = Color(0xFF22252A);
  static const Color mistBlue = Color(0xFFCCDCEF);
  static const Color coralPink = Color(0xFFFF6674);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Clinic Visit Log',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: coralPink,
          primary: graphite,
          secondary: coralPink,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: graphite,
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
          backgroundColor: coralPink,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: coralPink,
            foregroundColor: Colors.white,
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
            borderSide: const BorderSide(color: mistBlue),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: mistBlue),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: coralPink, width: 2),
          ),
        ),
      ),
      home: const NurseQueueScreen(),
    );
  }
}