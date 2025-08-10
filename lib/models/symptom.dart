class Symptom {
  final String icon;
  final String symptom;
  final List<String> related_specializations;

  Symptom({
    required this.icon,
    required this.symptom,
    required this.related_specializations,
  });

  factory Symptom.fromJson(Map<String, dynamic> json) {
    return Symptom(
      icon: json['icon'],
      symptom: json['symptom'],
      related_specializations: List<String>.from(json["related_specializations"]),
    );
  }
}
