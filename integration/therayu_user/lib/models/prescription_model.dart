class PrescriptionModel {
  final int id;
  final int? appointmentId;
  final String medicineName;
  final String dosage;
  final String frequency;
  final int durationDays;
  final String instructions;
  final String prescribedDate;

  PrescriptionModel({
    required this.id,
    this.appointmentId,
    required this.medicineName,
    required this.dosage,
    required this.frequency,
    required this.durationDays,
    required this.instructions,
    required this.prescribedDate,
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    return PrescriptionModel(
      id: json['id'] ?? 0,
      appointmentId: json['appointmentId'],
      medicineName: json['medicineName'] ?? '',
      dosage: json['dosage'] ?? '',
      frequency: json['frequency'] ?? '',
      durationDays: json['durationDays'] ?? 0,
      instructions: json['instructions'] ?? '',
      prescribedDate: json['prescribedDate'] ?? '',
    );
  }
}
