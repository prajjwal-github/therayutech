class HomeModel {
  final String? userName;
  /// Presigned avatar URL for the home header.
  final String? profilePictureUrl;
  final HomeProgress? progress;
  final List<HomeAppointment> upcomingAppointments;
  final List<HomeExercise> recommendedExercises;

  HomeModel({
    this.userName,
    this.profilePictureUrl,
    this.progress,
    required this.upcomingAppointments,
    required this.recommendedExercises,
  });

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    return HomeModel(
      userName: json['userName'] as String?,
      profilePictureUrl: json['profilePictureUrl'] as String?,
      progress: json['progress'] != null
          ? HomeProgress.fromJson(json['progress'] as Map<String, dynamic>)
          : null,
      upcomingAppointments: (json['upcomingAppointments'] as List? ?? [])
          .map((e) => HomeAppointment.fromJson(e as Map<String, dynamic>))
          .toList(),
      recommendedExercises: (json['recommendedExercises'] as List? ?? [])
          .map((e) => HomeExercise.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HomeProgress {
  final double? painLevel;
  final String? mobility;
  final double? painReductionPercentage;
  final String? yogaProgressLevel;
  final double? yogaCompletionPercentage;
  final int? totalCourses;
  final int? completedCourses;

  HomeProgress({
    this.painLevel,
    this.mobility,
    this.painReductionPercentage,
    this.yogaProgressLevel,
    this.yogaCompletionPercentage,
    this.totalCourses,
    this.completedCourses,
  });

  factory HomeProgress.fromJson(Map<String, dynamic> json) {
    final physio = json['physiotherapy'] as Map<String, dynamic>?;
    final yoga = json['yoga'] as Map<String, dynamic>?;
    // Support both nested (physiotherapy/yoga) and flat JSON from backend
    return HomeProgress(
      painLevel: ((physio?['painLevel'] ?? json['painLevel']) as num?)?.toDouble(),
      mobility: (physio?['mobility'] ?? json['mobility']) as String?,
      painReductionPercentage:
          ((physio?['painReductionPercentage'] ?? json['painReductionPercentage']) as num?)?.toDouble(),
      yogaProgressLevel:
          (yoga?['progressLevel'] ?? json['yogaProgressLevel'] ?? json['progressLevel']) as String?,
      yogaCompletionPercentage:
          ((yoga?['totalCompletionPercentage'] ?? json['yogaCompletionPercentage'] ?? json['totalCompletionPercentage']) as num?)?.toDouble(),
      totalCourses: (yoga?['totalCourses'] ?? json['totalCourses']) as int?,
      completedCourses: (yoga?['completedCourses'] ?? json['completedCourses']) as int?,
    );
  }
}

class HomeAppointment {
  final int? appointmentId;
  final String title;
  final String providerName;
  final String role;
  final String status;
  final DateTime? appointmentDate;
  final String mode;
  final String? meetingId;

  HomeAppointment({
    this.appointmentId,
    required this.title,
    required this.providerName,
    required this.role,
    required this.status,
    this.appointmentDate,
    required this.mode,
    this.meetingId,
  });

  factory HomeAppointment.fromJson(Map<String, dynamic> json) {
    return HomeAppointment(
      appointmentId: json['appointmentId'] as int? ?? json['id'] as int?,
      title: json['title'] as String? ?? '',
      providerName: json['providerName'] as String? ?? '',
      role: json['role'] as String? ?? '',
      status: json['status'] as String? ?? '',
      appointmentDate: json['appointmentDate'] != null
          ? DateTime.tryParse(json['appointmentDate'] as String)
          : null,
      mode: json['mode'] as String? ?? '',
      meetingId: json['meetingId'] as String?,
    );
  }
}

class HomeExercise {
  final String name;
  final String? imageUrl;
  final String? videoUrl;
  final String? conditions;
  final String? description;
  final int? duration;
  final int? reps;

  HomeExercise({
    required this.name,
    this.imageUrl,
    this.videoUrl,
    this.conditions,
    this.description,
    this.duration,
    this.reps,
  });

  factory HomeExercise.fromJson(Map<String, dynamic> json) {
    return HomeExercise(
      name: json['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      conditions: json['conditions'] as String?,
      description: json['description'] as String?,
      duration: json['duration'] as int?,
      reps: json['reps'] as int?,
    );
  }
}
