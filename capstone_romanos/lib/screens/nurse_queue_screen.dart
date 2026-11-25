import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../firebase_url.dart';
import '../models/clinical_visit.dart';
import '../widgets/visit_card.dart';
import 'log_visit_screen.dart';

class NurseQueueScreen extends StatefulWidget {
  const NurseQueueScreen({super.key});

  @override
  State<NurseQueueScreen> createState() => _NurseQueueScreenState();
}

class _NurseQueueScreenState extends State<NurseQueueScreen> {
  List<ClinicVisit> _visits = [];
  bool _isLoading = true;

  static const Color graphite = Color(0xFF22252A);
  static const Color mistBlue = Color(0xFFCCDCEF);
  static const Color coralPink = Color(0xFFFF6674);

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  Future<void> _loadVisits() async {
    setState(() => _isLoading = true);
    final url = Uri.https(firebaseHost, 'clinic_visits.json');
    final response = await http.get(url);

    if (response.body == 'null') {
      setState(() {
        _visits = [];
        _isLoading = false;
      });
      return;
    }

    final Map<String, dynamic> extractedData = json.decode(response.body);
    final List<ClinicVisit> loadedVisits = [];
    extractedData.forEach((visitId, visitData) {
      loadedVisits.add(ClinicVisit.fromJson(visitId, visitData));
    });

    loadedVisits.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    setState(() {
      _visits = loadedVisits;
      _isLoading = false;
    });
  }


  Future<void> _toggleAttended(ClinicVisit visit) async {
    final newStatus = !visit.isAttended;
    setState(() {
      visit.isAttended = newStatus;
    });

    final url = Uri.https(firebaseHost, 'clinic_visits/${visit.id}.json');
    await http.patch(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'isAttended': newStatus}),
    );
  }


  Future<void> _deleteVisit(ClinicVisit visit) async {
    final index = _visits.indexOf(visit);
    setState(() {
      _visits.remove(visit);
    });

    final url = Uri.https(firebaseHost, 'clinic_visits/${visit.id}.json');
    final response = await http.delete(url);

    if (response.statusCode >= 400) {
      setState(() {
        _visits.insert(index, visit);
      });
    }
  }

  Future<void> _navigateToLogVisit() async {
    final didSave = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (ctx) => const LogVisitScreen()),
    );

    if (didSave == true) {
      _loadVisits();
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
        actions: [
          IconButton(
            onPressed: _loadVisits,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Queue',
          ),
        ],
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
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _visits.isEmpty
                        ? const Center(
                            child: Text('No clinic visits logged yet. Tap "Log Visit" to add one!'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 84),
                            itemCount: _visits.length,
                            itemBuilder: (ctx, index) {
                              final visit = _visits[index];
                              return Dismissible(
                                key: ValueKey(visit.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: coralPink,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(Icons.delete_outline, color: Colors.white),
                                ),
                                onDismissed: (_) => _deleteVisit(visit),
                                child: VisitCard(
                                  visit: visit,
                                  onToggleAttended: () => _toggleAttended(visit),
                                ),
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