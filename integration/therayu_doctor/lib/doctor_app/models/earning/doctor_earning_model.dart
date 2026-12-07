import 'package:therayu_doctor/doctor_app/models/earning/graph_response_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/history_reponse_model.dart';

class DoctorEarningsModel {
  final GraphResponseModel earningGraph;
  final DoctorEarningsHistoryResponseModel history;

  DoctorEarningsModel({
    required this.earningGraph,
    required this.history,
  });

  factory DoctorEarningsModel.fromJson(Map<String, dynamic> json) {
    return DoctorEarningsModel(
      earningGraph:
      GraphResponseModel.fromJson(json['earningGraph']),
      history: DoctorEarningsHistoryResponseModel.fromJson(json['history']),
    );
  }
}