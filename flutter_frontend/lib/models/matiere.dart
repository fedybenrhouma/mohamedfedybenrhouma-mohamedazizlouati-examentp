class Matiere {
  int? codMat;
  String intMat;
  String? description;

  Matiere({
    this.codMat,
    required this.intMat,
    this.description,
  });

  factory Matiere.fromJson(Map<String, dynamic> json) {
    return Matiere(
      codMat: json['codMat'],
      intMat: json['intMat'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codMat': codMat,
      'intMat': intMat,
      'description': description,
    };
  }
}