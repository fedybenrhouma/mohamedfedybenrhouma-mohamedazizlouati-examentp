import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../models/etudiant.dart';
import '../models/absence.dart';
import '../models/matiere.dart';
import 'absence_form_screen.dart';
import 'absence_statistics_screen.dart';

class AbsenceListScreen extends StatefulWidget {
  final Etudiant etudiant;

  const AbsenceListScreen({Key? key, required this.etudiant}) : super(key: key);

  @override
  State<AbsenceListScreen> createState() => _AbsenceListScreenState();
}

class _AbsenceListScreenState extends State<AbsenceListScreen> {
  List<Absence> absences = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAbsences();
  }

  Future<void> loadAbsences() async {
    setState(() => isLoading = true);
    try {
      final data = await ApiService.getAbsencesByEtudiant(widget.etudiant.nce!);
      setState(() {
        absences = data.map((e) => Absence.fromJson(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading absences: $e')),
      );
    }
  }

  Future<void> deleteAbsence(int id) async {
    try {
      await ApiService.deleteAbsence(id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Absence deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
      loadAbsences();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting absence: $e')),
      );
    }
  }

  void confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Delete'),
        content: Text('Are you sure you want to delete this absence?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              deleteAbsence(id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absences'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AbsenceStatisticsScreen(etudiant: widget.etudiant),
                ),
              );
            },
            tooltip: 'View Statistics',
          ),
        ],
      ),
      body: Column(
        children: [
          // Student Info Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            color: Colors.purple[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.etudiant.fullName,
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'NCE: ${widget.etudiant.nce} | Class: ${widget.etudiant.classe?.nomClass ?? "N/A"}',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
          ),

          // Absences List
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : absences.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.event_available,
                                size: 80, color: Colors.grey[300]),
                            SizedBox(height: 16),
                            Text(
                              'No absences recorded',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadAbsences,
                        child: ListView.builder(
                          padding: EdgeInsets.all(16),
                          itemCount: absences.length,
                          itemBuilder: (context, index) {
                            final absence = absences[index];
                            return Card(
                              elevation: 2,
                              margin: EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.orange,
                                  child: Text(
                                    '${absence.nha}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  absence.matiere?.intMat ?? 'Unknown',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 4),
                                    Text('Date: ${absence.dateA ?? "N/A"}'),
                                    Text('Hours: ${absence.nha}h'),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                AbsenceFormScreen(
                                              etudiant: widget.etudiant,
                                              absence: absence,
                                            ),
                                          ),
                                        );
                                        if (result == true) {
                                          loadAbsences();
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.delete, color: Colors.red),
                                      onPressed: () =>
                                          confirmDelete(absence.id!),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AbsenceFormScreen(etudiant: widget.etudiant),
            ),
          );
          if (result == true) {
            loadAbsences();
          }
        },
        icon: Icon(Icons.add),
        label: Text('Add Absence'),
        backgroundColor: Colors.purple,
      ),
    );
  }
}