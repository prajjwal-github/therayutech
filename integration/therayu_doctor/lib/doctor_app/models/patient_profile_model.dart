import 'package:intl/intl.dart';

class ExerciseDetailModel {
  final int exerciseId;
  final String exerciseName;
  final String? imageUrl;
  final int? duration;
  final int? reps;

  ExerciseDetailModel({
    required this.exerciseId,
    required this.exerciseName,
    this.imageUrl,
    this.duration,
    this.reps,
  });

  factory ExerciseDetailModel.fromJson(Map<String, dynamic> json) {
    return ExerciseDetailModel(
      exerciseId: json['exerciseId'] ?? 0,
      exerciseName: json['exerciseName'] ?? '',
      imageUrl: json['imageUrl'],
      duration: json['duration'],
      reps: json['reps'],
    );
  }
}

class AppointmentModel {
  final int appointmentId;
  final DateTime? appointmentDateTime;
  final String? diet;
  final String? lifestyle;
  /// Assessment performed on this visit, e.g. "Clinical Assessment".
  final String? assessmentType;
  /// Routine it produced, e.g. "Clinical Assessment – 14 Jul".
  final String? planName;
  final List<ExerciseDetailModel> exercises;

  AppointmentModel({
    required this.appointmentId,
    this.appointmentDateTime,
    this.diet,
    this.lifestyle,
    this.assessmentType,
    this.planName,
    required this.exercises,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    final List exercises = json['exercises'] ?? [];
    return AppointmentModel(
      appointmentId: json['appointmentId'] ?? 0,
      appointmentDateTime: json['appointmentDateTime'] != null
          ? DateTime.tryParse(json['appointmentDateTime'])
          : null,
      diet: json['diet'],
      lifestyle: json['lifestyle'],
      assessmentType: json['assessmentType'] as String?,
      planName: json['planName'] as String?,
      exercises:
          exercises.map((e) => ExerciseDetailModel.fromJson(e)).toList(),
    );
  }

  String get monthLabel {
    if (appointmentDateTime == null) return '—';
    return DateFormat('MMM').format(appointmentDateTime!).toUpperCase();
  }

  String get dayLabel {
    if (appointmentDateTime == null) return '';
    return appointmentDateTime!.day.toString();
  }
}

class PaymentSummaryModel {
  final double totalAmount;
  final double totalPaidAmount;
  final double totalPendingAmount;
  final DateTime? lastPaymentDate;
  final int totalAppointments;
  final int totalPaidTransactions;
  final int totalPendingTransactions;

  PaymentSummaryModel({
    required this.totalAmount,
    required this.totalPaidAmount,
    required this.totalPendingAmount,
    this.lastPaymentDate,
    required this.totalAppointments,
    required this.totalPaidTransactions,
    required this.totalPendingTransactions,
  });

  factory PaymentSummaryModel.fromJson(Map<String, dynamic> json) {
    return PaymentSummaryModel(
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      totalPaidAmount: (json['totalPaidAmount'] ?? 0).toDouble(),
      totalPendingAmount: (json['totalPendingAmount'] ?? 0).toDouble(),
      lastPaymentDate: json['lastPaymentDate'] != null
          ? DateTime.tryParse(json['lastPaymentDate'])
          : null,
      totalAppointments: json['totalAppointments'] ?? 0,
      totalPaidTransactions: json['totalPaidTransactions'] ?? 0,
      totalPendingTransactions: json['totalPendingTransactions'] ?? 0,
    );
  }

  String get lastPaymentLabel {
    if (lastPaymentDate == null) return '—';
    return DateFormat('d MMM yyyy').format(lastPaymentDate!);
  }

  String _fmt(double v) => 'Rs. ${v.toStringAsFixed(0)}';
  String get totalAmountLabel => _fmt(totalAmount);
  String get paidLabel => _fmt(totalPaidAmount);
  String get pendingLabel => _fmt(totalPendingAmount);
}

class PaymentHistoryModel {
  final DateTime? transactionDate;
  final double amount;
  final String paymentStatus;
  final String paymentMethod;

  PaymentHistoryModel({
    this.transactionDate,
    required this.amount,
    required this.paymentStatus,
    required this.paymentMethod,
  });

