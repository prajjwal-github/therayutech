import 'package:therayu_doctor/doctor_app/models/medical_assessment/neurological_assessment_data.dart';

abstract class NeurologicalAssessmentEvent {}

// Pre-fill patient identity (name/age/sex) from the patient record.
class PrefillPatientIdentity extends NeurologicalAssessmentEvent {}

/// Resume the locally-saved draft that [PrefillPatientIdentity] found.
class ResumeNeurologicalDraft extends NeurologicalAssessmentEvent {}

/// Discard the local draft and start a fresh (patient-prefilled) assessment.
class DiscardNeurologicalDraft extends NeurologicalAssessmentEvent {}

// step 1 - patient data
class UpdatePatientData extends NeurologicalAssessmentEvent {
  final NeurologicalAssessmentData patientData;
  UpdatePatientData(this.patientData);
}

// Step 2 - Chief Complaints and Assessment events
class UpdateChiefComplaints extends NeurologicalAssessmentEvent {
  final NeurologicalAssessmentData complaintsData;
  UpdateChiefComplaints(this.complaintsData);
}

// STEP 3 - Past & Personal History
class UpdatePastPersonalHistory extends NeurologicalAssessmentEvent {
  final NeurologicalAssessmentData historyData;
  UpdatePastPersonalHistory(this.historyData);
}

// Step 4 - Physical Examination & Observations
class UpdateObservations extends NeurologicalAssessmentEvent {
  final NeurologicalAssessmentData observationsData;
  UpdateObservations(this.observationsData);
}

// Step 5 - Neurological Examination
class UpdateNeurologicalExam extends NeurologicalAssessmentEvent {
  final NeurologicalAssessmentData examData;
  UpdateNeurologicalExam(this.examData);
}

class GoToStep extends NeurologicalAssessmentEvent {
  final int stepIndex;
  GoToStep(this.stepIndex);
}
