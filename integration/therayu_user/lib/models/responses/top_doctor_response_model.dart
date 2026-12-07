class TopDoctorResponseModel {
  final List<TopDoctorModel> content;
  final PageAbleModel pageable;
  final int totalPages;
  final int totalElements;
  final bool last;
  final int numberOfElements;
  final int size;
  final int number;
  final SortModel sort;
  final bool first;
  final bool empty;

  TopDoctorResponseModel({
    required this.content,
    required this.pageable,
    required this.totalPages,
    required this.totalElements,
    required this.last,
    required this.numberOfElements,
    required this.size,
    required this.number,
    required this.sort,
    required this.first,
    required this.empty,
  });

  factory TopDoctorResponseModel.fromList(List<dynamic> list) {
    final content = list.map((e) => TopDoctorModel.fromJson(e as Map<String, dynamic>)).toList();
    return TopDoctorResponseModel(
      content: content,
      pageable: PageAbleModel(pageNumber: 0, pageSize: content.length, sort: SortModel(unsorted: true, sorted: false, empty: true), offset: 0, paged: false, unpaged: true),
      totalPages: 1,
      totalElements: content.length,
      last: true,
      numberOfElements: content.length,
      size: content.length,
      number: 0,
      sort: SortModel(unsorted: true, sorted: false, empty: true),
      first: true,
      empty: content.isEmpty,
    );
  }

  factory TopDoctorResponseModel.fromJson(Map<String, dynamic> json) {
    return TopDoctorResponseModel(
      content: (json['content'] as List? ?? [])
          .map((e) => TopDoctorModel.fromJson(e))
          .toList(),
      pageable: json['pageable'] != null
          ? PageAbleModel.fromJson(json['pageable'])
          : PageAbleModel(pageNumber: 0, pageSize: 0, sort: SortModel(unsorted: true, sorted: false, empty: true), offset: 0, paged: false, unpaged: true),
      totalPages: json['totalPages'] as int? ?? 0,
      totalElements: json['totalElements'] as int? ?? 0,
      last: json['last'] as bool? ?? true,
      numberOfElements: json['numberOfElements'] as int? ?? 0,
      size: json['size'] as int? ?? 0,
      number: json['number'] as int? ?? 0,
      sort: json['sort'] != null
          ? SortModel.formJson(json['sort'])
          : SortModel(unsorted: true, sorted: false, empty: true),
      first: json['first'] as bool? ?? true,
      empty: json['empty'] as bool? ?? true,
    );
  }
}

class TopDoctorModel {
  final int doctorId;
  final String doctorName;
  final String specialty;
  final int rating;
  final int experience;
  final double fee;
  final String city;
  final String profilePic;

  TopDoctorModel({
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.rating,
    required this.experience,
    required this.fee,
    required this.city,
    required this.profilePic,
  });

  factory TopDoctorModel.fromJson(Map<String, dynamic> json) {
    return TopDoctorModel(
      doctorId: json['doctorId'] as int? ?? 0,
      doctorName: json['doctorName'] as String? ?? '',
      specialty: json['specialty'] as String? ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      experience: json['experience'] as int? ?? 0,
      fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
      city: json['city'] as String? ?? '',
      profilePic: json['profilePic'] as String? ?? '',
    );
  }
}

class PageAbleModel {
  final int pageNumber;
  final int pageSize;
  final SortModel sort;
  final int offset;
  final bool paged;
  final bool unpaged;

  PageAbleModel({
    required this.pageNumber,
    required this.pageSize,
    required this.sort,
    required this.offset,
    required this.paged,
    required this.unpaged,
  });

  factory PageAbleModel.fromJson(Map<String, dynamic> json) {
    return PageAbleModel(
      pageNumber: json['pageNumber'] as int? ?? 0,
      pageSize: json['pageSize'] as int? ?? 0,
      sort: json['sort'] != null
          ? SortModel.formJson(json['sort'])
          : SortModel(unsorted: true, sorted: false, empty: true),
      offset: json['offset'] as int? ?? 0,
      paged: json['paged'] as bool? ?? false,
      unpaged: json['unpaged'] as bool? ?? false,
    );
  }
}

class SortModel {
  final bool unsorted;
  final bool sorted;
  final bool empty;

  SortModel({
    required this.unsorted,
    required this.sorted,
    required this.empty,
  });

  factory SortModel.formJson(Map<String, dynamic> json) {
    return SortModel(
      unsorted: json['unsorted'] as bool? ?? true,
      sorted: json['sorted'] as bool? ?? false,
      empty: json['empty'] as bool? ?? true,
    );
  }
}
