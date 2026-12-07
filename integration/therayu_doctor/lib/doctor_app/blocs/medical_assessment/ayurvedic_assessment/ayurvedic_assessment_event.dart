import 'package:therayu_doctor/doctor_app/models/medical_assessment/ayurvedic_assessment_data.dart';

abstract class AssessmentEvent {}

class LoadExistingAyurvedicAssessment extends AssessmentEvent {}

/// Resume the locally-saved draft that [LoadExistingAyurvedicAssessment] found.
class ResumeAyurvedicDraft extends AssessmentEvent {}

/// Discard the local draft and start a fresh (patient-prefilled) assessment.
class DiscardAyurvedicDraft extends AssessmentEvent {}

class UpdatePatientData extends AssessmentEvent {
  final AyurvedicAssessmentData patientData;
  UpdatePatientData(this.patientData);
}

class UpdateChiefComplaints extends AssessmentEvent {
  final AyurvedicAssessmentData complaintsData;
  UpdateChiefComplaints(this.complaintsData);
}

class UpdateMedicalHistory extends AssessmentEvent {
  final AyurvedicAssessmentData medicalHistoryData;
  UpdateMedicalHistory(this.medicalHistoryData);
}

class UpdateAshtavidhaPariksha extends AssessmentEvent {
  final AyurvedicAssessmentData ashtavidhaParikshaData;
  UpdateAshtavidhaPariksha(this.ashtavidhaParikshaData);
}

class UpdateAshtavidhaParikshaP2 extends AssessmentEvent {
  final AyurvedicAssessmentData ashtavidhaParikshaP2Data;
  UpdateAshtavidhaParikshaP2(this.ashtavidhaParikshaP2Data);
}

class UpdateAdditionalParameters extends AssessmentEvent {
  final AyurvedicAssessmentData additionalParametersData;
  UpdateAdditionalParameters(this.additionalParametersData);
}

class UpdateDiagnosisFormulation extends AssessmentEvent {
  final AyurvedicAssessmentData diagnosisFormulationData;
  UpdateDiagnosisFormulation(this.diagnosisFormulationData);
}

class GoToStep extends AssessmentEvent {
  final int stepIndex;
  GoToStep(this.stepIndex);
}
