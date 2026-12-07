import 'package:therayu_doctor/doctor_app/models/report_document_model.dart';

abstract class ReportsState {}

class ReportsInitial extends ReportsState {}

class ReportsLoading extends ReportsState {}

class ReportsLoaded extends ReportsState {
  final List<ReportDocumentModel> allReports;
  final List<ReportDocumentModel> filteredReports;
  final int selectedTab;

  ReportsLoaded({
    required this.allReports,
    required this.filteredReports,
    required this.selectedTab,
  });

  ReportsLoaded copyWith({
    List<ReportDocumentModel>? allReports,
    List<ReportDocumentModel>? filteredReports,
    int? selectedTab,
  }) {
    return ReportsLoaded(
      allReports: allReports ?? this.allReports,
      filteredReports: filteredReports ?? this.filteredReports,
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }
}

class ReportsError extends ReportsState {
  final String message;
  ReportsError(this.message);
}
