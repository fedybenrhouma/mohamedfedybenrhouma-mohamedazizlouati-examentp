import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../models/departement.dart';
import '../models/classe.dart';
import '../models/etudiant.dart';
import 'absence_list_screen.dart';

class AbsenceManagementScreen extends StatefulWidget {
  const AbsenceManagementScreen({Key? key}) : super(key: key);

  @override
  State<AbsenceManagementScreen> createState() =>
      _AbsenceManagementScreenState();
}

class _AbsenceManagementScreenState extends State<AbsenceManagementScreen> {
  List<Departement> departements = [];
  List<Classe> classes = [];
  List<Etudiant> etudiants = [];

  Departement? selectedDepartement;
  Classe? selectedClasse;
  Etudiant? selectedEtudiant;

  bool isLoadingDept = true;
  bool isLoadingClasse = false;
  bool isLoadingEtudiant = false;

  @override
  void initState() {
    super.initState();
    loadDepartements();
  }

  Future<void> loadDepartements() async {
    setState(() => isLoadingDept = true);
    try {
      final data = await ApiService.getDepartements();
      setState(() {
        departements = data.map((e) => Departement.fromJson(e)).toList();
        isLoadingDept = false;
      });
    } catch (e) {
      setState(() => isLoadingDept = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading departments: $e')),
      );
    }
  }

  Future<void> loadClasses(int deptId) async {
    setState(() {
      isLoadingClasse = true;
      classes = [];
      etudiants = [];
      selectedClasse = null;
      selectedEtudiant = null;
    });

    try {
      final data = await ApiService.getClassesByDepartement(deptId);
      setState(() {
        classes = data.map((e) => Classe.fromJson(e)).toList();
        isLoadingClasse = false;
      });
    } catch (e) {
      setState(() => isLoadingClasse = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading classes: $e')),
      );
    }
  }

  Future<void> loadEtudiants(int classeId) async {
    setState(() {
      isLoadingEtudiant = true;
      etudiants = [];
      selectedEtudiant = null;
    });

    try {
      final data = await ApiService.getEtudiantsByClasse(classeId);
      setState(() {
        etudiants = data.map((e) => Etudiant.fromJson(e)).toList();
        isLoadingEtudiant = false;
      });
    } catch (e) {
      setState(() => isLoadingEtudiant = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading students: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absence Management'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Select Student',
              style: GoogleFonts.roboto(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
            SizedBox(height: 20),

            // Department Dropdown
            _buildSectionTitle('1. Select Department'),
            SizedBox(height: 8),
            isLoadingDept
                ? Center(child: CircularProgressIndicator())
                : _buildDepartementDropdown(),
            SizedBox(height: 20),

            // Class Dropdown
            if (selectedDepartement != null) ...[
              _buildSectionTitle('2. Select Class'),
              SizedBox(height: 8),
              isLoadingClasse
                  ? Center(child: CircularProgressIndicator())
                  : _buildClasseDropdown(),
              SizedBox(height: 20),
            ],

            // Student List
            if (selectedClasse != null) ...[
              _buildSectionTitle('3. Select Student'),
              SizedBox(height: 8),
              isLoadingEtudiant
                  ? Center(child: CircularProgressIndicator())
                  : Expanded(child: _buildEtudiantList()),
            ],

            // Selected Student Info
            if (selectedEtudiant != null) ...[
              SizedBox(height: 20),
              _buildSelectedStudentCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.roboto(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.grey[700],
      ),
    );
  }

  Widget _buildDepartementDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButton<Departement>(
        isExpanded: true,
        underline: SizedBox(),
        hint: Text('Choose a department'),
        value: selectedDepartement,
        items: departements.map((dept) {
          return DropdownMenuItem(
            value: dept,
            child: Text(dept.nomDept),
          );
        }).toList(),
        onChanged: (dept) {
          setState(() {
            selectedDepartement = dept;
          });
          if (dept != null) {
            loadClasses(dept.codDept!);
          }
        },
      ),
    );
  }

  Widget _buildClasseDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButton<Classe>(
        isExpanded: true,
        underline: SizedBox(),
        hint: Text('Choose a class'),
        value: selectedClasse,
        items: classes.map((classe) {
          return DropdownMenuItem(
            value: classe,
            child: Text('${classe.nomClass} (${classe.nbrEtud} students)'),
          );
        }).toList(),
        onChanged: (classe) {
          setState(() {
            selectedClasse = classe;
          });
          if (classe != null) {
            loadEtudiants(classe.codClass!);
          }
        },
      ),
    );
  }

  Widget _buildEtudiantList() {
    if (etudiants.isEmpty) {
      return Center(
        child: Text(
          'No students found',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: etudiants.length,
      itemBuilder: (context, index) {
        final etudiant = etudiants[index];
        final isSelected = selectedEtudiant?.nce == etudiant.nce;

        return Card(
          elevation: isSelected ? 4 : 1,
          color: isSelected ? Colors.purple[50] : Colors.white,
          margin: EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isSelected ? Colors.purple : Colors.grey[300],
              child: Text(
                etudiant.nom[0].toUpperCase(),
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              etudiant.fullName,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            subtitle: Text('NCE: ${etudiant.nce}'),
            trailing: isSelected
                ? Icon(Icons.check_circle, color: Colors.purple)
                : null,
            onTap: () {
              setState(() {
                selectedEtudiant = etudiant;
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildSelectedStudentCard() {
    return Card(
      elevation: 4,
      color: Colors.purple[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: Colors.purple, size: 30),
                SizedBox(width: 10),
                Text(
                  'Selected Student',
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            Divider(),
            Text('Name: ${selectedEtudiant!.fullName}',
                style: TextStyle(fontSize: 16)),
            Text('NCE: ${selectedEtudiant!.nce}',
                style: TextStyle(fontSize: 16)),
            Text('Class: ${selectedClasse!.nomClass}',
                style: TextStyle(fontSize: 16)),
            Text('Department: ${selectedDepartement!.nomDept}',
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AbsenceListScreen(
                        etudiant: selectedEtudiant!,
                      ),
                    ),
                  );
                },
                icon: Icon(Icons.event_busy),
                label: Text('Manage Absences'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
