import 'package:therayu_doctor/doctor_app/models/medical_assessment/community_assesssment_data.dart';

abstract class CommunityAssessmentEvent {}

// Pre-fill patient identity (name/age/sex) from the patient record.
class PrefillPatientIdentity extends CommunityAssessmentEvent {}

/// Resume the locally-saved draft that [PrefillPatientIdentity] found.
class ResumeCommunityDraft extends CommunityAssessmentEvent {}

/// Discard the local draft and start a fresh (patient-prefilled) assessment.
class DiscardCommunityDraft extends CommunityAssessmentEvent {}

class UpdatePatientData extends CommunityAssessmentEvent {
  final CommunityAssessmentData patientData;
  UpdatePatientData(this.patientData);
}

class UpdateChiefComplaints extends CommunityAssessmentEvent {
  final CommunityAssessmentData complaintsData;
  UpdateChiefComplaints(this.complaintsData);
}

class UpdateHistory extends CommunityAssessmentEvent {
  final CommunityAssessmentData historyData;
  UpdateHistory(this.historyData);
}

class UpdateObservations extends CommunityAssessmentEvent {
  final CommunityAssessmentData observationsData;
  UpdateObservations(this.observationsData);
}

class UpdatePostnatal extends CommunityAssessmentEvent {
  final CommunityAssessmentData postnatalData;
  UpdatePostnatal(this.postnatalData);
}

class UpdateDiagnosis extends CommunityAssessmentEvent {
  final CommunityAssessmentData diagnosisData;
  UpdateDiagnosis(this.diagnosisData);
}

class UpdatePhysiotherapyTreatment extends CommunityAssessmentEvent {
  final CommunityAssessmentData physiotherapyData;
  UpdatePhysiotherapyTreatment(this.physiotherapyData);
}

class GoToStep extends CommunityAssessmentEvent {
  final int stepIndex;
  GoToStep(this.stepIndex);
}
