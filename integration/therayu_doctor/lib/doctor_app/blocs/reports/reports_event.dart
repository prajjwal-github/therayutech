abstract class ReportsEvent {}

class LoadReports extends ReportsEvent {}

class FilterReports extends ReportsEvent {
  final int tabIndex; // 0=all, 1=unseen, 2=seen
  FilterReports(this.tabIndex);
}

class VerifyReport extends ReportsEvent {
  final int reportId;
  VerifyReport(this.reportId);
}

class SearchReports extends ReportsEvent {
  final String query;
  SearchReports(this.query);
}
