import 'dart:ui';

enum PaymentStatus {
  completed,
  pending,
  failed,
  // CR15: a cancelled/missed appointment is refunded in full. Older builds
  // fall back to `pending` for this value, so a refund reads as "Pending"
  // until this build ships.
  refunded,
}

extension PaymentStatusExtension on PaymentStatus {
  String get displayName {
    switch (this) {
      case PaymentStatus.completed:
        return 'Paid';
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.failed:
        return 'Cancel';
      case PaymentStatus.refunded:
        return 'Refunded';
    }
  }

  Color get color {
    switch (this) {
      case PaymentStatus.completed:
        return const Color(0X544BBAAF);
      case PaymentStatus.pending:
        return const Color(0X21FFBB39);
      case PaymentStatus.failed:
        return const Color(0X54939393);
      case PaymentStatus.refunded:
        return const Color(0X543FA5B1);
    }
  }

  Color get foregroundColor {
    switch (this) {
      case PaymentStatus.completed:
        return const Color(0XFF4BBAAF);
      case PaymentStatus.pending:
        return const Color(0XFFFFBB39);
      case PaymentStatus.failed:
        return const Color(0XFF6B6C6C);
      case PaymentStatus.refunded:
        return const Color(0XFF3FA5B1);
    }
  }
}