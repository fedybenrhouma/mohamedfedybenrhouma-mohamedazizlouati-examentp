import 'etudiant.dart';
import 'matiere.dart';

class Absence {
  int? id;
  Etudiant? etudiant;
  Matiere? matiere;
  String? dateA;
  double nha;

  Absence({
    this.id,
    this.etudiant,
    this.matiere,
    this.dateA,
    required this.nha,
  });

  factory Absence.fromJson(Map<String, dynamic> json) {
    return Absence(
      id: json['id'],
      etudiant:
          json['etudiant'] != null ? Etudiant.fromJson(json['etudiant']) : null,
      matiere: json['matiere'] != null ? Matiere.fromJson(json['matiere']) : null,
      dateA: json['dateA'],
      nha: json['nha']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'etudiant': etudiant?.toJson(),
      'matiere': matiere?.toJson(),
      'dateA': dateA,
      'nha': nha,
    };
  }
}