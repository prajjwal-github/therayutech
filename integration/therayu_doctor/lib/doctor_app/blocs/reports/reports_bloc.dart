import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/reports/reports_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/reports/reports_state.dart';
import 'package:therayu_doctor/doctor_app/models/report_document_model.dart';
import 'package:therayu_doctor/services/report_document_service.dart';

class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  final ReportDocumentService _service = ReportDocumentService();

  ReportsBloc() : super(ReportsInitial()) {
    on<LoadReports>(_onLoad);
    on<FilterReports>(_onFilter);
    on<VerifyReport>(_onVerify);
    on<SearchReports>(_onSearch);
  }

  Future<void> _onLoad(LoadReports event, Emitter<ReportsState> emit) async {
    emit(ReportsLoading());
    try {
      final reports = await _service.fetchReports();
      emit(ReportsLoaded(
        allReports: reports,
        filteredReports: reports,
        selectedTab: 0,
      ));
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  void _onFilter(FilterReports event, Emitter<ReportsState> emit) {
    if (state is! ReportsLoaded) return;
    final current = state as ReportsLoaded;
    final filtered = _applyFilter(current.allReports, event.tabIndex);
    emit(current.copyWith(filteredReports: filtered, selectedTab: event.tabIndex));
  }

  Future<void> _onVerify(VerifyReport event, Emitter<ReportsState> emit) async {
    if (state is! ReportsLoaded) return;
    final current = state as ReportsLoaded;
    try {
      await _service.verifyReport(event.reportId);
      // Mark locally as verified
      final updated = current.allReports.map((r) {
        if (r.reportId == event.reportId) {
          return ReportDocumentModel(
            reportId: r.reportId,
            reportName: r.reportName,
            documentUrl: r.documentUrl,
            documentCategory: r.documentCategory,
            type: r.type,
            verifiedByDoctor: true,
            patientId: r.patientId,
            patientName: r.patientName,
            patientProfilePicUrl: r.patientProfilePicUrl,
          );
        }
        return r;
      }).toList();
      final filtered = _applyFilter(updated, current.selectedTab);
      emit(current.copyWith(allReports: updated, filteredReports: filtered));
    } catch (e) {
      emit(ReportsError('Could not verify report. Please try again.'));
    }
  }

  void _onSearch(SearchReports event, Emitter<ReportsState> emit) {
    if (state is! ReportsLoaded) return;
    final current = state as ReportsLoaded;
    final base = _applyFilter(current.allReports, current.selectedTab);
    if (event.query.isEmpty) {
      emit(current.copyWith(filteredReports: base));
      return;
    }
    final q = event.query.toLowerCase();
    final result = base.where((r) {
      return r.patientName.toLowerCase().contains(q) ||
          (r.displayType.toLowerCase().contains(q));
    }).toList();
    emit(current.copyWith(filteredReports: result));
  }

  List<ReportDocumentModel> _applyFilter(
      List<ReportDocumentModel> all, int tab) {
    switch (tab) {
      case 1:
        return all.where((r) => !r.verifiedByDoctor).toList();
      case 2:
        return all.where((r) => r.verifiedByDoctor).toList();
      default:
        return all;
    }
  }
}
