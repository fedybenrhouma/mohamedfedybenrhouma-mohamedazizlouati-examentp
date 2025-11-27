import 'classe.dart';

class Etudiant {
  int? nce;
  String nom;
  String prenom;
  String? dateNais;
  String? lieuNais;
  Classe? classe;

  Etudiant({
    this.nce,
    required this.nom,
    required this.prenom,
    this.dateNais,
    this.lieuNais,
    this.classe,
  });

  factory Etudiant.fromJson(Map<String, dynamic> json) {
    return Etudiant(
      nce: json['nce'],
      nom: json['nom'],
      prenom: json['prenom'],
      dateNais: json['dateNais'],
      lieuNais: json['lieuNais'],
      classe: json['classe'] != null ? Classe.fromJson(json['classe']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nce': nce,
      'nom': nom,
      'prenom': prenom,
      'dateNais': dateNais,
      'lieuNais': lieuNais,
      'classe': classe?.toJson(),
    };
  }

  String get fullName => '$nom $prenom';
}