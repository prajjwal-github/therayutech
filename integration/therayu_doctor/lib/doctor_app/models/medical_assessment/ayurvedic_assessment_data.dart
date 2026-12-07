import 'package:flutter/material.dart';

class AyurvedicAssessmentData {
  // Patient Data
  String? fullName;
  int? age;
  String? sex;
  DateTime? consultationDate;
  TimeOfDay? consultationTime;
  String? consultationMode;
  String? currentMedications;

  // Chief Complaints
  String? commonComplaint;
  List<String>? otherComplaints;
  String? chiefComplaintDuration;
  String? chiefComplaintSeverity;

  // Medical History
  List<String>? knownConditions;
  String? pastSurgeries;
  String? allergyType; 
  String? foodAllergyDetails;
  String? drugAllergyDetails;
  String? environmentalAllergyDetails;

  // Family History
  List<String>? familyConditions;

  // Lifestyle History
  String? dietType;
  String? dietHabits;
  String? sleepPattern;

  // Ashtavidha Pariksha - Part 1

  // Nadi Pariksha
  String? nadiGati; 
  String? nadiGatiOther;

  // Mutra Pariksha
  String? mutraColor;
  String? mutraColorOther;
  String? mutraFrequency;

  // Mala Pariksha
  String? malaPariksha;

  // Jihva Pariksha
  String? jihvaPariksha;

  // Ashtavidha Pariksha - Part 2

  // Shabda Pariksha
  String? speechPattern;
  String? otherSounds;

  // Sparsha Pariksha
  String? skinTexture;
  String? temperature;

  // Druk Pariksha
  String? scleraColor;
  String? eyeAppearance;
  String? visionComplaints;
  String? visionOtherFactor;

  // Akruti Pariksha
  String? bodyBuild;
  String? gait;
  String? gaitOtherFactor;

  // Additional Ayurvedic Parameters - Step 6
  String? gunaPredominance;
  String? agniAppearance;
  String? ojasStatus;
  List<String>? ojasSignsSelected;
  String? manasParikshaMood;
  String? mentalClarity;

  // Diagnosis Formulation - Step 7
  List<String>? doshaImbalanceSelected;
  String? doshaImbalanceDetails;
  List<String>? dhatuImbalanceSelected;
  String? dhatuImbalanceDetails;
  String? treatmentDiet;
  String? treatmentLifestyle;
  List<String>? treatmentExercises;

  AyurvedicAssessmentData({
    this.fullName,
    this.age,
    this.sex,
    this.consultationDate,
    this.consultationTime,
    this.consultationMode,
    this.currentMedications,
    this.commonComplaint,
    this.otherComplaints,
    this.chiefComplaintDuration,
    this.chiefComplaintSeverity,
    this.knownConditions,
    this.pastSurgeries,
    this.allergyType,
    this.foodAllergyDetails,
    this.drugAllergyDetails,
    this.environmentalAllergyDetails,
    this.familyConditions,
    this.dietType,
    this.dietHabits,
    this.sleepPattern,
    this.nadiGati,
    this.nadiGatiOther,
    this.mutraColor,
    this.mutraColorOther,
    this.mutraFrequency,
    this.malaPariksha,
    this.jihvaPariksha,
    // Part 2 fields
    this.speechPattern,
    this.otherSounds,
    this.skinTexture,
    this.temperature,
    this.scleraColor,
    this.eyeAppearance,
    this.visionComplaints,
    this.visionOtherFactor,
    this.bodyBuild,
    this.gait,
    this.gaitOtherFactor,
    // Step 6 fields
    this.gunaPredominance,
    this.agniAppearance,
    this.ojasStatus,
    this.ojasSignsSelected,
    this.manasParikshaMood,
    this.mentalClarity,
    // Step 7 fields
    this.doshaImbalanceSelected,
    this.doshaImbalanceDetails,
    this.dhatuImbalanceSelected,
    this.dhatuImbalanceDetails,
    this.treatmentDiet,
    this.treatmentLifestyle,
    this.treatmentExercises,
  });

