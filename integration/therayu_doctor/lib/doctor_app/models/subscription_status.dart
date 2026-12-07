/// Mirrors the backend's SubscriptionStatusDTO (doctor/dtos/SubscriptionStatusDTO.java).
class SubscriptionStatus {
  final bool subscribed;
  final String status; // NONE, CREATED, ACTIVE, PAUSED, HALTED, CANCELLED, COMPLETED
  final DateTime? currentPeriodEnd;
  final bool cancelRequested;
  final double commissionPercent;
  final int subscriptionAmountPaise;
  final int subscriptionIntervalMonths;
  final bool checkoutAvailable;

  const SubscriptionStatus({
    required this.subscribed,
    required this.status,
    this.currentPeriodEnd,
    required this.cancelRequested,
    required this.commissionPercent,
    required this.subscriptionAmountPaise,
    required this.subscriptionIntervalMonths,
    required this.checkoutAvailable,
  });

  double get subscriptionAmountRupees => subscriptionAmountPaise / 100;

  factory SubscriptionStatus.fromJson(Map<String, dynamic> json) {
    return SubscriptionStatus(
      subscribed: json['subscribed'] as bool? ?? false,
      status: json['status'] as String? ?? 'NONE',
      currentPeriodEnd: json['currentPeriodEnd'] != null
          ? DateTime.tryParse(json['currentPeriodEnd'].toString())
          : null,
      cancelRequested: json['cancelRequested'] as bool? ?? false,
      commissionPercent:
          (json['commissionPercent'] as num?)?.toDouble() ?? 0,
      subscriptionAmountPaise:
          (json['subscriptionAmountPaise'] as num?)?.toInt() ?? 0,
      subscriptionIntervalMonths:
          (json['subscriptionIntervalMonths'] as num?)?.toInt() ?? 1,
      checkoutAvailable: json['checkoutAvailable'] as bool? ?? false,
    );
  }
}

class SubscriptionCheckout {
  final String razorpaySubscriptionId;
  final String razorpayKeyId;
  final String name;
  final String description;

  const SubscriptionCheckout({
    required this.razorpaySubscriptionId,
    required this.razorpayKeyId,
    required this.name,
    required this.description,
  });

  factory SubscriptionCheckout.fromJson(Map<String, dynamic> json) {
    return SubscriptionCheckout(
      razorpaySubscriptionId: json['razorpaySubscriptionId'] as String? ?? '',
      razorpayKeyId: json['razorpayKeyId'] as String? ?? '',
      name: json['name'] as String? ?? 'Therayu',
      description: json['description'] as String? ?? 'Doctor subscription',
    );
  }
}
