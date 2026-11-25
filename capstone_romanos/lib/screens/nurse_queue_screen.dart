import 'package:flutter/material.dart';
import 'package:capstone_romanos/models/clinical_visit.dart';
import '../widgets/visit_card.dart';
import 'log_visit_screen.dart';
class NurseQueueScreen extends StatefulWidget {
 const NurseQueueScreen({super.key});
 @override
 State<NurseQueueScreen> createState() => _NurseQueueScreenState();
}
class _NurseQueueScreenState extends State<NurseQueueScreen> {
 final List<ClinicVisit> _visits = List.of(dummyClinicVisits);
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
            Icon(Icons.local_hospital, color: Color(0xFFDF855D)),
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
                  color: const Color(0xFFBECFD4).withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Visits: ${_visits.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF242329),
                      ),
                    ),
                    Row(
                      children: [
                        _StatusChip(
                          label: 'Waiting: $waitingCount',
                          color: const Color(0xFFDF855D),
                        ),
                        const SizedBox(width: 8),
                        _StatusChip(
                          label: 'Attended: $attendedCount',
                          color: const Color(0xFFBECFD4),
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