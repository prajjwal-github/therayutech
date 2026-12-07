class TreatmentPlanModel {
  final String consultingDoctor;
  final String physiotherapist;
  final String mode;
  final Duration duration; // in day or weeks
  final int frequency; // sessions/week

  final List<TreatmentSessionModel> treatmentSessions;
  final List<ExerciseModel> exerciseAllotted;

  /// Medicines the doctor prescribed as part of this plan (Figma: "Prescribed
  /// Medicines"). The backend returns these on /treatment-plan.
  final List<PrescribedMedicineModel> prescribedMedicines;

  final DateTime reviewDate;
  final String tip;

  TreatmentPlanModel({
    required this.consultingDoctor,
    required this.physiotherapist,
    required this.mode,
    required this.duration,
    required this.frequency,

    required this.treatmentSessions,
    required this.exerciseAllotted,
    this.prescribedMedicines = const [],

    required this.reviewDate,
    required this.tip,
  });
}

class PrescribedMedicineModel {
  final String name;
  final String dosage; // e.g. "500 mg"
  final String frequency; // e.g. "2 times"
  final int durationDays; // e.g. 3

  PrescribedMedicineModel({
    required this.name,
    this.dosage = '',
    this.frequency = '',
    this.durationDays = 0,
  });
}

class TreatmentSessionModel {
  final String weekLabel; // e.g. "Week 1-2"
  final String focusArea;
  final String keyExercise;
  final int duration; // mins/day
  final double progress; // 0.0 - 1.0
  final bool isExpanded;

  TreatmentSessionModel({
    this.weekLabel = '',
    required this.focusArea,
    required this.keyExercise,
    required this.duration,
    required this.progress,
    this.isExpanded = false,
  });

  TreatmentSessionModel copyWith({required bool? isExpanded}) {
    return TreatmentSessionModel(
      weekLabel: weekLabel,
      focusArea: focusArea,
      keyExercise: keyExercise,
      duration: duration,
      progress: progress,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }
}

class ExerciseModel {
  final int? id; // backend exercise id — needed to mark done
  final String exercise;
  final String duration; // in min
  final String reps;
  final bool completed; // patient has marked this exercise done

  ExerciseModel({
    this.id,
    required this.exercise,
    required this.duration,
    required this.reps,
    this.completed = false,
  });
}
