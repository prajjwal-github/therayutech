import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/models/medical_assessment/ayurvedic_assessment_data.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/clinical_assessment_data.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/community_assesssment_data.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/neurological_assessment_data.dart';
import 'package:therayu_doctor/services/assessment_draft_store.dart';
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

class AssessmentService {
  static final String _base = '$doctorServerIP/api/doctor';

  final _storage = const FlutterSecureStorage();
  final _timeout = const Duration(seconds: 20);

  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<int> _drId() async {
    final s = await _storage.read(key: 'doctorId') ?? '0';
    var id = int.tryParse(s) ?? 0;
    // Self-heal the id when it isn't cached yet (non-splash entry).
    if (id <= 0) id = await SessionService.instance.ensureDoctorId() ?? 0;
    return id;
  }

  /// Patient-data (step 1) fields, shared by the physio-based assessments
  /// (clinical / neurological / community). [d] must expose occupation, address,
  /// opdNumber, ipdNumber, ptNumber, dateOfAdmission, dateOfAssessment.
  Map<String, dynamic> _step1Fields(dynamic d) {
    String? fmtDate(DateTime? dt) => dt?.toIso8601String().split('T').first;
    int? toInt(String? s) =>
        (s == null || s.trim().isEmpty) ? null : int.tryParse(s.trim());
    return {
      if (d.occupation != null) 'occupation': d.occupation,
      if (d.address != null) 'address': d.address,
      if (toInt(d.opdNumber) != null) 'opdNo': toInt(d.opdNumber),
      if (toInt(d.ipdNumber) != null) 'ipdNo': toInt(d.ipdNumber),
      if (toInt(d.ptNumber) != null) 'ptNo': toInt(d.ptNumber),
      if (fmtDate(d.dateOfAdmission) != null)
        'dateOfAdmission': fmtDate(d.dateOfAdmission),
      if (fmtDate(d.dateOfAssessment) != null)
        'dateOfAssessment': fmtDate(d.dateOfAssessment),
    };
  }

  /// Past-history step fields (physio-based assessments). These were collected
  /// by the form but never sent, so they never reloaded.
  Map<String, dynamic> _pastHistoryFields(dynamic d) => {
        if (d.sleep != null) 'sleep': d.sleep,
        if (d.appetite != null) 'appetite': d.appetite,
        if (d.diet != null) 'diet': d.diet,
        if (d.bowel != null) 'bowel': d.bowel,
        if (d.bladder != null) 'bladder': d.bladder,
        if (d.habits != null) 'habits': d.habits,
        if (d.customHabit != null) 'customHabit': d.customHabit,
        if (d.smokingDuration != null) 'smokingDuration': d.smokingDuration,
        if (d.alcoholDuration != null) 'alcoholDuration': d.alcoholDuration,
        if (d.tobaccoDuration != null) 'tobaccoDuration': d.tobaccoDuration,
        if (d.physiotherapy != null) 'physiotherapyBefore': d.physiotherapy,
        if (d.medicalHistory != null) 'medicalHistory': d.medicalHistory,
        if (d.familyHistory != null) 'familyHistory': d.familyHistory,
        if (d.surgicalHistory != null) 'surgicalHistory': d.surgicalHistory,
      };

  /// Observation fields with no structured backend column — sent verbatim in
  /// `extras` so they round-trip (skin colour / clubbings / relieving factor are
  /// static-data FKs server-side and can't take the form's free text).
  Map<String, dynamic> _physioExtras(dynamic d) => {
        if (d.skinColour != null) 'skinColour': d.skinColour,
        if (d.clubbings != null) 'clubbings': d.clubbings,
        if (d.relievingFactor != null) 'relievingFactor': d.relievingFactor,
        if (d.customRelievingFactor != null)
          'customRelievingFactor': d.customRelievingFactor,
        if (d.customPrecipitatingFactor != null)
          'customPrecipitatingFactor': d.customPrecipitatingFactor,
        if (d.romData != null) 'romData': d.romData,
      };

