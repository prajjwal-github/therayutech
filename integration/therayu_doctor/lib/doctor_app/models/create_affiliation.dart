import 'package:equatable/equatable.dart';

class CreateAffiliation extends Equatable {
  final String name;
  final String type;
  final String? phone;
  final String? altPhone;
  final String? email;
  final String city;
  final int? pincode;
  final String addressLine1;
  final String? addressLine2;

  const CreateAffiliation({
    required this.name,
    required this.type,
    required this.addressLine1,
    required this.city,
    this.phone,
    this.altPhone,
    this.email,
    this.addressLine2,
    this.pincode,
  });

  @override
  List<Object?> get props => [
    name,
    type,
    phone,
    altPhone,
    email,
    city,
    pincode,
    addressLine1,
    addressLine2,
  ];

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'phone': phone,
      'altPhone': altPhone,
      'email': email,
      'city': city,
      'pincode': pincode,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
    };
  }

  factory CreateAffiliation.fromJson(Map<String, dynamic> json) {
    return CreateAffiliation(
      name: json['name'] as String,
      type: json['type']?.toString() ?? '',
      phone: json['phone'] as String?,
      altPhone: (json['alt_phone'] ?? json['altPhone']) as String?,
      email: json['email'] as String?,
      city: (json['city'] ?? json['city']) as String,
      pincode: json['pincode'] != null
          ? (json['pincode'] is num
                ? (json['pincode'] as num).toInt()
                : int.parse(json['pincode'].toString()))
          : null,
      addressLine1: (json['address_line1'] ?? json['addressLine1']) as String,
      addressLine2: (json['address_line2'] ?? json['addressLine2']) as String?,
    );
  }
}
