import 'package:intl/intl.dart';

class ClinicalNotesModel {
  final int reportId;
  final int? previousReportId;
  final int userId;
  final int drId;
  final int appointmentId;
  final String? comment;
  final String? recommendedExercises;
  final String? recommendedTests;
  final int? subConditionId;
  final DateTime? createdDateTimeStamp;

  ClinicalNotesModel({
    required this.reportId,
    this.previousReportId,
    required this.userId,
    required this.drId,
    required this.appointmentId,
    this.comment,
    this.recommendedExercises,
    this.recommendedTests,
    this.subConditionId,
    this.createdDateTimeStamp,
  });

  String get createdAtLabel {
    if (createdDateTimeStamp == null) return '—';
    return DateFormat('d MMM yyyy').format(createdDateTimeStamp!);
  }

  factory ClinicalNotesModel.fromJson(Map<String, dynamic> json) {
    return ClinicalNotesModel(
      reportId: json['reportId'] as int,
      previousReportId: json['previousReportId'] as int?,
      userId: json['userId'] as int,
      drId: json['drId'] as int,
      appointmentId: json['appointmentId'] as int,
      comment: json['comment'] as String?,
      recommendedExercises: json['recommendedExercises'] as String?,
      recommendedTests: json['recommendedTests'] as String?,
      subConditionId: json['subConditionId'] as int?,
      createdDateTimeStamp: json['createdDateTimeStamp'] != null
          ? DateTime.tryParse(json['createdDateTimeStamp'].toString())
          : null,
    );
  }
}
