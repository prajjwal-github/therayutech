class PersonalProfileModel {
  final int? visitsDone;
  final DateTime? lastVisit;
  final double? healthRating;

  final int? age;
  final int? heightCm;
  final int? weightKg;

  final HealthSummaryModel? healthSummary;

  final List<ProfileReportModel>? reports;

  PersonalProfileModel({
    this.visitsDone,
    this.lastVisit,
    this.healthRating,
    this.age,
    this.heightCm,
    this.weightKg,
    this.healthSummary,
    this.reports,
  });

  double? get bmi {
    if (heightCm == null || weightKg == null || heightCm! <= 0) return null;
    final h = heightCm! / 100.0;
    return weightKg! / (h * h);
  }
}

class HealthSummaryModel {
  final String? issue;
  final String? allergies;
  final String? medications;
  final String? lifeStyle;
  final int? minSleep; // in hrs
  final int? maxSleep; // in hrs

  HealthSummaryModel({
    this.issue,
    this.allergies,
    this.medications,
    this.lifeStyle,
    this.minSleep,
    this.maxSleep,
  });
}

class ProfileReportModel {
  final DateTime? date;

  /// Human-readable report name shown in the list.
  final String? file;

  /// Presigned URL of the actual document — tapping the row opens this.
  final String? fileUrl;

  /// Document category (e.g. ASSESSMENT). Assessment entries have no file — the
  /// row opens the assessment instead.
  final String? category;

  ProfileReportModel({this.date, this.file, this.fileUrl, this.category});

  bool get isAssessment => (category ?? '').toUpperCase() == 'ASSESSMENT';
}