  /// Parse a stored "HH:mm" back into a TimeOfDay.
  TimeOfDay? _parseTimeOfDay(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parts = value.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].trim());
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  /// Rebuild the ROM grid (`Map<joint, Map<field, value>>`) from stored JSON.
  Map<String, Map<String, String>>? _romData(dynamic raw) {
    if (raw is! Map) return null;
    final out = <String, Map<String, String>>{};
    raw.forEach((k, v) {
      if (v is Map) {
        out[k.toString()] = v.map(
          (ik, iv) => MapEntry(ik.toString(), iv?.toString() ?? ''),
        );
      }
    });
    return out.isEmpty ? null : out;
  }

  Future<void> _post(int appointmentId, Map<String, dynamic> body,
      {String? draftType}) async {
    final drId = await _drId();
    final url = '$_base/$drId/appointment/$appointmentId/assessment';
    debugPrint('submitAssessment: $url');
    final response = await http
        .post(
          Uri.parse(url),
          headers: await _headers(),
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    debugPrint('submitAssessment status: ${response.statusCode}');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to save assessment (${response.statusCode}): ${response.body}');
    }
    // Submitted successfully → the assessment is now complete on the server,
    // so drop the on-device draft (keyed by appointment).
    if (draftType != null) {
      await AssessmentDraftStore.instance.clear(draftType, appointmentId, 0);
    }
  }

  // ── Ayurvedic ─────────────────────────────────────────────────────────────
  Future<void> submitAyurvedicAssessment(
      int appointmentId, AyurvedicAssessmentData d) async {
    await _post(appointmentId, draftType: 'Ayurvedic', {
      'assessmentType': 'Ayurvedic Assessment',
      'ayurvedic': _buildAyurvedic(d),
      'extras': _ayurvedicExtras(d),
      // Map Ayurveda's own history fields into the uniform Previous History
      // payload so the patient summary shows it the same way as physio types.
      'personalHistory': _buildPersonalHistory(
        medicalConditions: d.knownConditions,
        surgicalProcedures: (d.pastSurgeries == null || d.pastSurgeries!.trim().isEmpty)
            ? null
            : [d.pastSurgeries!.trim()],
        currentMedications:
            (d.currentMedications == null || d.currentMedications!.trim().isEmpty)
                ? null
                : [d.currentMedications!.trim()],
        drugAllergies: d.drugAllergyDetails,
      ),
      ..._chiefComplaint(
        chiefComplaint: d.commonComplaint,
        otherComplaints: d.otherComplaints,
        duration: d.chiefComplaintDuration,
        severity: d.chiefComplaintSeverity,
        // Ayurvedic has no onset field.
      ),
    });
  }

  /// Ayurvedic fields with no structured backend column (consultation details,
  /// dosha/dhatu breakdown, allergy details, treatment plan, "other" variants).
  Map<String, dynamic> _ayurvedicExtras(AyurvedicAssessmentData d) => {
        if (d.consultationDate != null)
          'consultationDate': d.consultationDate!.toIso8601String().split('T').first,
        // TimeOfDay isn't JSON-encodable — send as "HH:mm".
        if (d.consultationTime != null)
          'consultationTime':
              '${d.consultationTime!.hour.toString().padLeft(2, '0')}:'
                  '${d.consultationTime!.minute.toString().padLeft(2, '0')}',
        if (d.consultationMode != null) 'consultationMode': d.consultationMode,
        if (d.allergyType != null) 'allergyType': d.allergyType,
        if (d.foodAllergyDetails != null) 'foodAllergyDetails': d.foodAllergyDetails,
        if (d.environmentalAllergyDetails != null)
          'environmentalAllergyDetails': d.environmentalAllergyDetails,
        if (d.familyConditions != null) 'familyConditions': d.familyConditions,
        if (d.dietType != null) 'dietType': d.dietType,
        if (d.dietHabits != null) 'dietHabits': d.dietHabits,
        if (d.sleepPattern != null) 'sleepPattern': d.sleepPattern,
        if (d.dhatuImbalanceSelected != null)
          'dhatuImbalanceSelected': d.dhatuImbalanceSelected,
        if (d.dhatuImbalanceDetails != null)
          'dhatuImbalanceDetails': d.dhatuImbalanceDetails,
        if (d.doshaImbalanceDetails != null)
          'doshaImbalanceDetails': d.doshaImbalanceDetails,
        if (d.treatmentExercises != null) 'treatmentExercises': d.treatmentExercises,
        if (d.treatmentLifestyle != null) 'treatmentLifestyle': d.treatmentLifestyle,
        if (d.nadiGatiOther != null) 'nadiGatiOther': d.nadiGatiOther,
        if (d.mutraColorOther != null) 'mutraColorOther': d.mutraColorOther,
        if (d.gaitOtherFactor != null) 'gaitOtherFactor': d.gaitOtherFactor,
        if (d.visionOtherFactor != null) 'visionOtherFactor': d.visionOtherFactor,
        if (d.otherSounds != null) 'otherSounds': d.otherSounds,
      };

  Map<String, dynamic> _buildAyurvedic(AyurvedicAssessmentData d) => {
        'nadiGati': d.nadiGati,
        'mutraParikshaColor': d.mutraColor,
        'mutraParikshaFrequency': d.mutraFrequency,
        'malaPariksha': d.malaPariksha,
        'jihvaPariksha': d.jihvaPariksha,
        'shabdaParikshaSpeechPattern': d.speechPattern,
        'skinTexture': d.skinTexture,
        'temperature': d.temperature,
        'colorOfSclera': d.scleraColor,
        'drukParikshaAppearance': d.eyeAppearance,
        'visionComplaints': d.visionComplaints,
        'builds': d.bodyBuild,
        'gait': d.gait,
        'gunaPredominance': d.gunaPredominance,
        'agniParikshaAppearance': d.agniAppearance,
        'ojasStatus': d.ojasStatus,
        'signs': d.ojasSignsSelected?.join(', '),
        'mood': d.manasParikshaMood,
        'mentalClarity': d.mentalClarity,
        'doshaImbalance': d.doshaImbalanceSelected?.join(', '),
        'diet': d.treatmentDiet,
      };

  // ── Clinical (Physiotherapy only) ─────────────────────────────────────────
  Future<void> submitClinicalAssessment(
      int appointmentId, ClinicalAssessmentData d) async {
    await _post(appointmentId, draftType: 'Clinical', {
      'assessmentType': 'Clinical Assessment',
      ..._step1Fields(d),
      'physiotherapy': _buildPhysio(d),
      'extras': _physioExtras(d),
      'personalHistory': _buildPersonalHistory(
        medicalConditions: d.prevMedicalConditions,
        medicalSince: d.prevMedicalSince,
        surgicalProcedures: d.prevSurgicalProcedures,
        surgicalSince: d.prevSurgicalSince,
        currentMedications: d.currentMedications,
        additionalMedications: d.additionalMedications,
        drugAllergies: d.drugAllergies,
        pastFrom: d,
      ),
      ..._chiefComplaint(
        chiefComplaint: d.chiefComplaint,
        otherComplaints: d.otherComplaints,
        duration: d.chiefComplaintDuration,
        severity: d.chiefComplaintSeverity,
        hpi: d.historyOfPresentIllness,
        onset: d.onset,
      ),
    });
  }

  /// Structured Previous History payload (Previous History Assessment.docx).
  /// [pastFrom] is the physio-based assessment data object; its Past-History
  /// step fields are merged in so they persist (they used to be dropped).
  Map<String, dynamic> _buildPersonalHistory({
    List<String>? medicalConditions,
    String? medicalSince,
    List<String>? surgicalProcedures,
    String? surgicalSince,
    List<String>? currentMedications,
    String? additionalMedications,
    String? drugAllergies,
    dynamic pastFrom,
  }) =>
      {
        'medicalConditions': medicalConditions ?? <String>[],
        'medicalSince': medicalSince,
        'surgicalProcedures': surgicalProcedures ?? <String>[],
        'surgicalSince': surgicalSince,
        'currentMedications': currentMedications ?? <String>[],
        'additionalMedications': additionalMedications,
        'drugAllergies': drugAllergies,
        if (pastFrom != null) ..._pastHistoryFields(pastFrom),
      };

  /// Community treatment-plan / investigation fields — no backend columns, so
  /// they travel in `extras`.
  Map<String, dynamic> _communityExtras(dynamic d) => {
        if (d.provisional != null) 'provisional': d.provisional,
        if (d.specialTests != null) 'specialTests': d.specialTests,
        if (d.labInvestigations != null) 'labInvestigations': d.labInvestigations,
        if (d.xRay != null) 'xRay': d.xRay,
        if (d.mri != null) 'mri': d.mri,
        if (d.differencialDiagnosis != null)
          'differencialDiagnosis': d.differencialDiagnosis,
        if (d.shortTermGoals != null) 'shortTermGoals': d.shortTermGoals,
        if (d.longTermGoals != null) 'longTermGoals': d.longTermGoals,
        if (d.aimOfTreatment != null) 'aimOfTreatment': d.aimOfTreatment,
        if (d.planOfTreatment != null) 'planOfTreatment': d.planOfTreatment,
        if (d.numberOfSessions != null) 'numberOfSessions': d.numberOfSessions,
        if (d.followUpSessions != null) 'followUpSessions': d.followUpSessions,
        if (d.ergonomicAdvice != null) 'ergonomicAdvice': d.ergonomicAdvice,
        if (d.dietPlan != null) 'dietPlan': d.dietPlan,
        if (d.customJointStiffness != null)
          'customJointStiffness': d.customJointStiffness,
        if (d.consanguinity != null) 'consanguinity': d.consanguinity,
      };

  /// Top-level chief-complaint / proforma fields (collected in the chief
  /// complaints step) — sent so the backend persists them on the proforma.
  Map<String, dynamic> _chiefComplaint({
    String? chiefComplaint,
    List<String>? otherComplaints,
    String? duration,
    String? severity,
    String? hpi,
    String? onset,
  }) =>
      {
        if (chiefComplaint != null && chiefComplaint.trim().isNotEmpty)
          'chiefComplaint': chiefComplaint.trim(),
        if (duration != null && int.tryParse(duration) != null)
          'chiefComplaintDuration': int.parse(duration),
        if (severity != null && int.tryParse(severity) != null)
          'chiefComplaintSeverity': int.parse(severity),
        if (otherComplaints != null && otherComplaints.isNotEmpty)
          'otherComplaints': otherComplaints.join(', '),
        if (hpi != null && hpi.trim().isNotEmpty)
          'historyOfPresentIllness': hpi.trim(),
        // Was never sent, yet the parser reads it back — so onset always
        // reloaded blank.
        if (onset != null && onset.trim().isNotEmpty)
          'chiefComplaintOnset': onset.trim(),
      };

  Map<String, dynamic> _buildPhysio(ClinicalAssessmentData d) => {
        'VASAtRest': int.tryParse(d.painScaleAtRest ?? ''),
        'VASOnActivity': int.tryParse(d.painScaleOnActivity ?? ''),
        'VASPrecipitatingFactor': d.precipitatingFactor,
        'VASQualityOfPain': d.qualityOfPain?.join(', '),
        'VASSiteOfPain': d.siteOfPain?.join(', '),
        'VASTemporalVariation': d.temporalVariation,
        'swelling': d.swelling,
        'built': d.built,
        'nutrition': d.nutrition,
        'facialExpression': d.facialExpression,
        'conditionOfSkin': d.conditionOfSkin,
        'decubitus': d.decubitus?.join(', '),
        'redness': _boolStr(d.redness),
        'cyanosis': _boolStr(d.cyanosis),
        'jointStiffness': _boolStr(d.jointStiffness),
        'jointStiffnessDescription': d.customJointStiffness,
        'ROMSiteOfPain': d.affectedSites?.join(', '),
        'anteriorView': d.anteriorView,
        'lateralView': d.lateralView,
        'posteriorView': d.posteriorView,
        'gaitAssessment': d.gaitAssessmentList?.join(', '),
      };

  // ── Neurological ──────────────────────────────────────────────────────────
  Future<void> submitNeurologicalAssessment(
      int appointmentId, NeurologicalAssessmentData d) async {
    await _post(appointmentId, draftType: 'Neurological', {
      'assessmentType': 'Neurological Assessment',
      ..._step1Fields(d),
      'physiotherapy': _buildPhysioFromNeuro(d),
      'extras': _physioExtras(d),
      'neurological': _buildNeurological(d),
      'personalHistory': _buildPersonalHistory(
        medicalConditions: d.prevMedicalConditions,
        medicalSince: d.prevMedicalSince,
        surgicalProcedures: d.prevSurgicalProcedures,
        surgicalSince: d.prevSurgicalSince,
        currentMedications: d.currentMedications,
        additionalMedications: d.additionalMedications,
        drugAllergies: d.drugAllergies,
        pastFrom: d,
      ),
      ..._chiefComplaint(
        chiefComplaint: d.chiefComplaint,
        otherComplaints: d.otherComplaints,
        duration: d.chiefComplaintDuration,
        severity: d.chiefComplaintSeverity,
        hpi: d.historyOfPresentIllness,
        onset: d.onset,
      ),
    });
  }

  Map<String, dynamic> _buildPhysioFromNeuro(NeurologicalAssessmentData d) => {
        'VASPrecipitatingFactor': d.precipitatingFactor,
        'VASQualityOfPain': d.qualityOfPain?.join(', '),
        'VASSiteOfPain': d.siteOfPain?.join(', '),
        'VASTemporalVariation': d.temporalVariation,
        'swelling': d.swelling,
        'built': d.built,
        'nutrition': d.nutrition,
        'facialExpression': d.facialExpression,
        'conditionOfSkin': d.conditionOfSkin,
        'decubitus': d.decubitus?.join(', '),
        'redness': _boolStr(d.redness),
        'cyanosis': _boolStr(d.cyanosis),
        'jointStiffness': _boolStr(d.jointStiffness),
        'jointStiffnessDescription': d.customJointStiffness,
        'ROMSiteOfPain': d.affectedSites?.join(', '),
        'anteriorView': d.anteriorView,
        'lateralView': d.lateralView,
        'posteriorView': d.posteriorView,
        'gaitAssessment': d.gaitAssessmentList?.join(', '),
      };

  Map<String, dynamic> _buildNeurological(NeurologicalAssessmentData d) => {
        'gcs': double.tryParse(d.gcs ?? ''),
        'iq': double.tryParse(d.iq ?? ''),
        'memory': d.memory,
        'speech': d.speech,
        'redness': _boolStr(d.rednessExam),
        'emotionalStatus': _boolStr(d.emotionalStatus),
        'delusion': _boolStr(d.delusion),
        'halucination': _boolStr(d.hallucination),
        'tremors': d.tremors?.join(', '),
        'upperLimb': d.upperLimbSynergy,
        'lowerLimb': d.lowerLimbSynergy,
        'balanceTest': d.balanceTest?.join(', '),
      };

  // ── Community ─────────────────────────────────────────────────────────────
  Future<void> submitCommunityAssessment(
      int appointmentId, CommunityAssessmentData d) async {
    await _post(appointmentId, draftType: 'Community', {
      'assessmentType': 'Community Assessment',
      ..._step1Fields(d),
      'physiotherapy': _buildPhysioFromCommunity(d),
      'extras': {..._physioExtras(d), ..._communityExtras(d)},
      'community': _buildCommunity(d),
      'personalHistory': _buildPersonalHistory(
        medicalConditions: d.prevMedicalConditions,
        medicalSince: d.prevMedicalSince,
        surgicalProcedures: d.prevSurgicalProcedures,
        surgicalSince: d.prevSurgicalSince,
        currentMedications: d.currentMedications,
        additionalMedications: d.additionalMedications,
        drugAllergies: d.drugAllergies,
        pastFrom: d,
      ),
      ..._chiefComplaint(
        chiefComplaint: d.chiefComplaint,
        otherComplaints: d.otherComplaints,
        duration: d.chiefComplaintDuration,
        severity: d.chiefComplaintSeverity,
        hpi: d.historyOfPresentIllness,
        onset: d.onset,
      ),
      if (d.confirmatoryDiagnosis != null &&
          d.confirmatoryDiagnosis!.trim().isNotEmpty)
        'confirmatoryDiagnosis': d.confirmatoryDiagnosis!.trim(),
    });
  }

  Map<String, dynamic> _buildPhysioFromCommunity(CommunityAssessmentData d) => {
        'VASAtRest': int.tryParse(d.painScaleAtRest ?? ''),
        'VASOnActivity': int.tryParse(d.painScaleOnActivity ?? ''),
        'VASPrecipitatingFactor': d.precipitatingFactor,
        'VASQualityOfPain': d.qualityOfPain?.join(', '),
        'VASSiteOfPain': d.siteOfPain?.join(', '),
        'VASTemporalVariation': d.temporalVariation,
        'swelling': d.swelling,
        'built': d.built,
        'nutrition': d.nutrition,
        'facialExpression': d.facialExpression,
        'conditionOfSkin': d.conditionOfSkin,
        'decubitus': d.decubitus?.join(', '),
        'redness': _boolStr(d.redness),
        'cyanosis': _boolStr(d.cyanosis),
        'jointStiffness': _boolStr(d.jointStiffness),
        'jointStiffnessDescription': d.customJointStiffness,
        'ROMSiteOfPain': d.affectedSites?.join(', '),
        'anteriorView': d.anteriorView,
        'lateralView': d.lateralView,
        'posteriorView': d.posteriorView,
        'gaitAssessment': d.gaitAssessmentList?.join(', '),
      };

  Map<String, dynamic> _buildCommunity(CommunityAssessmentData d) => {
        'gScore': double.tryParse(d.gScore ?? ''),
        'lScore': double.tryParse(d.lScore ?? ''),
        'pScore': double.tryParse(d.pScore ?? ''),
        'aScore': double.tryParse(d.aScore ?? ''),
        'previousPregnancy': d.previousPregnancy,
        'maritalStatus': d.maritalStatus,
        'durationOfMarriageInYrs': d.durationOfMarriage,
        'menstrualHistory': d.menstrualHistory,
        'lmp': d.lmp,
        'edd': d.edd,
      };

  // ── GET and parse clinical data ───────────────────────────────────────────
  Future<ClinicalAssessmentData?> getExistingClinicalData(int appointmentId) async {
    final raw = await getAssessment(appointmentId);
    if (raw == null) return null;
    final p = raw['physiotherapy'] as Map<String, dynamic>? ?? const {};
    final ph = raw['personalHistory'] as Map<String, dynamic>?;
    final ex = raw['extras'] as Map<String, dynamic>?;
    return ClinicalAssessmentData(
      assessmentType: 'Clinical Assessment',
      // Patient-data (step 1) fields — round-trip so a reopened assessment
      // shows the saved occupation/address/dates/OPD-IPD-PT numbers.
      occupation: raw['occupation'] as String?,
      address: raw['address'] as String?,
      opdNumber: raw['opdNo']?.toString(),
      assessmentNumber: raw['assessmentNumber']?.toString(),
      ipdNumber: raw['ipdNo']?.toString(),
      ptNumber: raw['ptNo']?.toString(),
      // Past-history step (stored on personalHistory).
      sleep: ph?['sleep'] as String?,
      appetite: ph?['appetite'] as String?,
      diet: ph?['diet'] as String?,
      bowel: ph?['bowel'] as String?,
      bladder: ph?['bladder'] as String?,
      habits: ph?['habits'] as String?,
      customHabit: ph?['customHabit'] as String?,
      smokingDuration: ph?['smokingDuration'] as String?,
      alcoholDuration: ph?['alcoholDuration'] as String?,
      tobaccoDuration: ph?['tobaccoDuration'] as String?,
      physiotherapy: ph?['physiotherapyBefore'] as String?,
      medicalHistory: _strList(ph?['medicalHistory']),
      familyHistory: _strList(ph?['familyHistory']),
      surgicalHistory: ph?['surgicalHistory'] as String?,
      // Observation fields carried in `extras`.
      skinColour: ex?['skinColour'] as String?,
      clubbings: ex?['clubbings'] as String?,
      relievingFactor: ex?['relievingFactor'] as String?,
      customRelievingFactor: ex?['customRelievingFactor'] as String?,
      customPrecipitatingFactor: ex?['customPrecipitatingFactor'] as String?,
      romData: _romData(ex?['romData']),
      dateOfAdmission: raw['dateOfAdmission'] != null
          ? DateTime.tryParse(raw['dateOfAdmission'].toString())
          : null,
      dateOfAssessment: raw['dateOfAssessment'] != null
          ? DateTime.tryParse(raw['dateOfAssessment'].toString())
          : null,
      // Chief complaints (stored at proforma level)
      chiefComplaint: raw['chiefComplaint'] as String?,
      otherComplaints: _splitCsv(raw['otherComplaints'] as String?),
      chiefComplaintDuration: raw['chiefComplaintDuration']?.toString(),
      chiefComplaintSeverity: raw['chiefComplaintSeverity']?.toString(),
      onset: raw['chiefComplaintOnset'] as String?,
      historyOfPresentIllness: raw['historyOfPresentIllness'] as String?,
      prevMedicalConditions: _strList(ph?['medicalConditions']),
      prevMedicalSince: ph?['medicalSince'] as String?,
      prevSurgicalProcedures: _strList(ph?['surgicalProcedures']),
      prevSurgicalSince: ph?['surgicalSince'] as String?,
      currentMedications: _strList(ph?['currentMedications']),
      additionalMedications: ph?['additionalMedications'] as String?,
      drugAllergies: ph?['drugAllergies'] as String?,
      painScaleAtRest: p['VASAtRest']?.toString(),
      painScaleOnActivity: p['VASOnActivity']?.toString(),
      precipitatingFactor: p['VASPrecipitatingFactor'] as String?,
      qualityOfPain: _splitCsv(p['VASQualityOfPain'] as String?),
      siteOfPain: _splitCsv(p['VASSiteOfPain'] as String?),
      temporalVariation: p['VASTemporalVariation'] as String?,
      swelling: p['swelling'] as String?,
      built: p['built'] as String?,
      nutrition: p['nutrition'] as String?,
      facialExpression: p['facialExpression'] as String?,
      conditionOfSkin: p['conditionOfSkin'] as String?,
      decubitus: _splitCsv(p['decubitus'] as String?),
      redness: _boolToPresent(p['redness']),
      cyanosis: _boolToPresent(p['cyanosis']),
      jointStiffness: _boolToPresent(p['jointStiffness']),
      customJointStiffness: p['jointStiffnessDescription'] as String?,
      affectedSites: _splitCsv(p['ROMSiteOfPain'] as String?),
      anteriorView: p['anteriorView'] as String?,
      lateralView: p['lateralView'] as String?,
      posteriorView: p['posteriorView'] as String?,
      gaitAssessmentList: _splitCsv(p['gaitAssessment'] as String?),
    );
  }

  // ── GET and parse neurological data ───────────────────────────────────────
  Future<NeurologicalAssessmentData?> getExistingNeurologicalData(
      int appointmentId) async {
    final raw = await getAssessment(appointmentId);
    if (raw == null) return null;
    final p = raw['physiotherapy'] as Map<String, dynamic>? ?? const {};
    final n = raw['neurological'] as Map<String, dynamic>?;
    final ph = raw['personalHistory'] as Map<String, dynamic>?;
    final ex = raw['extras'] as Map<String, dynamic>?;
    // Nothing neuro-specific saved → let the caller fall back to a blank form.
    if (n == null && raw['historyOfPresentIllness'] == null) return null;
    return NeurologicalAssessmentData(
      assessmentType: 'Neurological Assessment',
      // Patient-data (step 1) fields — round-trip so a reopened assessment
      // shows the saved occupation/address/dates/OPD-IPD-PT numbers.
      occupation: raw['occupation'] as String?,
      address: raw['address'] as String?,
      opdNumber: raw['opdNo']?.toString(),
      assessmentNumber: raw['assessmentNumber']?.toString(),
      ipdNumber: raw['ipdNo']?.toString(),
      ptNumber: raw['ptNo']?.toString(),
      // Past-history step (stored on personalHistory).
      sleep: ph?['sleep'] as String?,
      appetite: ph?['appetite'] as String?,
      diet: ph?['diet'] as String?,
      bowel: ph?['bowel'] as String?,
      bladder: ph?['bladder'] as String?,
      habits: ph?['habits'] as String?,
      customHabit: ph?['customHabit'] as String?,
      smokingDuration: ph?['smokingDuration'] as String?,
      alcoholDuration: ph?['alcoholDuration'] as String?,
      tobaccoDuration: ph?['tobaccoDuration'] as String?,
      physiotherapy: ph?['physiotherapyBefore'] as String?,
      medicalHistory: _strList(ph?['medicalHistory']),
      familyHistory: _strList(ph?['familyHistory']),
      surgicalHistory: ph?['surgicalHistory'] as String?,
      // Observation fields carried in `extras`.
      skinColour: ex?['skinColour'] as String?,
      clubbings: ex?['clubbings'] as String?,
      relievingFactor: ex?['relievingFactor'] as String?,
      customRelievingFactor: ex?['customRelievingFactor'] as String?,
      customPrecipitatingFactor: ex?['customPrecipitatingFactor'] as String?,
      romData: _romData(ex?['romData']),
      dateOfAdmission: raw['dateOfAdmission'] != null
          ? DateTime.tryParse(raw['dateOfAdmission'].toString())
          : null,
      dateOfAssessment: raw['dateOfAssessment'] != null
          ? DateTime.tryParse(raw['dateOfAssessment'].toString())
          : null,
      chiefComplaint: raw['chiefComplaint'] as String?,
      otherComplaints: _splitCsv(raw['otherComplaints'] as String?),
      chiefComplaintDuration: raw['chiefComplaintDuration']?.toString(),
      chiefComplaintSeverity: raw['chiefComplaintSeverity']?.toString(),
      onset: raw['chiefComplaintOnset'] as String?,
      historyOfPresentIllness: raw['historyOfPresentIllness'] as String?,
      // Personal history
      prevMedicalConditions: _strList(ph?['medicalConditions']),
      prevMedicalSince: ph?['medicalSince'] as String?,
      prevSurgicalProcedures: _strList(ph?['surgicalProcedures']),
      prevSurgicalSince: ph?['surgicalSince'] as String?,
      currentMedications: _strList(ph?['currentMedications']),
      additionalMedications: ph?['additionalMedications'] as String?,
      drugAllergies: ph?['drugAllergies'] as String?,
      // Shared physiotherapy observations
      precipitatingFactor: p['VASPrecipitatingFactor'] as String?,
      qualityOfPain: _splitCsv(p['VASQualityOfPain'] as String?),
      siteOfPain: _splitCsv(p['VASSiteOfPain'] as String?),
      temporalVariation: p['VASTemporalVariation'] as String?,
      swelling: p['swelling'] as String?,
      built: p['built'] as String?,
      nutrition: p['nutrition'] as String?,
      facialExpression: p['facialExpression'] as String?,
      conditionOfSkin: p['conditionOfSkin'] as String?,
      decubitus: _splitCsv(p['decubitus'] as String?),
      redness: _boolToPresent(p['redness']),
      cyanosis: _boolToPresent(p['cyanosis']),
      jointStiffness: _boolToPresent(p['jointStiffness']),
      customJointStiffness: p['jointStiffnessDescription'] as String?,
      affectedSites: _splitCsv(p['ROMSiteOfPain'] as String?),
      anteriorView: p['anteriorView'] as String?,
      lateralView: p['lateralView'] as String?,
      posteriorView: p['posteriorView'] as String?,
      gaitAssessmentList: _splitCsv(p['gaitAssessment'] as String?),
      // Neuro-specific exam
      gcs: n?['gcs']?.toString(),
      iq: n?['iq']?.toString(),
      memory: n?['memory'] as String?,
      speech: n?['speech'] as String?,
      rednessExam: _boolToPresent(n?['redness']),
      emotionalStatus: _boolToPresent(n?['emotionalStatus']),
      delusion: _boolToPresent(n?['delusion']),
      hallucination: _boolToPresent(n?['halucination']),
      tremors: _splitCsv(n?['tremors'] as String?),
      upperLimbSynergy: n?['upperLimb'] as String?,
      lowerLimbSynergy: n?['lowerLimb'] as String?,
      balanceTest: _splitCsv(n?['balanceTest'] as String?),
    );
  }

  // ── GET and parse community data ──────────────────────────────────────────
  Future<CommunityAssessmentData?> getExistingCommunityData(
      int appointmentId) async {
    final raw = await getAssessment(appointmentId);
    if (raw == null) return null;
    final p = raw['physiotherapy'] as Map<String, dynamic>? ?? const {};
    final c = raw['community'] as Map<String, dynamic>?;
    final ph = raw['personalHistory'] as Map<String, dynamic>?;
    final ex = raw['extras'] as Map<String, dynamic>?;
    if (c == null && raw['historyOfPresentIllness'] == null) return null;
    return CommunityAssessmentData(
      assessmentType: 'Community Assessment',
      // Patient-data (step 1) fields — round-trip so a reopened assessment
      // shows the saved occupation/address/dates/OPD-IPD-PT numbers.
      occupation: raw['occupation'] as String?,
      address: raw['address'] as String?,
      opdNumber: raw['opdNo']?.toString(),
      assessmentNumber: raw['assessmentNumber']?.toString(),
      ipdNumber: raw['ipdNo']?.toString(),
      ptNumber: raw['ptNo']?.toString(),
      // Past-history step (stored on personalHistory).
      sleep: ph?['sleep'] as String?,
      appetite: ph?['appetite'] as String?,
      diet: ph?['diet'] as String?,
      bowel: ph?['bowel'] as String?,
      bladder: ph?['bladder'] as String?,
      habits: ph?['habits'] as String?,
      customHabit: ph?['customHabit'] as String?,
      smokingDuration: ph?['smokingDuration'] as String?,
      alcoholDuration: ph?['alcoholDuration'] as String?,
      tobaccoDuration: ph?['tobaccoDuration'] as String?,
      physiotherapy: ph?['physiotherapyBefore'] as String?,
      medicalHistory: _strList(ph?['medicalHistory']),
      familyHistory: _strList(ph?['familyHistory']),
      surgicalHistory: ph?['surgicalHistory'] as String?,
      // Observation fields carried in `extras`.
      skinColour: ex?['skinColour'] as String?,
      clubbings: ex?['clubbings'] as String?,
      relievingFactor: ex?['relievingFactor'] as String?,
      customRelievingFactor: ex?['customRelievingFactor'] as String?,
      customPrecipitatingFactor: ex?['customPrecipitatingFactor'] as String?,
      romData: _romData(ex?['romData']),
      // Community treatment plan / investigations (from `extras`).
      provisional: ex?['provisional'] as String?,
      specialTests: ex?['specialTests'] as String?,
      labInvestigations: ex?['labInvestigations'] as String?,
      xRay: ex?['xRay'] as String?,
      mri: ex?['mri'] as String?,
      differencialDiagnosis: ex?['differencialDiagnosis'] as String?,
      shortTermGoals: ex?['shortTermGoals'] as String?,
      longTermGoals: ex?['longTermGoals'] as String?,
      aimOfTreatment: ex?['aimOfTreatment'] as String?,
      planOfTreatment: ex?['planOfTreatment'] as String?,
      numberOfSessions: ex?['numberOfSessions'] as String?,
      followUpSessions: ex?['followUpSessions'] as String?,
      ergonomicAdvice: ex?['ergonomicAdvice'] as String?,
      dietPlan: ex?['dietPlan'] as String?,
      customJointStiffness: ex?['customJointStiffness'] as String?,
      dateOfAdmission: raw['dateOfAdmission'] != null
          ? DateTime.tryParse(raw['dateOfAdmission'].toString())
          : null,
      dateOfAssessment: raw['dateOfAssessment'] != null
          ? DateTime.tryParse(raw['dateOfAssessment'].toString())
          : null,
      chiefComplaint: raw['chiefComplaint'] as String?,
      otherComplaints: _splitCsv(raw['otherComplaints'] as String?),
      chiefComplaintDuration: raw['chiefComplaintDuration']?.toString(),
      chiefComplaintSeverity: raw['chiefComplaintSeverity']?.toString(),
      onset: raw['chiefComplaintOnset'] as String?,
      historyOfPresentIllness: raw['historyOfPresentIllness'] as String?,
      confirmatoryDiagnosis: raw['confirmatoryDiagnosis'] as String?,
      // Personal history
      prevMedicalConditions: _strList(ph?['medicalConditions']),
      prevMedicalSince: ph?['medicalSince'] as String?,
      prevSurgicalProcedures: _strList(ph?['surgicalProcedures']),
      prevSurgicalSince: ph?['surgicalSince'] as String?,
      currentMedications: _strList(ph?['currentMedications']),
      additionalMedications: ph?['additionalMedications'] as String?,
      drugAllergies: ph?['drugAllergies'] as String?,
      // Shared physiotherapy observations
      painScaleAtRest: p['VASAtRest']?.toString(),
      painScaleOnActivity: p['VASOnActivity']?.toString(),
      precipitatingFactor: p['VASPrecipitatingFactor'] as String?,
      qualityOfPain: _splitCsv(p['VASQualityOfPain'] as String?),
      siteOfPain: _splitCsv(p['VASSiteOfPain'] as String?),
      temporalVariation: p['VASTemporalVariation'] as String?,
      swelling: p['swelling'] as String?,
      built: p['built'] as String?,
      nutrition: p['nutrition'] as String?,
      facialExpression: p['facialExpression'] as String?,
      conditionOfSkin: p['conditionOfSkin'] as String?,
      decubitus: _splitCsv(p['decubitus'] as String?),
      redness: _boolToPresent(p['redness']),
      cyanosis: _boolToPresent(p['cyanosis']),
      jointStiffness: _boolToPresent(p['jointStiffness']),
      affectedSites: _splitCsv(p['ROMSiteOfPain'] as String?),
      anteriorView: p['anteriorView'] as String?,
      lateralView: p['lateralView'] as String?,
      posteriorView: p['posteriorView'] as String?,
      gaitAssessmentList: _splitCsv(p['gaitAssessment'] as String?),
      // Community-specific
      gScore: c?['gScore']?.toString(),
      lScore: c?['lScore']?.toString(),
      pScore: c?['pScore']?.toString(),
      aScore: c?['aScore']?.toString(),
      previousPregnancy: c?['previousPregnancy'] as String?,
      maritalStatus: c?['maritalStatus'] as String?,
      durationOfMarriage: c?['durationOfMarriageInYrs'] as int?,
      consanguinity: c?['consanguinity']?.toString(),
      menstrualHistory: c?['menstrualHistory'] as String?,
      lmp: c?['lmp'] as String?,
      edd: c?['edd'] as String?,
    );
  }

  // ── GET and parse ayurvedic data ──────────────────────────────────────────
  Future<AyurvedicAssessmentData?> getExistingAyurvedicData(int appointmentId) async {
    final raw = await getAssessment(appointmentId);
    if (raw == null) return null;
    final a = raw['ayurvedic'] as Map<String, dynamic>?;
    if (a == null) return null;
    final d = AyurvedicAssessmentData();
    d.nadiGati = a['nadiGati'] as String?;
    d.mutraColor = a['mutraParikshaColor'] as String?;
    d.mutraFrequency = a['mutraParikshaFrequency'] as String?;
    d.malaPariksha = a['malaPariksha'] as String?;
    d.jihvaPariksha = a['jihvaPariksha'] as String?;
    d.speechPattern = a['shabdaParikshaSpeechPattern'] as String?;
    d.skinTexture = a['skinTexture'] as String?;
    d.temperature = a['temperature'] as String?;
    d.scleraColor = a['colorOfSclera'] as String?;
    d.eyeAppearance = a['drukParikshaAppearance'] as String?;
    d.visionComplaints = a['visionComplaints'] as String?;
    d.bodyBuild = a['builds'] as String?;
    d.gait = a['gait'] as String?;
    d.gunaPredominance = a['gunaPredominance'] as String?;
    d.agniAppearance = a['agniParikshaAppearance'] as String?;
    d.ojasStatus = a['ojasStatus'] as String?;
    d.ojasSignsSelected = _splitCsv(a['signs'] as String?);
    d.manasParikshaMood = a['mood'] as String?;
    d.mentalClarity = a['mentalClarity'] as String?;
    d.doshaImbalanceSelected = _splitCsv(a['doshaImbalance'] as String?);
    d.treatmentDiet = a['diet'] as String?;

    // Chief complaints (stored at proforma level).
    d.commonComplaint = raw['chiefComplaint'] as String?;
    d.otherComplaints = _splitCsv(raw['otherComplaints'] as String?);
    d.chiefComplaintDuration = raw['chiefComplaintDuration']?.toString();
    d.chiefComplaintSeverity = raw['chiefComplaintSeverity']?.toString();

    // History (stored on personalHistory).
    final ph = raw['personalHistory'] as Map<String, dynamic>?;
    d.knownConditions = _strList(ph?['medicalConditions']);
    d.pastSurgeries = _strList(ph?['surgicalProcedures'])?.join(', ');
    d.currentMedications = _strList(ph?['currentMedications'])?.join(', ');
    d.drugAllergyDetails = ph?['drugAllergies'] as String?;

    // Fields with no structured column travel in `extras`.
    final ex = raw['extras'] as Map<String, dynamic>?;
    d.consultationDate = ex?['consultationDate'] != null
        ? DateTime.tryParse(ex!['consultationDate'].toString())
        : null;
    d.consultationTime = _parseTimeOfDay(ex?['consultationTime'] as String?);
    d.consultationMode = ex?['consultationMode'] as String?;
    d.allergyType = ex?['allergyType'] as String?;
    d.foodAllergyDetails = ex?['foodAllergyDetails'] as String?;
    d.environmentalAllergyDetails = ex?['environmentalAllergyDetails'] as String?;
    d.familyConditions = _strList(ex?['familyConditions']);
    d.dietType = ex?['dietType'] as String?;
    d.dietHabits = ex?['dietHabits'] as String?;
    d.sleepPattern = ex?['sleepPattern'] as String?;
    d.dhatuImbalanceSelected = _strList(ex?['dhatuImbalanceSelected']);
    d.dhatuImbalanceDetails = ex?['dhatuImbalanceDetails'] as String?;
    d.doshaImbalanceDetails = ex?['doshaImbalanceDetails'] as String?;
    d.treatmentExercises = _strList(ex?['treatmentExercises']);
    d.treatmentLifestyle = ex?['treatmentLifestyle'] as String?;
    d.nadiGatiOther = ex?['nadiGatiOther'] as String?;
    d.mutraColorOther = ex?['mutraColorOther'] as String?;
    d.gaitOtherFactor = ex?['gaitOtherFactor'] as String?;
    d.visionOtherFactor = ex?['visionOtherFactor'] as String?;
    d.otherSounds = ex?['otherSounds'] as String?;
    return d;
  }

  List<String>? _splitCsv(String? s) {
    if (s == null || s.isEmpty) return null;
    return s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  /// Parse a JSON array of strings (structured Previous History lists).
  List<String>? _strList(dynamic v) {
    if (v is List) {
      return v.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }
    return null;
  }

  String? _boolToPresent(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v ? 'Present' : 'Absent';
    return null;
  }

  // ── GET existing assessment ───────────────────────────────────────────────
  Future<Map<String, dynamic>?> getAssessment(int appointmentId) async {
    final url = '$_base/appointments/$appointmentId/assessment';
    final cacheKey = 'assessment_cache_$appointmentId';
    http.Response response;
    try {
      response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
    } catch (e) {
      // Offline — serve the cached assessment so it's viewable/editable
      // during an offline consultation (CR #25).
      final cached = await _storage.read(key: cacheKey);
      if (cached != null) return jsonDecode(cached) as Map<String, dynamic>;
      rethrow;
    }
    if (response.statusCode == 200) {
      await _storage.write(key: cacheKey, value: response.body);
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    if (response.statusCode == 404 || response.statusCode == 500) return null;
    throw Exception('Failed to load assessment (${response.statusCode})');
  }

  // ── DELETE assessment ─────────────────────────────────────────────────────
  Future<void> deleteAssessment(int appointmentId) async {
    final url = '$_base/appointments/$appointmentId/assessment';
    final response = await http
        .delete(Uri.parse(url), headers: await _headers())
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('Failed to delete assessment (${response.statusCode})');
    }
  }

  // ── helpers ───────────────────────────────────────────────────────────────
  bool? _boolStr(String? v) {
    if (v == null) return null;
    return v.toLowerCase() == 'present' || v.toLowerCase() == 'true';
  }
}
