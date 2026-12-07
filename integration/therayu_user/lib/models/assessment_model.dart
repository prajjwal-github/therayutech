class AssessmentModel {
  final int proformaId;
  final int appointmentId;
  final DateTime? appointmentDate;
  final DateTime? assessmentDate;
  final String? doctorName;
  final String? doctorSpecialty;
  final String? assessmentType;
  final List<String> types;

  // Chief complaints
  final String? chiefComplaint;
  final int? chiefComplaintDuration;
  final String? chiefComplaintOnset;
  final int? chiefComplaintSeverity;
  final String? otherComplaints;
  final String? historyOfPresentIllness;

  // Pain (VAS)
  final int? vasAtRest;
  final int? vasOnActivity;
  final int? vasOnset;
  final String? vasPrecipitatingFactor;
  final String? vasQualityOfPain;
  final String? vasSiteOfPain;
  final String? vasTemporalVariation;

  // Range of Motion
  final String? romSiteOfPain;
  final String? affectedRom;
  final String? comparedRom;

  // Posture & gait
  final String? posturalAnteriorView;
  final String? posturalLateralView;
  final String? posturalPosteriorView;
  final String? gaitAssessment;

  // Personal History
  final String? sleep;
  final String? appetite;
  final String? diet;
  final String? bowel;
  final String? bladder;

  // Past History
  final String? pastMedicalName;
  final String? pastSurgeryName;
  final String? familyDisease;
  final bool? physiotherapyTakenBefore;

  // Ayurvedic highlights
  final String? doshaImbalance;
  final String? nadiGati;

  // Diagnosis
  final String? confirmatoryDiagnosis;

  // Neurological — Higher Mental Functions
  final double? neuroGcs;
  final double? neuroIq;
  final String? memory;
  final String? speech;
  final bool? emotionalStatus;
  final bool? delusion;
  final bool? hallucination;
  final String? tremors;
  final String? synergyUpperLimb;
  final String? synergyLowerLimb;
  final String? balanceTest;

  // Community — Postnatal / Obstetric
  final double? obstetricGScore;
  final double? obstetricLScore;
  final double? obstetricPScore;
  final double? obstetricAScore;
  final String? previousPregnancy;
  final String? maritalStatus;
  final int? durationOfMarriageInYears;
  final int? consanguinity;
  final String? menstrualHistory;
  final String? lmp;
  final String? edd;

  // Previous History (Previous History Assessment.docx)
  final List<String> medicalConditions;
  final String? medicalSince;
  final List<String> surgicalProcedures;
  final String? surgicalSince;
  final List<String> currentMedications;
  final String? additionalMedications;
  final String? drugAllergies;

  const AssessmentModel({
    required this.proformaId,
    required this.appointmentId,
    this.appointmentDate,
    this.assessmentDate,
    this.doctorName,
    this.doctorSpecialty,
    this.assessmentType,
    required this.types,
    this.chiefComplaint,
    this.chiefComplaintDuration,
    this.chiefComplaintOnset,
    this.chiefComplaintSeverity,
    this.otherComplaints,
    this.historyOfPresentIllness,
    this.vasAtRest,
    this.vasOnActivity,
    this.vasOnset,
    this.vasPrecipitatingFactor,
    this.vasQualityOfPain,
    this.vasSiteOfPain,
    this.vasTemporalVariation,
    this.romSiteOfPain,
    this.affectedRom,
    this.comparedRom,
    this.posturalAnteriorView,
    this.posturalLateralView,
    this.posturalPosteriorView,
    this.gaitAssessment,
    this.sleep,
    this.appetite,
    this.diet,
    this.bowel,
    this.bladder,
    this.pastMedicalName,
    this.pastSurgeryName,
    this.familyDisease,
    this.physiotherapyTakenBefore,
    this.doshaImbalance,
    this.nadiGati,
    this.confirmatoryDiagnosis,
    this.neuroGcs,
    this.neuroIq,
    this.memory,
    this.speech,
    this.emotionalStatus,
    this.delusion,
    this.hallucination,
    this.tremors,
    this.synergyUpperLimb,
    this.synergyLowerLimb,
    this.balanceTest,
    this.obstetricGScore,
    this.obstetricLScore,
    this.obstetricPScore,
    this.obstetricAScore,
    this.previousPregnancy,
    this.maritalStatus,
    this.durationOfMarriageInYears,
    this.consanguinity,
    this.menstrualHistory,
    this.lmp,
    this.edd,
    this.medicalConditions = const [],
    this.medicalSince,
    this.surgicalProcedures = const [],
    this.surgicalSince,
    this.currentMedications = const [],
    this.additionalMedications,
    this.drugAllergies,
  });

  static List<String> _strList(dynamic v) =>
      (v as List?)?.map((e) => e.toString()).toList() ?? const [];

  factory AssessmentModel.fromJson(Map<String, dynamic> json) {
    return AssessmentModel(
      proformaId: json['proformaId'] as int? ?? 0,
      appointmentId: (json['appointmentId'] as num?)?.toInt() ?? 0,
      appointmentDate: json['appointmentDate'] != null
          ? DateTime.tryParse(json['appointmentDate'] as String)
          : null,
      assessmentDate: json['assessmentDate'] != null
          ? DateTime.tryParse(json['assessmentDate'] as String)
          : null,
      doctorName: json['doctorName'] as String?,
      doctorSpecialty: json['doctorSpecialty'] as String?,
      assessmentType: json['assessmentType'] as String?,
      types: _strList(json['types']),
      chiefComplaint: json['chiefComplaint'] as String?,
      chiefComplaintDuration: (json['chiefComplaintDuration'] as num?)?.toInt(),
      chiefComplaintOnset: json['chiefComplaintOnset'] as String?,
      chiefComplaintSeverity: (json['chiefComplaintSeverity'] as num?)?.toInt(),
      otherComplaints: json['otherComplaints'] as String?,
      historyOfPresentIllness: json['historyOfPresentIllness'] as String?,
      vasAtRest: (json['vasAtRest'] as num?)?.toInt(),
      vasOnActivity: (json['vasOnActivity'] as num?)?.toInt(),
      vasOnset: (json['vasOnset'] as num?)?.toInt(),
      vasPrecipitatingFactor: json['vasPrecipitatingFactor'] as String?,
      vasQualityOfPain: json['vasQualityOfPain'] as String?,
      vasSiteOfPain: json['vasSiteOfPain'] as String?,
      vasTemporalVariation: json['vasTemporalVariation'] as String?,
      romSiteOfPain: json['romSiteOfPain'] as String?,
      affectedRom: json['affectedRom'] as String?,
      comparedRom: json['comparedRom'] as String?,
      posturalAnteriorView: json['posturalAnteriorView'] as String?,
      posturalLateralView: json['posturalLateralView'] as String?,
      posturalPosteriorView: json['posturalPosteriorView'] as String?,
      gaitAssessment: json['gaitAssessment'] as String?,
      sleep: json['sleep'] as String?,
      appetite: json['appetite'] as String?,
      diet: json['diet'] as String?,
      bowel: json['bowel'] as String?,
      bladder: json['bladder'] as String?,
      pastMedicalName: json['pastMedicalName'] as String?,
      pastSurgeryName: json['pastSurgeryName'] as String?,
      familyDisease: json['familyDisease'] as String?,
      physiotherapyTakenBefore: json['physiotherapyTakenBefore'] as bool?,
      doshaImbalance: json['doshaImbalance'] as String?,
      nadiGati: json['nadiGati'] as String?,
      confirmatoryDiagnosis: json['confirmatoryDiagnosis'] as String?,
      neuroGcs: (json['neuroGcs'] as num?)?.toDouble(),
      neuroIq: (json['neuroIq'] as num?)?.toDouble(),
      memory: json['memory'] as String?,
      speech: json['speech'] as String?,
      emotionalStatus: json['emotionalStatus'] as bool?,
      delusion: json['delusion'] as bool?,
      hallucination: json['hallucination'] as bool?,
      tremors: json['tremors'] as String?,
      synergyUpperLimb: json['synergyUpperLimb'] as String?,
      synergyLowerLimb: json['synergyLowerLimb'] as String?,
      balanceTest: json['balanceTest'] as String?,
      obstetricGScore: (json['obstetricGScore'] as num?)?.toDouble(),
      obstetricLScore: (json['obstetricLScore'] as num?)?.toDouble(),
      obstetricPScore: (json['obstetricPScore'] as num?)?.toDouble(),
      obstetricAScore: (json['obstetricAScore'] as num?)?.toDouble(),
      previousPregnancy: json['previousPregnancy'] as String?,
      maritalStatus: json['maritalStatus'] as String?,
      durationOfMarriageInYears: (json['durationOfMarriageInYears'] as num?)?.toInt(),
      consanguinity: (json['consanguinity'] as num?)?.toInt(),
      menstrualHistory: json['menstrualHistory'] as String?,
      lmp: json['lmp'] as String?,
      edd: json['edd'] as String?,
      medicalConditions: _strList(json['medicalConditions']),
      medicalSince: json['medicalSince'] as String?,
      surgicalProcedures: _strList(json['surgicalProcedures']),
      surgicalSince: json['surgicalSince'] as String?,
      currentMedications: _strList(json['currentMedications']),
      additionalMedications: json['additionalMedications'] as String?,
      drugAllergies: json['drugAllergies'] as String?,
    );
  }

  bool get hasPreviousHistory =>
      medicalConditions.isNotEmpty ||
      surgicalProcedures.isNotEmpty ||
      currentMedications.isNotEmpty ||
      (additionalMedications?.trim().isNotEmpty ?? false) ||
      (drugAllergies?.trim().isNotEmpty ?? false);

  String get typeLabel {
    // Prefer the specific assessment the doctor chose (e.g. "Clinical
    // Assessment") over the generic category derived from `types`.
    if ((assessmentType ?? '').trim().isNotEmpty) return assessmentType!.trim();
    if (types.isEmpty) return 'Assessment';
    return types.map((t) {
      switch (t) {
        case 'PHYSIOTHERAPY':
          return 'Physiotherapy';
        case 'AYURVEDIC':
          return 'Ayurvedic';
        case 'NEUROLOGICAL':
          return 'Neurological';
        case 'COMMUNITY':
          return 'Community';
        default:
          return t;
      }
    }).join(' · ');
  }
}
