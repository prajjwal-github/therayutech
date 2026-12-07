class TransactionHistoryModel {
  final DateTime date;
  final String name;
  final double amount;
  final String status;

  TransactionHistoryModel({
    required this.date,
    required this.name,
    required this.amount,
    required this.status,
  });

  factory TransactionHistoryModel.fromJson(Map<String, dynamic> json) {
    return TransactionHistoryModel(
      date: DateTime.parse(json['date']),
      name: json['name'],
      amount: (json['amount'] as num).toDouble(),
      status: json['status'],
    );
  }
}
