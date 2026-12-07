class MedicalReportModel {
  final int? id;
  final String type;
  final String reportedBy;
  final DateTime? date;
  final String? file;
  final String? documentCategory;
  final bool? verifiedByDoctor;

  MedicalReportModel({
    this.id,
    required this.type,
    required this.reportedBy,
    this.date,
    this.file,
    this.documentCategory,
    this.verifiedByDoctor,
  });

  factory MedicalReportModel.fromJson(Map<String, dynamic> json) {
    return MedicalReportModel(
      id: json['id'] as int?,
      type: json['type'] as String? ?? json['reportName'] as String? ?? '',
      reportedBy: (json['verifiedByDoctor'] as bool? ?? false)
          ? 'Verified by Doctor'
          : 'Pending Verification',
      date: json['reportDate'] != null
          ? DateTime.tryParse(json['reportDate'] as String)
          : null,
      file: json['documentUrl'] as String?,
      documentCategory: json['documentCategory'] as String?,
      verifiedByDoctor: json['verifiedByDoctor'] as bool?,
    );
  }
}
