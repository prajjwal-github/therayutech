import 'package:therayu_doctor/doctor_app/models/earning/graph_data_model.dart';

class GraphResponseModel {
  final String period;
  final List<GraphDataModel> data;

  GraphResponseModel({
    required this.period,
    required this.data,
  });

  factory GraphResponseModel.fromJson(Map<String, dynamic> json) {
    return GraphResponseModel(
      period: json['period'],
      data: (json['data'] as List)
          .map((e) => GraphDataModel.fromJson(e))
          .toList(),
    );
  }
}