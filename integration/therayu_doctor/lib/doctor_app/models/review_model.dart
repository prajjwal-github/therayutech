class FeedBackModel {
  final List<ReviewModel> content;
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

  FeedBackModel({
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

  factory FeedBackModel.fromJson(Map<String, dynamic> json) {
    return FeedBackModel(
      content: (json['content'] as List)
        .map((e) => ReviewModel.fromJson(e))
        .toList(),
      pageable: PageAbleModel.fromJson(json['pageable']),
      totalPages: json['totalPages'],
      totalElements: json['totalElements'],
      last: json['last'],
      numberOfElements: json['numberOfElements'],
      size: json['size'],
      number: json['number'],
      sort: SortModel.formJson(json['sort']),
      first: json['first'],
      empty: json['empty'],
    );
  }
}

class ReviewModel {
  final String userName;
  final String comment;
  final double rating;
  final String profilePicture;
  final int? age;

  ReviewModel({
    required this.userName,
    required this.comment,
    required this.rating,
    required this.profilePicture,
    this.age,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      userName: json['userName']?.toString() ?? '',
      comment: json['comment']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      profilePicture: (json['profilePicUrl'] ?? json['profilePicture'])?.toString() ?? '',
      age: json['age'] as int?,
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
      pageNumber: json['pageNumber'],
      pageSize: json['pageSize'],
      sort: SortModel.formJson(json['sort']),
      offset: json['offset'],
      paged: json['paged'],
      unpaged: json['unpaged'],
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
      unsorted: json['unsorted'],
      sorted: json['sorted'],
      empty: json['empty'],
    );
  }
}
