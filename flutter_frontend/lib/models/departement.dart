class Departement {
  int? codDept;
  String nomDept;

  Departement({
    this.codDept,
    required this.nomDept,
  });

  factory Departement.fromJson(Map<String, dynamic> json) {
    return Departement(
      codDept: json['codDept'],
      nomDept: json['nomDept'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codDept': codDept,
      'nomDept': nomDept,
    };
  }
}