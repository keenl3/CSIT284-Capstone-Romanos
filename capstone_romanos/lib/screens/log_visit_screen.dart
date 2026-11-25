import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../firebase_url.dart';

class LogVisitScreen extends StatefulWidget {
  const LogVisitScreen({super.key});

  @override
  State<LogVisitScreen> createState() => _LogVisitScreenState();
}

class _LogVisitScreenState extends State<LogVisitScreen> {
  final _studentIdController = TextEditingController();
  final _studentNameController = TextEditingController();
  final _symptomController = TextEditingController();
  bool _isSaving = false;

  Future<void> _submitVisit() async {
    if (_studentIdController.text.trim().isEmpty ||
        _studentNameController.text.trim().isEmpty ||
        _symptomController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill out all fields.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final url = Uri.https(firebaseHost, 'clinic_visits.json');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'studentId': _studentIdController.text.trim(),
        'studentName': _studentNameController.text.trim(),
        'symptom': _symptomController.text.trim(),
        'timestamp': DateTime.now().toIso8601String(),
        'isAttended': false,
      }),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      Navigator.of(context).pop(true); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save visit. Check database rules.')),
      );
    }
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _studentNameController.dispose();
    _symptomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log Clinic Visit')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFCCDCEF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Student Check-In',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF22252A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter your details below to join the clinic queue.',
                    style: TextStyle(
                      color: const Color(0xFF22252A).withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _studentIdController,
                    decoration: const InputDecoration(
                      labelText: 'Student ID',
                      hintText: 'e.g., 2026-00111',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _studentNameController,
                    decoration: const InputDecoration(
                      labelText: 'Student Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _symptomController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Symptom',
                      hintText: 'e.g., Headache, fever, sprained ankle',
                      prefixIcon: Icon(Icons.healing_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _submitVisit,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(_isSaving ? 'Saving...' : 'Submit Visit'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}