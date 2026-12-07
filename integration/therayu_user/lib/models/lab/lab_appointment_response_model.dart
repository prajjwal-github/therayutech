class LabAppointmentResponseModel {
  final int id;
  final int labId;
  final String labName;
  final String testName;
  final String? description;
  final String mode;
  final String visitTime;
  final double amount;
  final bool isActive;
  final String? createdAt;

  LabAppointmentResponseModel({
    required this.id,
    required this.labId,
    required this.labName,
    required this.testName,
    this.description,
    required this.mode,
    required this.visitTime,
    required this.amount,
    required this.isActive,
    this.createdAt,
  });

  factory LabAppointmentResponseModel.fromJson(Map<String, dynamic> json) {
    return LabAppointmentResponseModel(
      id: json['id'] ?? 0,
      labId: json['labId'] ?? 0,
      labName: json['labName'] ?? '',
      testName: json['testName'] ?? '',
      description: json['description'],
      mode: json['mode'] ?? '',
      visitTime: json['visitTime'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'],
    );
  }
}
