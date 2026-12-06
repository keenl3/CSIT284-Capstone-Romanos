import 'package:flutter/material.dart';
import 'nurse_queue_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _nurseNameController = TextEditingController(text: 'Nurse on Duty');
  final _stationController = TextEditingController(text: 'Main Clinic Desk');

  static const Color graphite = Color(0xFF22252A);
  static const Color mistBlue = Color(0xFFCCDCEF);
  static const Color coralPink = Color(0xFFFF6674);

  @override
  void dispose() {
    _nurseNameController.dispose();
    _stationController.dispose();
    super.dispose();
  }

  void _enterQueue() {
    final nurseName = _nurseNameController.text.trim().isEmpty
        ? 'Nurse on Duty'
        : _nurseNameController.text.trim();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (ctx) => NurseQueueScreen(nurseName: nurseName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: const EdgeInsets.all(24),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: mistBlue, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: coralPink.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_hospital,
                      size: 48,
                      color: coralPink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Clinic Visit Log',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: graphite,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Nurse Desk Station Access',
                    style: TextStyle(
                      fontSize: 14,
                      color: graphite.withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _nurseNameController,
                    decoration: InputDecoration(
                      labelText: 'Nurse Name',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _stationController,
                    decoration: InputDecoration(
                      labelText: 'Clinic Station',
                      prefixIcon: const Icon(Icons.medical_services_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: coralPink,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _enterQueue,
                      icon: const Icon(Icons.login),
                      label: const Text(
                        'Open Clinic Queue',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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