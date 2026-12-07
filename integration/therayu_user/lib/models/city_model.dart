class CityModel {
  final int id;
  final String name;
  final String? district;
  final String? state;

  const CityModel({
    required this.id,
    required this.name,
    this.district,
    this.state,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'] as int,
      name: json['name'] as String,
      district: json['district'] as String?,
      state: json['state'] as String?,
    );
  }

  String get displayName {
    if (district != null) return '$name, $district';
    return name;
  }
}