  AyurvedicAssessmentData copyWith({
    String? fullName,
    int? age,
    String? sex,
    DateTime? consultationDate,
    TimeOfDay? consultationTime,
    String? consultationMode,
    String? currentMedications,
    String? commonComplaint,
    List<String>? otherComplaints,
    String? chiefComplaintDuration,
    String? chiefComplaintSeverity,
    List<String>? knownConditions,
    String? pastSurgeries,
    String? allergyType,
    String? foodAllergyDetails,
    String? drugAllergyDetails,
    String? environmentalAllergyDetails,
    List<String>? familyConditions,
    String? dietType,
    String? dietHabits,
    String? sleepPattern,
    String? nadiGati,
    String? nadiGatiOther,
    String? mutraColor,
    String? mutraColorOther,
    String? mutraFrequency,
    String? malaPariksha,
    String? jihvaPariksha,
    // Part 2 parameters
    String? speechPattern,
    String? otherSounds,
    String? skinTexture,
    String? temperature,
    String? scleraColor,
    String? eyeAppearance,
    String? visionComplaints,
    String? visionOtherFactor,
    String? bodyBuild,
    String? gait,
    String? gaitOtherFactor,
    // Step 6 parameters
    String? gunaPredominance,
    String? agniAppearance,
    String? ojasStatus,
    List<String>? ojasSignsSelected,
    String? manasParikshaMood,
    String? mentalClarity,
    // Step 7 parameters
    List<String>? doshaImbalanceSelected,
    String? doshaImbalanceDetails,
    List<String>? dhatuImbalanceSelected,
    String? dhatuImbalanceDetails,
    String? treatmentDiet,
    String? treatmentLifestyle,
    List<String>? treatmentExercises,
  }) {
    return AyurvedicAssessmentData(
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      consultationDate: consultationDate ?? this.consultationDate,
      consultationTime: consultationTime ?? this.consultationTime,
      consultationMode: consultationMode ?? this.consultationMode,
      currentMedications: currentMedications ?? this.currentMedications,
      commonComplaint: commonComplaint ?? this.commonComplaint,
      otherComplaints: otherComplaints ?? this.otherComplaints,
      chiefComplaintDuration: chiefComplaintDuration ?? this.chiefComplaintDuration,
      chiefComplaintSeverity: chiefComplaintSeverity ?? this.chiefComplaintSeverity,
      knownConditions: knownConditions ?? this.knownConditions,
      pastSurgeries: pastSurgeries ?? this.pastSurgeries,
      allergyType: allergyType ?? this.allergyType,
      foodAllergyDetails: foodAllergyDetails ?? this.foodAllergyDetails,
      drugAllergyDetails: drugAllergyDetails ?? this.drugAllergyDetails,
      environmentalAllergyDetails: environmentalAllergyDetails ?? this.environmentalAllergyDetails,
      familyConditions: familyConditions ?? this.familyConditions,
      dietType: dietType ?? this.dietType,
      dietHabits: dietHabits ?? this.dietHabits,
      sleepPattern: sleepPattern ?? this.sleepPattern,
      nadiGati: nadiGati ?? this.nadiGati,
      nadiGatiOther: nadiGatiOther ?? this.nadiGatiOther,
      mutraColor: mutraColor ?? this.mutraColor,
      mutraColorOther: mutraColorOther ?? this.mutraColorOther,
      mutraFrequency: mutraFrequency ?? this.mutraFrequency,
      malaPariksha: malaPariksha ?? this.malaPariksha,
      jihvaPariksha: jihvaPariksha ?? this.jihvaPariksha,
      // Part 2 fields
      speechPattern: speechPattern ?? this.speechPattern,
      otherSounds: otherSounds ?? this.otherSounds,
      skinTexture: skinTexture ?? this.skinTexture,
      temperature: temperature ?? this.temperature,
      scleraColor: scleraColor ?? this.scleraColor,
      eyeAppearance: eyeAppearance ?? this.eyeAppearance,
      visionComplaints: visionComplaints ?? this.visionComplaints,
      visionOtherFactor: visionOtherFactor ?? this.visionOtherFactor,
      bodyBuild: bodyBuild ?? this.bodyBuild,
      gait: gait ?? this.gait,
      gaitOtherFactor: gaitOtherFactor ?? this.gaitOtherFactor,
      // Step 6 fields
      gunaPredominance: gunaPredominance ?? this.gunaPredominance,
      agniAppearance: agniAppearance ?? this.agniAppearance,
      ojasStatus: ojasStatus ?? this.ojasStatus,
      ojasSignsSelected: ojasSignsSelected ?? this.ojasSignsSelected,
      manasParikshaMood: manasParikshaMood ?? this.manasParikshaMood,
      mentalClarity: mentalClarity ?? this.mentalClarity,
      // Step 7 fields
      doshaImbalanceSelected: doshaImbalanceSelected ?? this.doshaImbalanceSelected,
      doshaImbalanceDetails: doshaImbalanceDetails ?? this.doshaImbalanceDetails,
      dhatuImbalanceSelected: dhatuImbalanceSelected ?? this.dhatuImbalanceSelected,
      dhatuImbalanceDetails: dhatuImbalanceDetails ?? this.dhatuImbalanceDetails,
      treatmentDiet: treatmentDiet ?? this.treatmentDiet,
      treatmentLifestyle: treatmentLifestyle ?? this.treatmentLifestyle,
      treatmentExercises: treatmentExercises ?? this.treatmentExercises,
    );
  }

