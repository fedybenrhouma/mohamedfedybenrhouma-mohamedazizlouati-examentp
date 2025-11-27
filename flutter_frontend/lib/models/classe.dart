import 'departement.dart';

class Classe {
  int? codClass;
  String nomClass;
  int? nbrEtud;
  Departement? departement;

  Classe({
    this.codClass,
    required this.nomClass,
    this.nbrEtud,
    this.departement,
  });

  factory Classe.fromJson(Map<String, dynamic> json) {
    return Classe(
      codClass: json['codClass'],
      nomClass: json['nomClass'],
      nbrEtud: json['nbrEtud'],
      departement: json['departement'] != null
          ? Departement.fromJson(json['departement'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codClass': codClass,
      'nomClass': nomClass,
      'nbrEtud': nbrEtud,
      'departement': departement?.toJson(),
    };
  }
}