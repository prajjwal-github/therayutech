import 'package:equatable/equatable.dart';

class LabModel extends Equatable {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String? altPhone;
  final String? licenseNumber;
  final bool? isVerified;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;

  const LabModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.altPhone,
    this.licenseNumber,
    this.isVerified,
    this.addressLine1,
    this.addressLine2,
    this.city,
  });

  String get fullAddress {
    final parts = [addressLine1, addressLine2, city]
        .where((p) => p != null && p.isNotEmpty)
        .toList();
    return parts.join(', ');
  }

  factory LabModel.fromJson(Map<String, dynamic> json) => LabModel(
        id: json['id'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        altPhone: json['altPhone'] as String?,
        licenseNumber: json['licenseNumber'] as String?,
        isVerified: json['isVerified'] as bool?,
        addressLine1: json['addressLine1'] as String?,
        addressLine2: json['addressLine2'] as String?,
        city: json['city'] as String?,
      );

  @override
  List<Object?> get props =>
      [id, name, email, phone, altPhone, licenseNumber, isVerified, addressLine1, addressLine2, city];
}
