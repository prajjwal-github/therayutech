class EnrollmentModel {
  final int id;
  final int userId;
  final int sessionId;
  final DateTime enrollmentDate;
  final String sessionStatus;
  final int? transactionId;

  EnrollmentModel({
    required this.id,
    required this.userId,
    required this.sessionId,
    required this.enrollmentDate,
    required this.sessionStatus,
    this.transactionId,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    return EnrollmentModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      sessionId: json['sessionId'] ?? 0,
      enrollmentDate: DateTime.tryParse(json['enrollmentDate'] ?? '') ?? DateTime.now(),
      sessionStatus: json['sessionStatus'] ?? '',
      transactionId: json['transactionId'],
    );
  }
}
