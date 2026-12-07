import 'package:therayu_doctor/doctor_app/models/payment_status.dart';

class DoctorEarningsDTO {
  final DoctorEarningsGraphResponseDTO earningGraph;
  final DoctorEarningsHistoryResponseDTO history;

  DoctorEarningsDTO({
    required this.earningGraph,
    required this.history,
  });

  factory DoctorEarningsDTO.fromJson(Map<String, dynamic> json) {
    return DoctorEarningsDTO(
      earningGraph: DoctorEarningsGraphResponseDTO.fromJson(json['earningGraph']),
      history: DoctorEarningsHistoryResponseDTO.fromJson(json['history']),
    );
  }
}

class DoctorEarningsGraphResponseDTO {
  final String period;
  final List<DoctorEarningsGraphDataDTO> data;

  DoctorEarningsGraphResponseDTO({
    required this.period,
    required this.data,
  });

  factory DoctorEarningsGraphResponseDTO.fromJson(Map<String, dynamic> json) {
    return DoctorEarningsGraphResponseDTO(
      period: json['period'] ?? 'WEEKLY',
      data: (json['data'] as List?)
              ?.map((item) => DoctorEarningsGraphDataDTO.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class DoctorEarningsGraphDataDTO {
  final String label;
  final double amount;

  DoctorEarningsGraphDataDTO({
    required this.label,
    required this.amount,
  });

  factory DoctorEarningsGraphDataDTO.fromJson(Map<String, dynamic> json) {
    return DoctorEarningsGraphDataDTO(
      label: json['label'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}

class DoctorEarningsHistoryResponseDTO {
  final List<DoctorEarningsTransactionHistoryDTO> transactions;

  DoctorEarningsHistoryResponseDTO({
    required this.transactions,
  });

  factory DoctorEarningsHistoryResponseDTO.fromJson(Map<String, dynamic> json) {
    return DoctorEarningsHistoryResponseDTO(
      transactions: (json['transactions'] as List?)
              ?.map((item) => DoctorEarningsTransactionHistoryDTO.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class DoctorEarningsTransactionHistoryDTO {
  final String date;
  final String name;
  final double amount;
  final PaymentStatus status;

  DoctorEarningsTransactionHistoryDTO({
    required this.date,
    required this.name,
    required this.amount,
    required this.status,
  });

  factory DoctorEarningsTransactionHistoryDTO.fromJson(Map<String, dynamic> json) {
    return DoctorEarningsTransactionHistoryDTO(
      date: json['date'] ?? '',
      name: json['name'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      status: _parsePaymentStatus(json['status']),
    );
  }

  static PaymentStatus _parsePaymentStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'COMPLETED':
        return PaymentStatus.completed;
      case 'PENDING':
        return PaymentStatus.pending;
      case 'FAILED':
        return PaymentStatus.failed;
      case 'REFUNDED':
        return PaymentStatus.refunded;
      default:
        // Unknown/newer statuses degrade to pending rather than crashing.
        return PaymentStatus.pending;
    }
  }
}