class LabTestModel {
  final int id;
  final String testName;
  final String? description;
  final double price;
  bool isSelected;

  LabTestModel({
    required this.id,
    required this.testName,
    this.description,
    required this.price,
    this.isSelected = false,
  });

  factory LabTestModel.fromJson(Map<String, dynamic> json) => LabTestModel(
        id: json['id'] as int? ?? 0,
        testName: json['testName'] as String? ?? '',
        description: json['description'] as String?,
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
      );

  LabTestModel copyWith({bool? isSelected}) => LabTestModel(
        id: id,
        testName: testName,
        description: description,
        price: price,
        isSelected: isSelected ?? this.isSelected,
      );
}
