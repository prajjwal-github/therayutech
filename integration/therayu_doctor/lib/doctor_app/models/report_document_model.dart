class ReportDocumentModel {
  final int reportId;
  final String? reportName;
  final String? documentUrl;
  final String? documentCategory;
  final String? type;
  final bool verifiedByDoctor;
  final int patientId;
  final String patientName;
  final String? patientProfilePicUrl;

  ReportDocumentModel({
    required this.reportId,
    this.reportName,
    this.documentUrl,
    this.documentCategory,
    this.type,
    required this.verifiedByDoctor,
    required this.patientId,
    required this.patientName,
    this.patientProfilePicUrl,
  });

  factory ReportDocumentModel.fromJson(Map<String, dynamic> json) {
    return ReportDocumentModel(
      reportId: json['reportId'] ?? 0,
      reportName: json['reportName'],
      documentUrl: json['documentUrl'],
      documentCategory: json['documentCategory'],
      type: json['type'],
      verifiedByDoctor: json['verifiedByDoctor'] ?? false,
      patientId: json['patientId'] ?? 0,
      patientName: json['patientName'] ?? '',
      patientProfilePicUrl: json['patientProfilePicUrl'],
    );
  }

  String get displayType => type ?? reportName ?? 'Document';
}
