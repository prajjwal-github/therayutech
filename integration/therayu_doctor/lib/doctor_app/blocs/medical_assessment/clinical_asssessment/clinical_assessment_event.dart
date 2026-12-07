import 'package:therayu_doctor/doctor_app/models/medical_assessment/clinical_assessment_data.dart';

abstract class ClinicalAssessmentEvent {}

class LoadExistingClinicalAssessment extends ClinicalAssessmentEvent {}

/// Resume the locally-saved draft that [LoadExistingClinicalAssessment] found.
class ResumeClinicalDraft extends ClinicalAssessmentEvent {}

/// Discard the local draft and start a fresh (patient-prefilled) assessment.
class DiscardClinicalDraft extends ClinicalAssessmentEvent {}

class UpdatePatientData extends ClinicalAssessmentEvent {
  final ClinicalAssessmentData patientData;
  UpdatePatientData(this.patientData);
}

class UpdateChiefComplaints extends ClinicalAssessmentEvent {
  final ClinicalAssessmentData complaintsData;
  UpdateChiefComplaints(this.complaintsData);
}

class UpdateHistory extends ClinicalAssessmentEvent {
  final ClinicalAssessmentData historyData;
  UpdateHistory(this.historyData);
}

class UpdateObservations extends ClinicalAssessmentEvent {
  final ClinicalAssessmentData observationsData;
  UpdateObservations(this.observationsData);
}

class GoToStep extends ClinicalAssessmentEvent {
  final int stepIndex;
  GoToStep(this.stepIndex);
}
