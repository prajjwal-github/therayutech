// ─────────────────────────────────────────────────────────────
// lib/models/yoga_models.dart
// ─────────────────────────────────────────────────────────────

// ── TopCoursesDTO ──────────────────────────────────────────────
class TopCourseModel {
  final String difficultyLevel;
  final String sessionTitle;
  final String sessionTime; // "HH:mm - HH:mm"
  final double price;
  final String instructorName;
  final int maxParticipants;
  final int enrolledCount;
  final double rating;

  TopCourseModel({
    required this.difficultyLevel,
    required this.sessionTitle,
    required this.sessionTime,
    required this.price,
    required this.instructorName,
    required this.maxParticipants,
    required this.enrolledCount,
    required this.rating,
  });

  factory TopCourseModel.fromJson(Map<String, dynamic> json) {
    return TopCourseModel(
      difficultyLevel: json['difficultyLevel'] ?? '',
      sessionTitle: json['sessionTitle'] ?? '',
      sessionTime: json['session_time'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      instructorName: json['instructorName'] ?? '',
      maxParticipants: json['maxParticipants'] ?? 0,
      enrolledCount: json['enrolledCount'] ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// ── TopInstructorsDTO ──────────────────────────────────────────
class TopInstructorModel {
  final String instructorName;

  TopInstructorModel({required this.instructorName});

  factory TopInstructorModel.fromJson(Map<String, dynamic> json) {
    return TopInstructorModel(instructorName: json['instructorName'] ?? '');
  }
}

// ── SessionResponseDTO (wraps top courses + instructors) ───────
class SessionResponseModel {
  final List<TopCourseModel> topCourses;
  final List<TopInstructorModel> topInstructors;

  SessionResponseModel({
    required this.topCourses,
    required this.topInstructors,
  });

  factory SessionResponseModel.fromJson(Map<String, dynamic> json) {
    return SessionResponseModel(
      topCourses: (json['topCourses'] as List<dynamic>? ?? [])
          .map((e) => TopCourseModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      topInstructors: (json['topInstructors'] as List<dynamic>? ?? [])
          .map((e) => TopInstructorModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ── SessionDetailsResponse ─────────────────────────────────────
class SessionDetailsModel {
  final String sessionTitle;
  final String difficultyLevel; // BEGINNER / INTERMEDIATE / ADVANCED
  final double price;
  final double? rating;
  final String sessionType; // GROUP / PRIVATE
  final String sessionCategory; // YOGA / MEDITATION / YOGA_AND_MEDITATION
  final String durationMinutes; // LocalTime → "HH:mm:ss"
  final String description;
  final String? instructorFullName;
  final String? instructorPhotoUrl;
  final DateTime? sessionStartDate;
  final DateTime? sessionEndDate;
  final bool? recurringSession;
  final String? meetingId;
  final String? status;

  SessionDetailsModel({
    required this.sessionTitle,
    required this.difficultyLevel,
    required this.price,
    this.rating,
    required this.sessionType,
    required this.sessionCategory,
    required this.durationMinutes,
    required this.description,
    this.instructorFullName,
    this.instructorPhotoUrl,
    this.sessionStartDate,
    this.sessionEndDate,
    this.recurringSession,
    this.meetingId,
    this.status,
  });

  factory SessionDetailsModel.fromJson(Map<String, dynamic> json) {
    return SessionDetailsModel(
      sessionTitle: json['sessionTitle'] ?? '',
      difficultyLevel: json['difficultyLevel'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble(),
      sessionType: json['sessionType'] ?? '',
      sessionCategory: json['sessionCategory'] ?? '',
      durationMinutes: json['durationMinutes'] ?? '00:00:00',
      description: json['description'] ?? '',
      instructorFullName: json['fullName'],
      instructorPhotoUrl: json['photoUrl'],
      sessionStartDate: json['sessionStartDate'] != null ? DateTime.tryParse(json['sessionStartDate']) : null,
      sessionEndDate: json['sessionEndDate'] != null ? DateTime.tryParse(json['sessionEndDate']) : null,
      recurringSession: json['recurringSession'],
      meetingId: json['meetingId'],
      status: json['status'],
    );
  }

  /// "HH:mm:ss" → readable "45 min" / "1 hr 30 min"
  String get readableDuration {
    final parts = durationMinutes.split(':');
    if (parts.length < 2) return durationMinutes;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final total = h * 60 + m;
    if (h > 0) return '${h}h ${m}min';
    return '${total}min';
  }
}

// ── YogaEnrollmentResponse ─────────────────────────────────────
class YogaEnrollmentResponseModel {
  final String message;
  final int sessionId;
  final String transactionId;
  final String paymentStatus;

  YogaEnrollmentResponseModel({
    required this.message,
    required this.sessionId,
    required this.transactionId,
    required this.paymentStatus,
  });

  factory YogaEnrollmentResponseModel.fromJson(Map<String, dynamic> json) {
    return YogaEnrollmentResponseModel(
      message: json['message'] ?? '',
      sessionId: json['sessionId'] ?? 0,
      transactionId: json['transactionId'] ?? '',
      paymentStatus: json['paymentStatus'] ?? '',
    );
  }
}

// ── UserOngoingYogaSessionDTO ──────────────────────────────────
class UserOngoingSessionModel {
  final int yogaSessionId;
  final String sessionTitle;
  final String difficultyLevel;
  final double price;
  final double? rating;
  final String? instructorFullName;
  final DateTime sessionStartTime;
  final DateTime sessionEndTime;
  final String sessionCategory;
  final int durationMinutes;
  final int maxParticipants;
  final int totalEnrolled;

  UserOngoingSessionModel({
    required this.yogaSessionId,
    required this.sessionTitle,
    required this.difficultyLevel,
    required this.price,
    this.rating,
    this.instructorFullName,
    required this.sessionStartTime,
    required this.sessionEndTime,
    required this.sessionCategory,
    required this.durationMinutes,
    required this.maxParticipants,
    required this.totalEnrolled,
  });

  factory UserOngoingSessionModel.fromJson(Map<String, dynamic> json) {
    return UserOngoingSessionModel(
      yogaSessionId: json['yogaSessionId'] ?? 0,
      sessionTitle: json['sessionTitle'] ?? '',
      difficultyLevel: json['difficultyLevel'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble(),
      instructorFullName: json['fullName'],
      sessionStartTime: DateTime.tryParse(json['sessionStartTime'] ?? '') ?? DateTime.now(),
      sessionEndTime: DateTime.tryParse(json['sessionEndTime'] ?? '') ?? DateTime.now(),
      sessionCategory: json['sessionCategory'] ?? '',
      durationMinutes: json['durationMinutes'] ?? 0,
      maxParticipants: json['maxParticipants'] ?? 0,
      totalEnrolled: json['totalEnrolled'] ?? 0,
    );
  }
}

// ── UserPastYogaSessionDTO ─────────────────────────────────────
class UserPastSessionModel {
  final int yogaSessionId;
  final String sessionTitle;
  final double price;
  final double? rating;

  UserPastSessionModel({
    required this.yogaSessionId,
    required this.sessionTitle,
    required this.price,
    this.rating,
  });

  factory UserPastSessionModel.fromJson(Map<String, dynamic> json) {
    return UserPastSessionModel(
      yogaSessionId: json['yogaSessionId'] ?? 0,
      sessionTitle: json['sessionTitle'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble(),
    );
  }
}

// ── UserYogaSessionResponseDTO ─────────────────────────────────
class UserYogaSessionResponseModel {
  final List<UserOngoingSessionModel> ongoing;
  final List<UserPastSessionModel> past;

  UserYogaSessionResponseModel({
    required this.ongoing,
    required this.past,
  });

  factory UserYogaSessionResponseModel.fromJson(Map<String, dynamic> json) {
    return UserYogaSessionResponseModel(
      ongoing: (json['ongoing'] as List<dynamic>? ?? [])
          .map((e) => UserOngoingSessionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      past: (json['past'] as List<dynamic>? ?? [])
          .map((e) => UserPastSessionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}