  factory PaymentHistoryModel.fromJson(Map<String, dynamic> json) {
    return PaymentHistoryModel(
      transactionDate: json['transactionDate'] != null
          ? DateTime.tryParse(json['transactionDate'])
          : null,
      amount: (json['amount'] ?? 0).toDouble(),
      paymentStatus: json['paymentStatus'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
    );
  }

  bool get isPaid => paymentStatus.toUpperCase() == 'COMPLETED';

  String get dateLabel {
    if (transactionDate == null) return '—';
    return DateFormat('dd MMM yyyy').format(transactionDate!);
  }

  String get amountLabel => 'Rs. ${amount.toStringAsFixed(0)}';
  String get statusLabel => isPaid ? 'Paid' : 'UnPaid';
}

class PatientProfileModel {
  final int patientId;
  final String patientFullName;
  final int? age;
  final String? gender;
  final String? profilePicUrl;
  final DateTime? lastVisit;

  final String? chiefComplaints;
  final String? otherComplaints;
  final String? pastSurgeryName;
  final String? familyDisease;
  final String? allergies;
  final List<String> lifestyleFactors;
  final String? occupation;

  final String? romSiteOfPain;
  final int? painLevel;
  final List<String> painCharacteristics;
  final String? functionalLimitation;
  final String? specialTestFindings;

  // Structured Previous History (Previous History Assessment.docx)
  final List<String> medicalConditions;
  final String? medicalSince;
  final List<String> surgicalProcedures;
  final String? surgicalSince;
  final List<String> currentMedications;
  final String? additionalMedications;
  final String? drugAllergies;

  final String? treatmentGoal;
  final String? treatmentTimeline;
  final List<AppointmentModel> appointments;

  final PaymentSummaryModel? paymentSummary;
  final List<PaymentHistoryModel> paymentHistory;

  PatientProfileModel({
    required this.patientId,
    required this.patientFullName,
    this.age,
    this.gender,
    this.profilePicUrl,
    this.lastVisit,
    this.chiefComplaints,
    this.otherComplaints,
    this.pastSurgeryName,
    this.familyDisease,
    this.allergies,
    required this.lifestyleFactors,
    this.occupation,
    this.romSiteOfPain,
    this.painLevel,
    required this.painCharacteristics,
    this.functionalLimitation,
    this.specialTestFindings,
    this.medicalConditions = const [],
    this.medicalSince,
    this.surgicalProcedures = const [],
    this.surgicalSince,
    this.currentMedications = const [],
    this.additionalMedications,
    this.drugAllergies,
    this.treatmentGoal,
    this.treatmentTimeline,
    required this.appointments,
    this.paymentSummary,
    required this.paymentHistory,
  });

  factory PatientProfileModel.fromJson(Map<String, dynamic> json) {
    return PatientProfileModel(
      patientId: json['patientId'] ?? 0,
      patientFullName: json['patientFullName'] ?? '',
      age: json['age'],
      gender: json['gender'],
      profilePicUrl: json['profilePicUrl'],
      lastVisit: json['lastVisit'] != null
          ? DateTime.tryParse(json['lastVisit'])
          : null,
      chiefComplaints: json['chiefComplaints'],
      otherComplaints: json['otherComplaints'],
      pastSurgeryName: json['pastSurgeryName'],
      familyDisease: json['familyDisease'],
      allergies: json['allergies'],
      lifestyleFactors: List<String>.from(json['lifestyleFactors'] ?? []),
      occupation: json['occupation'],
      romSiteOfPain: json['romSiteOfPain'],
      painLevel: json['painLevel'],
      painCharacteristics:
          List<String>.from(json['painCharacteristics'] ?? []),
      functionalLimitation: json['functionalLimitation'],
      specialTestFindings: json['specialTestFindings'],
      medicalConditions: List<String>.from(json['medicalConditions'] ?? []),
      medicalSince: json['medicalSince'],
      surgicalProcedures: List<String>.from(json['surgicalProcedures'] ?? []),
      surgicalSince: json['surgicalSince'],
      currentMedications: List<String>.from(json['currentMedications'] ?? []),
      additionalMedications: json['additionalMedications'],
      drugAllergies: json['drugAllergies'],
      treatmentGoal: json['treatmentGoal'],
      treatmentTimeline: json['treatmentTimeline'],
      appointments: (json['appointments'] as List? ?? [])
          .map((e) => AppointmentModel.fromJson(e))
          .toList(),
      paymentSummary: json['paymentSummary'] != null
          ? PaymentSummaryModel.fromJson(json['paymentSummary'])
          : null,
      paymentHistory: (json['paymentHistory'] as List? ?? [])
          .map((e) => PaymentHistoryModel.fromJson(e))
          .toList(),
    );
  }

  String get lastVisitLabel {
    if (lastVisit == null) return '—';
    return DateFormat('MMM d').format(lastVisit!);
  }

  int get totalExerciseCount =>
      appointments.fold(0, (sum, a) => sum + a.exercises.length);
}
