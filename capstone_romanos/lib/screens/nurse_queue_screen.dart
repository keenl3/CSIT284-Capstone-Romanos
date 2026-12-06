import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../firebase_url.dart';
import '../models/clinical_visit.dart';
import '../widgets/visit_card.dart';
import 'log_visit_screen.dart';
import 'welcome_screen.dart';



class NurseQueueScreen extends StatefulWidget {
  const NurseQueueScreen({super.key, this.nurseName = 'Nurse on Duty',});
  final String nurseName;
  @override
  State<NurseQueueScreen> createState() => _NurseQueueScreenState();
}

class _NurseQueueScreenState extends State<NurseQueueScreen> {
  List<ClinicVisit> _visits = [];
  bool _isLoading = true;

  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static const Color graphite = Color(0xFF22252A);
  static const Color mistBlue = Color(0xFFCCDCEF);
  static const Color coralPink = Color(0xFFFF6674);

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  Future<void> _seedDummyVisits() async {
    final url = Uri.https(firebaseHost, 'clinic_visits.json');
    for (final visit in dummyClinicVisits) {
      await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(visit.toJson()),
      );
    }
  }

  Future<void> _loadVisits() async {
    setState(() => _isLoading = true);
    final url = Uri.https(firebaseHost, 'clinic_visits.json');
    final response = await http.get(url);

    if (response.body == 'null') {
      await _seedDummyVisits();
      return _loadVisits();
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

  Future<void> _clearAttendedVisits() async {
    final attended = _visits.where((v) => v.isAttended).toList();
    if (attended.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Attended Visits?'),
        content: Text('Remove all ${attended.length} attended visit(s) from the log?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: coralPink),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    for (final visit in attended) {
      final url = Uri.https(firebaseHost, 'clinic_visits/${visit.id}.json');
      await http.delete(url);
    }
    await _loadVisits();
  }

  Future<void> _navigateToLogVisit() async {
    final didSave = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (ctx) => const LogVisitScreen()),
    );

    if (didSave == true) {
      _loadVisits();
    }
  }

  Future<void> _editVisitDialog(ClinicVisit visit) async {
    final idController = TextEditingController(text: visit.studentId);
    final nameController = TextEditingController(text: visit.studentName);
    final symptomController = TextEditingController(text: visit.symptom);

    final didSave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Visit Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: idController,
              decoration: const InputDecoration(labelText: 'Student ID'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Student Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: symptomController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Symptom'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (idController.text.trim().isEmpty ||
                  nameController.text.trim().isEmpty ||
                  symptomController.text.trim().isEmpty) {
                return;
              }
              Navigator.of(ctx).pop(true);
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );

    if (didSave == true) {
      setState(() {
        visit.studentId = idController.text.trim();
        visit.studentName = nameController.text.trim();
        visit.symptom = symptomController.text.trim();
      });

      final url = Uri.https(firebaseHost, 'clinic_visits/${visit.id}.json');
      await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'studentId': visit.studentId,
          'studentName': visit.studentName,
          'symptom': visit.symptom,
        }),
      );
    }

    idController.dispose();
    nameController.dispose();
    symptomController.dispose();
  }

Widget _buildVisitList(List<ClinicVisit> visits, String emptyMessage) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (visits.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: TextStyle(color: graphite.withValues(alpha: 0.7)),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 84),
      itemCount: visits.length,
      itemBuilder: (ctx, index) {
        final visit = visits[index];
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
            onTap: () => _editVisitDialog(visit),
          ),
        );
      },
    );
  }

  
  @override
  Widget build(BuildContext context) {

    final filteredVisits = _visits.where((v) {
    final query = _searchQuery.toLowerCase();
      return v.studentName.toLowerCase().contains(query) ||
          v.studentId.toLowerCase().contains(query);
    }).toList();
    
    final waitingVisits = filteredVisits.where((v) => !v.isAttended).toList();
    final attendedVisits = filteredVisits.where((v) => v.isAttended).toList();


  return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Icon(Icons.local_hospital, color: coralPink),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Clinic Visit Queue'),
                  Text(
                    'Active: ${widget.nurseName}',
                    style: TextStyle(fontSize: 12, color: mistBlue),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            if (attendedVisits.isNotEmpty)
              IconButton(
                onPressed: _clearAttendedVisits,
                icon: const Icon(Icons.delete_sweep_outlined),
                tooltip: 'Clear Attended Visits',
              ),
            IconButton(
              onPressed: _loadVisits,
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh Queue',
            ),
            IconButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (ctx) => const WelcomeScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.logout),
              tooltip: 'Switch Nurse / Station',
            ),
          ],
          bottom: TabBar(
            indicatorColor: coralPink,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: mistBlue,
            tabs: [
              Tab(
                icon: const Icon(Icons.pending_actions),
                text: 'In Queue (${waitingVisits.length})',
              ),
              Tab(
                icon: const Icon(Icons.check_circle_outline),
                text: 'Attended (${attendedVisits.length})',
              ),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by Student Name or ID...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: mistBlue),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildVisitList(
                        waitingVisits,
                        'No matching students in queue.',
                      ),
                      _buildVisitList(
                        attendedVisits,
                        'No matching attended visits.',
                      ),
                    ],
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
      ),
  );
  }
}