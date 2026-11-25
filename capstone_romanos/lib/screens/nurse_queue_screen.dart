import 'package:flutter/material.dart';
import '../models/clinical_visit.dart'; // Keep as clinic_visit.dart if that is your filename
import '../widgets/visit_card.dart';
import 'log_visit_screen.dart';

class NurseQueueScreen extends StatefulWidget {
  const NurseQueueScreen({super.key});

  @override
  State<NurseQueueScreen> createState() => _NurseQueueScreenState();
}

class _NurseQueueScreenState extends State<NurseQueueScreen> {
  final List<ClinicVisit> _visits = List.of(dummyClinicVisits);

  static const Color graphite = Color(0xFF22252A);
  static const Color mistBlue = Color(0xFFCCDCEF);
  static const Color coralPink = Color(0xFFFF6674);

  Future<void> _navigateToLogVisit() async {
    final newVisit = await Navigator.of(context).push<ClinicVisit>(
      MaterialPageRoute(builder: (ctx) => const LogVisitScreen()),
    );

    if (newVisit != null) {
      setState(() {
        _visits.insert(0, newVisit);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final waitingCount = _visits.where((v) => !v.isAttended).length;
    final attendedCount = _visits.where((v) => v.isAttended).length;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.local_hospital, color: coralPink),
            SizedBox(width: 10),
            Text('Clinic Visit Queue'),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: mistBlue.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Visits: ${_visits.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: graphite,
                      ),
                    ),
                    Row(
                      children: [
                        _StatusChip(
                          label: 'Waiting: $waitingCount',
                          backgroundColor: coralPink,
                          textColor: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        _StatusChip(
                          label: 'Attended: $attendedCount',
                          backgroundColor: mistBlue,
                          textColor: graphite,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 84),
                  itemCount: _visits.length,
                  itemBuilder: (ctx, index) {
                    final visit = _visits[index];
                    return VisitCard(
                      visit: visit,
                      onToggleAttended: () {
                        setState(() {
                          visit.isAttended = !visit.isAttended;
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToLogVisit,
        icon: const Icon(Icons.add),
        label: const Text(
          'Log Visit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}