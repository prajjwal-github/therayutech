class PatientModel {
  final String? id;
  final String patientName;
  final String age;
  final String condition;
  final bool isNew;
  final String imageUrl;

  PatientModel({
    this.id,
    required this.patientName,
    required this.age,
    required this.condition,
    required this.isNew,
    required this.imageUrl,
  });
  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id']?.toString(),
      patientName: json['patientName']?.toString() ?? '',
      age: json['age']?.toString() ?? '',
      condition: json['condition']?.toString() ?? '',
      isNew: json['isNew'] as bool? ?? false,
      imageUrl: json['imageUrl']?.toString() ?? '',
    );
  }
}
