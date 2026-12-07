class DoctorDiagnosisModel {
  final DiagnosisSummaryModel diagnosisSummary;
  final DoctorWithIdNameModel doctor;
  final List<MedicineModel> prescribedMedicines;
  /// Assessment the doctor performed, e.g. "Clinical Assessment".
  final String? assessmentType;
  /// Exercise routine created from it, e.g. "Clinical Assessment – 14 Jul".
  final String? planName;
  DoctorDiagnosisModel({
    required this.diagnosisSummary,
    required this.doctor,
    required this.prescribedMedicines,
    this.assessmentType,
    this.planName,
  });
}

class DiagnosisSummaryModel {
  final String condition;
  final String affectedArea;
  final String severity;
  final int duration; // in month
  final String probableCause;


  DiagnosisSummaryModel({
    required this.condition,
    required this.affectedArea,
    required this.severity,
    required this.duration,
    required this.probableCause,
  });
}

class DoctorWithIdNameModel {
  final String id;
  final String doctorName;
  final String speciality;
  final String profileUrl;

  DoctorWithIdNameModel({
    required this.id,
    required this.doctorName,
    required this.speciality,
    required this.profileUrl,
  });
}

class MedicineModel {
  final String name;
  final int xTimes;
  final int xDays; // or week / month

  /// Human-readable dosage/frequency as the doctor wrote them (e.g. "500 mg",
  /// "Thrice daily"). Preferred over xTimes when present so reports don't show
  /// "0/day" for non-numeric frequencies.
  final String dosage;
  final String frequencyText;

  MedicineModel({
    required this.name,
    required this.xTimes,
    required this.xDays,
    this.dosage = '',
    this.frequencyText = '',
  });

  /// A display string for the frequency: the doctor's text if given, else the
  /// numeric "N/day".
  String get frequencyLabel =>
      frequencyText.trim().isNotEmpty ? frequencyText.trim() : '$xTimes/day';
}
