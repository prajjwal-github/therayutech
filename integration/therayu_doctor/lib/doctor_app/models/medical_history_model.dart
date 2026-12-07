class ReportInfo {
  final int? reportId;
  final String reportName;
  final String? documentUrl;
  final String? reportDate;

  ReportInfo({
    this.reportId,
    required this.reportName,
    this.documentUrl,
    this.reportDate,
  });

  factory ReportInfo.fromJson(Map<String, dynamic> json) {
    return ReportInfo(
      reportId: json['reportId'],
      reportName: json['reportName'] ?? '',
      documentUrl: json['documentUrl'],
      reportDate: json['reportDate'],
    );
  }
}

class MedicalHistoryModel {
  final String? primaryIssue;
  final String? associatedCondition;
  final String? surgicalHistory;
  final String? familyDisease;
  final List<String> lifestyleFactors;
  final List<ReportInfo> reports;

  MedicalHistoryModel({
    this.primaryIssue,
    this.associatedCondition,
    this.surgicalHistory,
    this.familyDisease,
    required this.lifestyleFactors,
    required this.reports,
  });

  factory MedicalHistoryModel.fromJson(Map<String, dynamic> json) {
    return MedicalHistoryModel(
      primaryIssue: json['primaryIssue'],
      associatedCondition: json['associatedCondition'],
      surgicalHistory: json['surgicalHistory'],
      familyDisease: json['familyDisease'],
      lifestyleFactors: List<String>.from(json['lifestyleFactors'] ?? []),
      reports: (json['reports'] as List? ?? [])
          .map((e) => ReportInfo.fromJson(e))
          .toList(),
    );
  }
}
