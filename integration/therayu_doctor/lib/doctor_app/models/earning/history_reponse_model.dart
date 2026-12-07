import 'transaction_history_model.dart';

class DoctorEarningsHistoryResponseModel {
  final List<TransactionHistoryModel> transactions;

  DoctorEarningsHistoryResponseModel({
    required this.transactions,
  });

  factory DoctorEarningsHistoryResponseModel.fromJson(
      Map<String, dynamic> json) {
    return DoctorEarningsHistoryResponseModel(
      transactions: (json['transactions'] as List)
          .map((e) => TransactionHistoryModel.fromJson(e))
          .toList(),
    );
  }
}