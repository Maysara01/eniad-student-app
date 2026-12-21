class TeachingModule {
  final String code;
  final String titre;
  final String filiere;
  final String description;
  final int volumeHeures;

  const TeachingModule({
    required this.code,
    required this.titre,
    required this.filiere,
    required this.description,
    required this.volumeHeures,
  });

  /// TP06 : construit un module depuis une entree du fichier modules.json.
  factory TeachingModule.fromJson(Map<String, dynamic> json) {
    return TeachingModule(
      code: json['code'] as String,
      titre: json['titre'] as String,
      filiere: json['filiere'] as String,
      description: json['description'] as String,
      volumeHeures: json['volumeHeures'] as int,
    );
  }
}
