class TransactionModel {
  final int id;
  final double amount;
  final String? transactionRef;
  final String? paymentMethod;
  final String? paymentStatus;
  final String? paymentReceiver;
  final DateTime? paymentDateTime;
  final String category; // DOCTOR, YOGA, LAB
  final String description;

  TransactionModel({
    required this.id,
    required this.amount,
    this.transactionRef,
    this.paymentMethod,
    this.paymentStatus,
    this.paymentReceiver,
    this.paymentDateTime,
    required this.category,
    required this.description,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      transactionRef: json['transactionRef'],
      paymentMethod: json['paymentMethod'],
      paymentStatus: json['paymentStatus'],
      paymentReceiver: json['paymentReceiver'],
      paymentDateTime: json['paymentDateTime'] != null
          ? DateTime.tryParse(json['paymentDateTime'])
          : null,
      category: json['category'] ?? '',
      description: json['description'] ?? '',
    );
  }

  bool get isSuccess => (paymentStatus ?? '').toUpperCase() == 'SUCCESS';
  bool get isPending => (paymentStatus ?? '').toUpperCase() == 'PENDING';
  bool get isFailed => (paymentStatus ?? '').toUpperCase() == 'FAILED';
}
