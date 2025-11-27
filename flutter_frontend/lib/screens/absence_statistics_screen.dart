import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../models/etudiant.dart';
import 'absence_chart_screen.dart';

class AbsenceStatisticsScreen extends StatefulWidget {
  final Etudiant etudiant;

  const AbsenceStatisticsScreen({Key? key, required this.etudiant})
      : super(key: key);

  @override
  State<AbsenceStatisticsScreen> createState() =>
      _AbsenceStatisticsScreenState();
}

class _AbsenceStatisticsScreenState extends State<AbsenceStatisticsScreen> {
  Map<String, dynamic>? statisticsData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    setState(() => isLoading = true);
    try {
      final data = await ApiService.getAbsenceStatistics(widget.etudiant.nce!);
      setState(() {
        statisticsData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading statistics: $e')),
      );
    }
  }

  double _getTotalHours() {
    if (statisticsData == null || statisticsData!['statistics'] == null) {
      return 0.0;
    }
    
    double total = 0.0;
    for (var stat in statisticsData!['statistics']) {
      total += (stat[1] as num).toDouble();
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absence Statistics'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          if (!isLoading && statisticsData != null)
            IconButton(
              icon: Icon(Icons.show_chart),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AbsenceChartScreen(
                      etudiant: widget.etudiant,
                      statistics: statisticsData!['statistics'],
                    ),
                  ),
                );
              },
              tooltip: 'View Chart',
            ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : statisticsData == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No data available'),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Student Info Card
                      Card(
                        elevation: 4,
                        color: Colors.purple[50],
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.person,
                                      color: Colors.purple, size: 30),
                                  SizedBox(width: 10),
                                  Text(
                                    'Student Information',
                                    style: GoogleFonts.roboto(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.purple,
                                    ),
                                  ),
                                ],
                              ),
                              Divider(),
                              _buildInfoRow('Name', widget.etudiant.fullName),
                              _buildInfoRow(
                                  'NCE', widget.etudiant.nce.toString()),
                              _buildInfoRow('Class',
                                  widget.etudiant.classe?.nomClass ?? 'N/A'),
                              _buildInfoRow(
                                  'Department',
                                  widget.etudiant.classe?.departement
                                          ?.nomDept ??
                                      'N/A'),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 24),

                      // Total Hours Card
                      Card(
                        elevation: 4,
                        color: Colors.orange[50],
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Row(
                            children: [
                              Icon(Icons.access_time,
                                  color: Colors.orange, size: 40),
                              SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Absences',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  Text(
                                    '${_getTotalHours()} hours',
                                    style: GoogleFonts.roboto(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 24),

                      // Statistics by Subject
                      Text(
                        'Absences by Subject',
                        style: GoogleFonts.roboto(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                      SizedBox(height: 12),

                      // Statistics Table
                      if (statisticsData!['statistics'] == null ||
                          (statisticsData!['statistics'] as List).isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Text(
                              'No absences recorded',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        )
                      else
                        _buildStatisticsTable(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          Text(
            value,
            style: TextStyle(color: Colors.grey[800]),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsTable() {
    final stats = statisticsData!['statistics'] as List;
    final totalHours = _getTotalHours();

    return Card(
      elevation: 2,
      child: Column(
        children: [
          // Table Header
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Subject',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Total Hours',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Percentage',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Table Rows
          ...stats.asMap().entries.map((entry) {
            final index = entry.key;
            final stat = entry.value;
            final subject = stat[0] as String;
            final hours = (stat[1] as num).toDouble();
            final percentage = totalHours > 0 ? (hours / totalHours * 100) : 0;

            return Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: index.isEven ? Colors.grey[50] : Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      subject,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '$hours',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${percentage.toStringAsFixed(1)}%',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}