  // ── Local-draft serialization (autosave). Keep in sync with the fields. ──
  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'age': age,
        'sex': sex,
        'consultationDate': consultationDate?.toIso8601String(),
        'consultationTime': consultationTime == null
            ? null
            : '${consultationTime!.hour.toString().padLeft(2, '0')}:'
                '${consultationTime!.minute.toString().padLeft(2, '0')}',
        'consultationMode': consultationMode,
        'currentMedications': currentMedications,
        'commonComplaint': commonComplaint,
        'otherComplaints': otherComplaints,
        'chiefComplaintDuration': chiefComplaintDuration,
        'chiefComplaintSeverity': chiefComplaintSeverity,
        'knownConditions': knownConditions,
        'pastSurgeries': pastSurgeries,
        'allergyType': allergyType,
        'foodAllergyDetails': foodAllergyDetails,
        'drugAllergyDetails': drugAllergyDetails,
        'environmentalAllergyDetails': environmentalAllergyDetails,
        'familyConditions': familyConditions,
        'dietType': dietType,
        'dietHabits': dietHabits,
        'sleepPattern': sleepPattern,
        'nadiGati': nadiGati,
        'nadiGatiOther': nadiGatiOther,
        'mutraColor': mutraColor,
        'mutraColorOther': mutraColorOther,
        'mutraFrequency': mutraFrequency,
        'malaPariksha': malaPariksha,
        'jihvaPariksha': jihvaPariksha,
        'speechPattern': speechPattern,
        'otherSounds': otherSounds,
        'skinTexture': skinTexture,
        'temperature': temperature,
        'scleraColor': scleraColor,
        'eyeAppearance': eyeAppearance,
        'visionComplaints': visionComplaints,
        'visionOtherFactor': visionOtherFactor,
        'bodyBuild': bodyBuild,
        'gait': gait,
        'gaitOtherFactor': gaitOtherFactor,
        'gunaPredominance': gunaPredominance,
        'agniAppearance': agniAppearance,
        'ojasStatus': ojasStatus,
        'ojasSignsSelected': ojasSignsSelected,
        'manasParikshaMood': manasParikshaMood,
        'mentalClarity': mentalClarity,
        'doshaImbalanceSelected': doshaImbalanceSelected,
        'doshaImbalanceDetails': doshaImbalanceDetails,
        'dhatuImbalanceSelected': dhatuImbalanceSelected,
        'dhatuImbalanceDetails': dhatuImbalanceDetails,
        'treatmentDiet': treatmentDiet,
        'treatmentLifestyle': treatmentLifestyle,
        'treatmentExercises': treatmentExercises,
      };

  factory AyurvedicAssessmentData.fromJson(Map<String, dynamic> j) =>
      AyurvedicAssessmentData(
        fullName: j['fullName'] as String?,
        age: j['age'] as int?,
        sex: j['sex'] as String?,
        consultationDate: _date(j['consultationDate']),
        consultationTime: _time(j['consultationTime'] as String?),
        consultationMode: j['consultationMode'] as String?,
        currentMedications: j['currentMedications'] as String?,
        commonComplaint: j['commonComplaint'] as String?,
        otherComplaints: _list(j['otherComplaints']),
        chiefComplaintDuration: j['chiefComplaintDuration'] as String?,
        chiefComplaintSeverity: j['chiefComplaintSeverity'] as String?,
        knownConditions: _list(j['knownConditions']),
        pastSurgeries: j['pastSurgeries'] as String?,
        allergyType: j['allergyType'] as String?,
        foodAllergyDetails: j['foodAllergyDetails'] as String?,
        drugAllergyDetails: j['drugAllergyDetails'] as String?,
        environmentalAllergyDetails: j['environmentalAllergyDetails'] as String?,
        familyConditions: _list(j['familyConditions']),
        dietType: j['dietType'] as String?,
        dietHabits: j['dietHabits'] as String?,
        sleepPattern: j['sleepPattern'] as String?,
        nadiGati: j['nadiGati'] as String?,
        nadiGatiOther: j['nadiGatiOther'] as String?,
        mutraColor: j['mutraColor'] as String?,
        mutraColorOther: j['mutraColorOther'] as String?,
        mutraFrequency: j['mutraFrequency'] as String?,
        malaPariksha: j['malaPariksha'] as String?,
        jihvaPariksha: j['jihvaPariksha'] as String?,
        speechPattern: j['speechPattern'] as String?,
        otherSounds: j['otherSounds'] as String?,
        skinTexture: j['skinTexture'] as String?,
        temperature: j['temperature'] as String?,
        scleraColor: j['scleraColor'] as String?,
        eyeAppearance: j['eyeAppearance'] as String?,
        visionComplaints: j['visionComplaints'] as String?,
        visionOtherFactor: j['visionOtherFactor'] as String?,
        bodyBuild: j['bodyBuild'] as String?,
        gait: j['gait'] as String?,
        gaitOtherFactor: j['gaitOtherFactor'] as String?,
        gunaPredominance: j['gunaPredominance'] as String?,
        agniAppearance: j['agniAppearance'] as String?,
        ojasStatus: j['ojasStatus'] as String?,
        ojasSignsSelected: _list(j['ojasSignsSelected']),
        manasParikshaMood: j['manasParikshaMood'] as String?,
        mentalClarity: j['mentalClarity'] as String?,
        doshaImbalanceSelected: _list(j['doshaImbalanceSelected']),
        doshaImbalanceDetails: j['doshaImbalanceDetails'] as String?,
        dhatuImbalanceSelected: _list(j['dhatuImbalanceSelected']),
        dhatuImbalanceDetails: j['dhatuImbalanceDetails'] as String?,
        treatmentDiet: j['treatmentDiet'] as String?,
        treatmentLifestyle: j['treatmentLifestyle'] as String?,
        treatmentExercises: _list(j['treatmentExercises']),
      );

  static DateTime? _date(dynamic v) =>
      v == null ? null : DateTime.tryParse(v.toString());

  static List<String>? _list(dynamic v) =>
      v is List ? v.map((e) => e.toString()).toList() : null;

  static TimeOfDay? _time(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final parts = v.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].trim());
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }
}