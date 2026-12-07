class CommunityAssessmentData {
  final String assessmentType;

  // step 1
  final String? fullName;
  final int? age;
  final String? sex;
  final String? occupation;
  final String? address;
  final DateTime? dateOfAdmission;
  final DateTime? dateOfAssessment;
  final String? opdNumber;
  final String? assessmentNumber; // CR6 (read-only, server-generated)
  final String? ipdNumber;
  final String? ptNumber;

  // step 2
  final String? chiefComplaint;
  final List<String>? otherComplaints;
  final String? chiefComplaintDuration;
  final String? chiefComplaintSeverity;
  final String? historyOfPresentIllness;
  final String? painScaleAtRest;
  final String? painScaleOnActivity;
  final String? onset;
  final String? precipitatingFactor;
  final String? customPrecipitatingFactor;
  final List<String>? qualityOfPain;
  final String? relievingFactor;
  final String? customRelievingFactor;
  final List<String>? siteOfPain;
  final String? temporalVariation;

  // step 3
  final List<String>? medicalHistory;
  final String? surgicalHistory;
  final List<String>? familyHistory;
  final String? physiotherapy;
  final String? appetite;
  final String? bowel;
  final String? sleep;
  final String? diet;
  final String? bladder;
  final String? habits;
  final String? customHabit;
  final String? alcoholDuration;
  final String? smokingDuration;
  final String? tobaccoDuration;

  // step 3 — Previous History (structured, Previous History Assessment.docx)
  final List<String>? prevMedicalConditions;
  final String? prevMedicalSince;
  final List<String>? prevSurgicalProcedures;
  final String? prevSurgicalSince;
  final List<String>? currentMedications;
  final String? additionalMedications;
  final String? drugAllergies;

  // step 4
  final String? swelling;
  final String? built;
  final String? nutrition;
  final String? facialExpression;
  final String? skinColour;
  final String? clubbings;
  final String? conditionOfSkin;
  final List<String>? decubitus;
  final String? redness;
  final String? cyanosis;
  final String? jointStiffness;
  final String? customJointStiffness;
  final List<String>? affectedSites;
  final Map<String, Map<String, String>>? romData;
  final String? anteriorView;
  final String? lateralView;
  final String? posteriorView;
  final List<String>? gaitAssessmentList;

  // step 5
  final String? gScore;
  final String? lScore;
  final String? pScore;
  final String? aScore;
  final String? previousPregnancy;
  final String? maritalStatus;
  final int? durationOfMarriage;
  final String? consanguinity;
  final String? menstrualHistory;
  final String? lmp;
  final String? edd;

  // step 6
  final String? provisional;
  final String? specialTests;
  final String? labInvestigations;
  final String? xRay;
  final String? mri;
  final String? differencialDiagnosis;
  final String? confirmatoryDiagnosis;
  final String? shortTermGoals;
  final String? longTermGoals;
  final String? aimOfTreatment;
  final String? planOfTreatment;

  // step 7
  final String? numberOfSessions;
  final String? followUpSessions;
  final String? ergonomicAdvice;
  final String? dietPlan;

  CommunityAssessmentData({
    required this.assessmentType,

    // step 1
    this.fullName,
    this.age,
    this.sex,
    this.occupation,
    this.address,
    this.dateOfAdmission,
    this.dateOfAssessment,
    this.opdNumber,
    this.assessmentNumber,
    this.ipdNumber,
    this.ptNumber,

    // step 2
    this.chiefComplaint,
    this.otherComplaints,
    this.chiefComplaintDuration,
    this.chiefComplaintSeverity,
    this.historyOfPresentIllness,
    this.painScaleAtRest,
    this.painScaleOnActivity,
    this.onset,
    this.precipitatingFactor,
    this.customPrecipitatingFactor,
    this.qualityOfPain,
    this.relievingFactor,
    this.customRelievingFactor,
    this.siteOfPain,
    this.temporalVariation,

    // Step 3 fields
    this.medicalHistory,
    this.surgicalHistory,
    this.familyHistory,
    this.prevMedicalConditions,
    this.prevMedicalSince,
    this.prevSurgicalProcedures,
    this.prevSurgicalSince,
    this.currentMedications,
    this.additionalMedications,
    this.drugAllergies,
    this.physiotherapy,
    this.appetite,
    this.bowel,
    this.sleep,
    this.diet,
    this.bladder,
    this.habits,
    this.customHabit,
    this.alcoholDuration,
    this.smokingDuration,
    this.tobaccoDuration,

    // Step 4 fields
    this.swelling,
    this.built,
    this.nutrition,
    this.facialExpression,
    this.skinColour,
    this.clubbings,
    this.conditionOfSkin,
    this.decubitus,
    this.redness,
    this.cyanosis,
    this.jointStiffness,
    this.customJointStiffness,
    this.affectedSites,
    this.romData,
    this.anteriorView,
    this.lateralView,
    this.posteriorView,
    this.gaitAssessmentList,

    // Step 5 fields
    this.gScore,
    this.lScore,
    this.pScore,
    this.aScore,
    this.previousPregnancy,
    this.maritalStatus,
    this.durationOfMarriage,
    this.consanguinity,
    this.menstrualHistory,
    this.lmp,
    this.edd,

    // step 6 fields
    this.provisional,
    this.specialTests,
    this.labInvestigations,
    this.xRay,
    this.mri,
    this.differencialDiagnosis,
    this.confirmatoryDiagnosis,
    this.shortTermGoals,
    this.longTermGoals,
    this.aimOfTreatment,
    this.planOfTreatment,

    // step 7 fields
    this.dietPlan,
    this.ergonomicAdvice,
    this.followUpSessions,
    this.numberOfSessions,
  });

  CommunityAssessmentData copyWith({
    String? assessmentType,
    // step 1
    String? fullName,
    int? age,
    String? sex,
    String? occupation,
    String? address,
    DateTime? dateOfAdmission,
    DateTime? dateOfAssessment,
    String? opdNumber,
    String? assessmentNumber,
    String? ipdNumber,
    String? ptNumber,

    // step 2
    String? chiefComplaint,
    List<String>? otherComplaints,
    String? chiefComplaintDuration,
    String? chiefComplaintSeverity,
    String? historyOfPresentIllness,
    String? painScaleAtRest,
    String? painScaleOnActivity,
    String? onset,
    String? precipitatingFactor,
    String? customPrecipitatingFactor,
    List<String>? qualityOfPain,
    String? relievingFactor,
    String? customRelievingFactor,
    List<String>? siteOfPain,
    String? temporalVariation,

    //step 3
    List<String>? medicalHistory,
    String? surgicalHistory,
    List<String>? familyHistory,
    List<String>? prevMedicalConditions,
    String? prevMedicalSince,
    List<String>? prevSurgicalProcedures,
    String? prevSurgicalSince,
    List<String>? currentMedications,
    String? additionalMedications,
    String? drugAllergies,
    String? physiotherapy,
    String? appetite,
    String? bowel,
    String? sleep,
    String? diet,
    String? bladder,
    String? habits,
    String? customHabit,
    String? alcoholDuration,
    String? smokingDuration,
    String? tobaccoDuration,

    // Step 4
    String? swelling,
    String? built,
    String? nutrition,
    String? facialExpression,
    String? skinColour,
    String? clubbings,
    String? conditionOfSkin,
    List<String>? decubitus,
    String? redness,
    String? cyanosis,
    String? jointStiffness,
    String? customJointStiffness,
    List<String>? affectedSites,
    Map<String, Map<String, String>>? romData,
    String? anteriorView,
    String? lateralView,
    String? posteriorView,
    List<String>? gaitAssessmentList,

    // Step 5
    String? gScore,
    String? lScore,
    String? pScore,
    String? aScore,
    String? previousPregnancy,
    String? maritalStatus,
    int? durationOfMarriage,
    String? consanguinity,
    String? menstrualHistory,
    String? lmp,
    String? edd,

    String? provisional,
    String? specialTests,
    String? labInvestigations,
    String? xRay,
    String? mri,
    String? differencialDiagnosis,
    String? confirmatoryDiagnosis,
    String? shortTermGoals,
    String? longTermGoals,
    String? aimOfTreatment,
    String? planOfTreatment,

    // step 7 
    String? numberOfSessions,
    String? followUpSessions,
    String? ergonomicAdvice,
    String? dietPlan,
  }) {
    return CommunityAssessmentData(
      assessmentType: assessmentType ?? this.assessmentType,
      // step 1 fields
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      occupation: occupation ?? this.occupation,
      address: address ?? this.address,
      dateOfAdmission: dateOfAdmission ?? this.dateOfAdmission,
      dateOfAssessment: dateOfAssessment ?? this.dateOfAssessment,
      opdNumber: opdNumber ?? this.opdNumber,
      assessmentNumber: assessmentNumber ?? this.assessmentNumber,
      ipdNumber: ipdNumber ?? this.ipdNumber,
      ptNumber: ptNumber ?? this.ptNumber,

      // step 2 fields
      chiefComplaint: chiefComplaint ?? this.chiefComplaint,
      otherComplaints: otherComplaints ?? this.otherComplaints,
      chiefComplaintDuration:
          chiefComplaintDuration ?? this.chiefComplaintDuration,
      chiefComplaintSeverity:
          chiefComplaintSeverity ?? this.chiefComplaintSeverity,
      historyOfPresentIllness:
          historyOfPresentIllness ?? this.historyOfPresentIllness,
      painScaleAtRest: painScaleAtRest ?? this.painScaleAtRest,
      painScaleOnActivity: painScaleOnActivity ?? this.painScaleOnActivity,
      onset: onset ?? this.onset,
      precipitatingFactor: precipitatingFactor ?? this.precipitatingFactor,
      customPrecipitatingFactor:
          customPrecipitatingFactor ?? this.customPrecipitatingFactor,
      qualityOfPain: qualityOfPain ?? this.qualityOfPain,
      relievingFactor: relievingFactor ?? this.relievingFactor,
      customRelievingFactor:
          customRelievingFactor ?? this.customRelievingFactor,
      siteOfPain: siteOfPain ?? this.siteOfPain,
      temporalVariation: temporalVariation ?? this.temporalVariation,

      // Step 3 fields
      medicalHistory: medicalHistory ?? this.medicalHistory,
      surgicalHistory: surgicalHistory ?? this.surgicalHistory,
      familyHistory: familyHistory ?? this.familyHistory,
      prevMedicalConditions:
          prevMedicalConditions ?? this.prevMedicalConditions,
      prevMedicalSince: prevMedicalSince ?? this.prevMedicalSince,
      prevSurgicalProcedures:
          prevSurgicalProcedures ?? this.prevSurgicalProcedures,
      prevSurgicalSince: prevSurgicalSince ?? this.prevSurgicalSince,
      currentMedications: currentMedications ?? this.currentMedications,
      additionalMedications:
          additionalMedications ?? this.additionalMedications,
      drugAllergies: drugAllergies ?? this.drugAllergies,
      physiotherapy: physiotherapy ?? this.physiotherapy,
      appetite: appetite ?? this.appetite,
      bowel: bowel ?? this.bowel,
      sleep: sleep ?? this.sleep,
      diet: diet ?? this.diet,
      bladder: bladder ?? this.bladder,
      habits: habits ?? this.habits,
      customHabit: customHabit ?? this.customHabit,
      alcoholDuration: alcoholDuration ?? this.alcoholDuration,
      smokingDuration: smokingDuration ?? this.smokingDuration,
      tobaccoDuration: tobaccoDuration ?? this.tobaccoDuration,

      // Step 4 fields
      swelling: swelling ?? this.swelling,
      built: built ?? this.built,
      nutrition: nutrition ?? this.nutrition,
      facialExpression: facialExpression ?? this.facialExpression,
      skinColour: skinColour ?? this.skinColour,
      clubbings: clubbings ?? this.clubbings,
      conditionOfSkin: conditionOfSkin ?? this.conditionOfSkin,
      decubitus: decubitus ?? this.decubitus,
      redness: redness ?? this.redness,
      cyanosis: cyanosis ?? this.cyanosis,
      jointStiffness: jointStiffness ?? this.jointStiffness,
      customJointStiffness: customJointStiffness ?? this.customJointStiffness,
      affectedSites: affectedSites ?? this.affectedSites,
      romData: romData ?? this.romData,
      anteriorView: anteriorView ?? this.anteriorView,
      lateralView: lateralView ?? this.lateralView,
      posteriorView: posteriorView ?? this.posteriorView,
      gaitAssessmentList: gaitAssessmentList ?? this.gaitAssessmentList,

      // Step 5 fields
      gScore: gScore ?? this.gScore,
      lScore: lScore ?? this.lScore,
      pScore: pScore ?? this.pScore,
      aScore: aScore ?? this.aScore,
      previousPregnancy: previousPregnancy ?? this.previousPregnancy,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      durationOfMarriage: durationOfMarriage ?? this.durationOfMarriage,
      consanguinity: consanguinity ?? this.consanguinity,
      menstrualHistory: menstrualHistory ?? this.menstrualHistory,
      lmp: lmp ?? this.lmp,
      edd: edd ?? this.edd,

      // step 6 fields
      provisional: provisional ?? this.provisional,
      specialTests: specialTests ?? this.specialTests,
      labInvestigations: labInvestigations ?? this.labInvestigations,
      xRay: xRay ?? this.xRay,
      mri: mri ?? this.mri,
      differencialDiagnosis:
          differencialDiagnosis ?? this.differencialDiagnosis,
      confirmatoryDiagnosis:
          confirmatoryDiagnosis ?? this.confirmatoryDiagnosis,
      shortTermGoals: shortTermGoals ?? this.shortTermGoals,
      longTermGoals: longTermGoals ?? this.longTermGoals,
      aimOfTreatment: aimOfTreatment ?? this.aimOfTreatment,
      planOfTreatment: planOfTreatment ?? this.planOfTreatment,

      // step 7 fields 
      dietPlan: dietPlan ?? this.dietPlan,
      ergonomicAdvice: ergonomicAdvice ?? this.ergonomicAdvice,
      followUpSessions: followUpSessions ?? this.followUpSessions,
      numberOfSessions: numberOfSessions ?? this.numberOfSessions,
    );
  }

  // ── Local-draft serialization (autosave). Keep in sync with the fields. ──
  Map<String, dynamic> toJson() => {
        'assessmentType': assessmentType,
        'fullName': fullName,
        'age': age,
        'sex': sex,
        'occupation': occupation,
        'address': address,
        'dateOfAdmission': dateOfAdmission?.toIso8601String(),
        'dateOfAssessment': dateOfAssessment?.toIso8601String(),
        'opdNumber': opdNumber,
        'assessmentNumber': assessmentNumber,
        'ipdNumber': ipdNumber,
        'ptNumber': ptNumber,
        'chiefComplaint': chiefComplaint,
        'otherComplaints': otherComplaints,
        'chiefComplaintDuration': chiefComplaintDuration,
        'chiefComplaintSeverity': chiefComplaintSeverity,
        'historyOfPresentIllness': historyOfPresentIllness,
        'painScaleAtRest': painScaleAtRest,
        'painScaleOnActivity': painScaleOnActivity,
        'onset': onset,
        'precipitatingFactor': precipitatingFactor,
        'customPrecipitatingFactor': customPrecipitatingFactor,
        'qualityOfPain': qualityOfPain,
        'relievingFactor': relievingFactor,
        'customRelievingFactor': customRelievingFactor,
        'siteOfPain': siteOfPain,
        'temporalVariation': temporalVariation,
        'medicalHistory': medicalHistory,
        'surgicalHistory': surgicalHistory,
        'familyHistory': familyHistory,
        'physiotherapy': physiotherapy,
        'appetite': appetite,
        'bowel': bowel,
        'sleep': sleep,
        'diet': diet,
        'bladder': bladder,
        'habits': habits,
        'customHabit': customHabit,
        'alcoholDuration': alcoholDuration,
        'smokingDuration': smokingDuration,
        'tobaccoDuration': tobaccoDuration,
        'prevMedicalConditions': prevMedicalConditions,
        'prevMedicalSince': prevMedicalSince,
        'prevSurgicalProcedures': prevSurgicalProcedures,
        'prevSurgicalSince': prevSurgicalSince,
        'currentMedications': currentMedications,
        'additionalMedications': additionalMedications,
        'drugAllergies': drugAllergies,
        'swelling': swelling,
        'built': built,
        'nutrition': nutrition,
        'facialExpression': facialExpression,
        'skinColour': skinColour,
        'clubbings': clubbings,
        'conditionOfSkin': conditionOfSkin,
        'decubitus': decubitus,
        'redness': redness,
        'cyanosis': cyanosis,
        'jointStiffness': jointStiffness,
        'customJointStiffness': customJointStiffness,
        'affectedSites': affectedSites,
        'romData': romData,
        'anteriorView': anteriorView,
        'lateralView': lateralView,
        'posteriorView': posteriorView,
        'gaitAssessmentList': gaitAssessmentList,
        'gScore': gScore,
        'lScore': lScore,
        'pScore': pScore,
        'aScore': aScore,
        'previousPregnancy': previousPregnancy,
        'maritalStatus': maritalStatus,
        'durationOfMarriage': durationOfMarriage,
        'consanguinity': consanguinity,
        'menstrualHistory': menstrualHistory,
        'lmp': lmp,
        'edd': edd,
        'provisional': provisional,
        'specialTests': specialTests,
        'labInvestigations': labInvestigations,
        'xRay': xRay,
        'mri': mri,
        'differencialDiagnosis': differencialDiagnosis,
        'confirmatoryDiagnosis': confirmatoryDiagnosis,
        'shortTermGoals': shortTermGoals,
        'longTermGoals': longTermGoals,
        'aimOfTreatment': aimOfTreatment,
        'planOfTreatment': planOfTreatment,
        'numberOfSessions': numberOfSessions,
        'followUpSessions': followUpSessions,
        'ergonomicAdvice': ergonomicAdvice,
        'dietPlan': dietPlan,
      };

  factory CommunityAssessmentData.fromJson(Map<String, dynamic> j) =>
      CommunityAssessmentData(
        assessmentType:
            (j['assessmentType'] as String?) ?? 'Community Assessment',
        fullName: j['fullName'] as String?,
        age: j['age'] as int?,
        sex: j['sex'] as String?,
        occupation: j['occupation'] as String?,
        address: j['address'] as String?,
        dateOfAdmission: _date(j['dateOfAdmission']),
        dateOfAssessment: _date(j['dateOfAssessment']),
        opdNumber: j['opdNumber'] as String?,
        assessmentNumber: j['assessmentNumber'] as String?,
        ipdNumber: j['ipdNumber'] as String?,
        ptNumber: j['ptNumber'] as String?,
        chiefComplaint: j['chiefComplaint'] as String?,
        otherComplaints: _list(j['otherComplaints']),
        chiefComplaintDuration: j['chiefComplaintDuration'] as String?,
        chiefComplaintSeverity: j['chiefComplaintSeverity'] as String?,
        historyOfPresentIllness: j['historyOfPresentIllness'] as String?,
        painScaleAtRest: j['painScaleAtRest'] as String?,
        painScaleOnActivity: j['painScaleOnActivity'] as String?,
        onset: j['onset'] as String?,
        precipitatingFactor: j['precipitatingFactor'] as String?,
        customPrecipitatingFactor: j['customPrecipitatingFactor'] as String?,
        qualityOfPain: _list(j['qualityOfPain']),
        relievingFactor: j['relievingFactor'] as String?,
        customRelievingFactor: j['customRelievingFactor'] as String?,
        siteOfPain: _list(j['siteOfPain']),
        temporalVariation: j['temporalVariation'] as String?,
        medicalHistory: _list(j['medicalHistory']),
        surgicalHistory: j['surgicalHistory'] as String?,
        familyHistory: _list(j['familyHistory']),
        physiotherapy: j['physiotherapy'] as String?,
        appetite: j['appetite'] as String?,
        bowel: j['bowel'] as String?,
        sleep: j['sleep'] as String?,
        diet: j['diet'] as String?,
        bladder: j['bladder'] as String?,
        habits: j['habits'] as String?,
        customHabit: j['customHabit'] as String?,
        alcoholDuration: j['alcoholDuration'] as String?,
        smokingDuration: j['smokingDuration'] as String?,
        tobaccoDuration: j['tobaccoDuration'] as String?,
        prevMedicalConditions: _list(j['prevMedicalConditions']),
        prevMedicalSince: j['prevMedicalSince'] as String?,
        prevSurgicalProcedures: _list(j['prevSurgicalProcedures']),
        prevSurgicalSince: j['prevSurgicalSince'] as String?,
        currentMedications: _list(j['currentMedications']),
        additionalMedications: j['additionalMedications'] as String?,
        drugAllergies: j['drugAllergies'] as String?,
        swelling: j['swelling'] as String?,
        built: j['built'] as String?,
        nutrition: j['nutrition'] as String?,
        facialExpression: j['facialExpression'] as String?,
        skinColour: j['skinColour'] as String?,
        clubbings: j['clubbings'] as String?,
        conditionOfSkin: j['conditionOfSkin'] as String?,
        decubitus: _list(j['decubitus']),
        redness: j['redness'] as String?,
        cyanosis: j['cyanosis'] as String?,
        jointStiffness: j['jointStiffness'] as String?,
        customJointStiffness: j['customJointStiffness'] as String?,
        affectedSites: _list(j['affectedSites']),
        romData: _rom(j['romData']),
        anteriorView: j['anteriorView'] as String?,
        lateralView: j['lateralView'] as String?,
        posteriorView: j['posteriorView'] as String?,
        gaitAssessmentList: _list(j['gaitAssessmentList']),
        gScore: j['gScore'] as String?,
        lScore: j['lScore'] as String?,
        pScore: j['pScore'] as String?,
        aScore: j['aScore'] as String?,
        previousPregnancy: j['previousPregnancy'] as String?,
        maritalStatus: j['maritalStatus'] as String?,
        durationOfMarriage: j['durationOfMarriage'] as int?,
        consanguinity: j['consanguinity'] as String?,
        menstrualHistory: j['menstrualHistory'] as String?,
        lmp: j['lmp'] as String?,
        edd: j['edd'] as String?,
        provisional: j['provisional'] as String?,
        specialTests: j['specialTests'] as String?,
        labInvestigations: j['labInvestigations'] as String?,
        xRay: j['xRay'] as String?,
        mri: j['mri'] as String?,
        differencialDiagnosis: j['differencialDiagnosis'] as String?,
        confirmatoryDiagnosis: j['confirmatoryDiagnosis'] as String?,
        shortTermGoals: j['shortTermGoals'] as String?,
        longTermGoals: j['longTermGoals'] as String?,
        aimOfTreatment: j['aimOfTreatment'] as String?,
        planOfTreatment: j['planOfTreatment'] as String?,
        numberOfSessions: j['numberOfSessions'] as String?,
        followUpSessions: j['followUpSessions'] as String?,
        ergonomicAdvice: j['ergonomicAdvice'] as String?,
        dietPlan: j['dietPlan'] as String?,
      );

  static DateTime? _date(dynamic v) =>
      v == null ? null : DateTime.tryParse(v.toString());

  static List<String>? _list(dynamic v) =>
      v is List ? v.map((e) => e.toString()).toList() : null;

  static Map<String, Map<String, String>>? _rom(dynamic v) {
    if (v is! Map) return null;
    final out = <String, Map<String, String>>{};
    v.forEach((k, val) {
      if (val is Map) {
        out[k.toString()] =
            val.map((ik, iv) => MapEntry(ik.toString(), iv?.toString() ?? ''));
      }
    });
    return out;
  }
}
