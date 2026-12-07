class ClassModel {
  final String name;
  final String address;

  ClassModel({required this.name, required this.address});

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
    );
  }
}
