class LabAppointmentRequestModel {
  final int labId;
  final String testName;
  final String? description;
  final String mode;
  final String visitTime;
  final double amount;

  const LabAppointmentRequestModel({
    required this.labId,
    required this.testName,
    this.description,
    required this.mode,
    required this.visitTime,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
        'labId': labId,
        'testName': testName,
        'description': description,
        'mode': mode,
        'visitTime': visitTime,
        'amount': amount,
      };
}
