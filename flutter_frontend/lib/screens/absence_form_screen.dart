import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../models/etudiant.dart';
import '../models/absence.dart';
import '../models/matiere.dart';

class AbsenceFormScreen extends StatefulWidget {
  final Etudiant etudiant;
  final Absence? absence; // null for add, populated for edit

  const AbsenceFormScreen({
    Key? key,
    required this.etudiant,
    this.absence,
  }) : super(key: key);

  @override
  State<AbsenceFormScreen> createState() => _AbsenceFormScreenState();
}

class _AbsenceFormScreenState extends State<AbsenceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  List<Matiere> matieres = [];
  Matiere? selectedMatiere;
  DateTime selectedDate = DateTime.now();
  final _hoursController = TextEditingController();
  
  bool isLoading = false;
  bool isLoadingMatieres = true;

  @override
  void initState() {
    super.initState();
    loadMatieres();
    
    // If editing, populate fields
    if (widget.absence != null) {
      _hoursController.text = widget.absence!.nha.toString();
      if (widget.absence!.dateA != null) {
        try {
          selectedDate = DateTime.parse(widget.absence!.dateA!);
        } catch (e) {
          print('Error parsing date: $e');
        }
      }
    }
  }

  @override
  void dispose() {
    _hoursController.dispose();
    super.dispose();
  }

  Future<void> loadMatieres() async {
    setState(() => isLoadingMatieres = true);
    try {
      final data = await ApiService.getMatieres();
      setState(() {
        matieres = data.map((e) => Matiere.fromJson(e)).toList();
        isLoadingMatieres = false;
        
        // If editing, select the matiere
        if (widget.absence != null) {
          selectedMatiere = matieres.firstWhere(
            (m) => m.codMat == widget.absence!.matiere?.codMat,
            orElse: () => matieres.first,
          );
        }
      });
    } catch (e) {
      setState(() => isLoadingMatieres = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading subjects: $e')),
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _saveAbsence() async {
    if (_formKey.currentState!.validate() && selectedMatiere != null) {
      setState(() => isLoading = true);

      try {
        final absenceData = {
          'etudiant': {'nce': widget.etudiant.nce},
          'matiere': {'codMat': selectedMatiere!.codMat},
          'dateA': _formatDate(selectedDate),
          'nha': double.parse(_hoursController.text),
        };

        if (widget.absence == null) {
          // Create new absence
          await ApiService.createAbsence(absenceData);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Absence added successfully'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          // Update existing absence
          await ApiService.updateAbsence(widget.absence!.id!, absenceData);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Absence updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }

        Navigator.pop(context, true); // Return true to indicate success
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving absence: $e')),
        );
      } finally {
        setState(() => isLoading = false);
      }
    } else if (selectedMatiere == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a subject')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.absence != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Absence' : 'Add Absence'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: isLoadingMatieres
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Student Info
                    Card(
                      color: Colors.purple[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Student Information',
                              style: GoogleFonts.roboto(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                            ),
                            Divider(),
                            Text('Name: ${widget.etudiant.fullName}'),
                            Text('NCE: ${widget.etudiant.nce}'),
                            Text('Class: ${widget.etudiant.classe?.nomClass ?? "N/A"}'),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Subject Selection
                    Text(
                      'Subject',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButton<Matiere>(
                        isExpanded: true,
                        underline: SizedBox(),
                        hint: Text('Select a subject'),
                        value: selectedMatiere,
                        items: matieres.map((matiere) {
                          return DropdownMenuItem(
                            value: matiere,
                            child: Text('${matiere.intMat} - ${matiere.description ?? ""}'),
                          );
                        }).toList(),
                        onChanged: (matiere) {
                          setState(() {
                            selectedMatiere = matiere;
                          });
                        },
                      ),
                    ),
                    SizedBox(height: 24),

                    // Date Selection
                    Text(
                      'Date',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8),
                    InkWell(
                      onTap: () => _selectDate(context),
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, color: Colors.purple),
                            SizedBox(width: 16),
                            Text(
                              _formatDate(selectedDate),
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Hours Input
                    Text(
                      'Number of Hours',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _hoursController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        hintText: 'Enter hours (e.g., 1.5)',
                        prefixIcon: Icon(Icons.access_time, color: Colors.purple),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.purple, width: 2),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter number of hours';
                        }
                        final hours = double.tryParse(value);
                        if (hours == null || hours <= 0) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 40),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _saveAbsence,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text(
                                isEdit ? 'Update Absence' : 'Add Absence',
                                style: GoogleFonts.roboto(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}