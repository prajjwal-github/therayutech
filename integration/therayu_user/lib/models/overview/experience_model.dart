class ExperienceModel {
  final String position;
  final String start; // date or year only
  final String end;
  final String companyName;

  ExperienceModel({
    required this.position,
    required this.start,
    required this.end,
    required this.companyName,
  });

  factory ExperienceModel.fromJson(Map<String, dynamic> json) {
    return ExperienceModel(
      position: json['position'] as String? ?? '',
      start: json['start'] as String? ?? '',
      end: json['end'] as String? ?? '',
      companyName: json['companyName'] as String? ?? '',
    );
  }
}
