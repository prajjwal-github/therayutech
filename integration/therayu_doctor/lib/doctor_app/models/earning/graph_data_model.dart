class GraphDataModel {
  final String label;
  final double amount;

  GraphDataModel({required this.label, required this.amount});

  factory GraphDataModel.fromJson(Map<String, dynamic> json) {
    return GraphDataModel(
      label: json['label'],
      amount: (json['amount'] as num).toDouble(),
    );
  }
}
