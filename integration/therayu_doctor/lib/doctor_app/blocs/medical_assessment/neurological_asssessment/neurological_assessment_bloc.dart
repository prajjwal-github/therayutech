import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/neurological_assessment_data.dart';
import 'package:therayu_doctor/services/assessment_draft_store.dart';
import 'package:therayu_doctor/services/assessment_service.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/patient_profile_service.dart';
import 'neurological_assessment_event.dart';
import 'neurological_assessment_state.dart';

class NeurologicalAssessmentBloc
    extends Bloc<NeurologicalAssessmentEvent, NeurologicalAssessmentState> {
  final int appointmentId;
  final int patientId;

  static const _draftType = 'Neurological';

  NeurologicalAssessmentBloc({this.appointmentId = 0, this.patientId = 0})
    // Start in Loading so the step widgets aren't built (and don't cache empty
    // controllers) until the saved data has been fetched.
    : super(NeurologicalAssessmentLoading()) {
    // event handlers per step
    on<PrefillPatientIdentity>(_onPrefillPatientIdentity);
    on<ResumeNeurologicalDraft>(_onResumeDraft);
    on<DiscardNeurologicalDraft>(_onDiscardDraft);
    on<UpdatePatientData>(_onUpdatePatientData);
    on<UpdateChiefComplaints>(_onUpdateChiefComplaints);
    on<UpdatePastPersonalHistory>(_onUpdatePastPersonalHistory);
    on<UpdateObservations>(_onUpdateObservations);
    on<UpdateNeurologicalExam>(_onUpdateNeurologicalExam);
    on<GoToStep>(_onGoToStep);
  }

  // Autosave every edit/step change to the on-device draft. Gated to
  // Loaded→Loaded transitions so the initial load and resume/discard don't
  // create or duplicate a draft.
  @override
  void onChange(Change<NeurologicalAssessmentState> change) {
    super.onChange(change);
    final cur = change.currentState;
    final next = change.nextState;
    if (cur is NeurologicalAssessmentLoaded &&
        next is NeurologicalAssessmentLoaded) {
      AssessmentDraftStore.instance.saveDebounced(
        _draftType,
        appointmentId,
        patientId,
        step: next.stepIndex,
        data: next.data.toJson(),
      );
    }
  }

  void _onResumeDraft(
    ResumeNeurologicalDraft event,
    Emitter<NeurologicalAssessmentState> emit,
  ) {
    final s = state;
    if (s is NeurologicalAssessmentDraftAvailable) {
      emit(NeurologicalAssessmentLoaded(stepIndex: s.stepIndex, data: s.data));
    }
  }

  Future<void> _onDiscardDraft(
    DiscardNeurologicalDraft event,
    Emitter<NeurologicalAssessmentState> emit,
  ) async {
    await AssessmentDraftStore.instance
        .clear(_draftType, appointmentId, patientId);
    final data = await _prefillIdentity(
        NeurologicalAssessmentData(assessmentType: 'Neurological Assessment'));
    emit(NeurologicalAssessmentLoaded(stepIndex: 0, data: data));
  }

  /// Pre-fill patient identity (name/age/sex/occupation) from the patient
  /// record. Best-effort — failure leaves the form editable.
  Future<NeurologicalAssessmentData> _prefillIdentity(
      NeurologicalAssessmentData data) async {
    if (patientId <= 0) return data;
    try {
      final drId = await AuthService.getDoctorId();
      if (drId == null) return data;
      final patient =
          await PatientProfileService().fetchPatientProfile(drId, patientId);
      return data.copyWith(
        fullName: patient.patientFullName.isNotEmpty
            ? patient.patientFullName
            : data.fullName,
        age: patient.age ?? data.age,
        sex: patient.gender ?? data.sex,
        occupation: (data.occupation == null || data.occupation!.isEmpty)
            ? patient.occupation
            : data.occupation,
      );
    } catch (_) {
      return data;
    }
  }

  // generic method to handle state updates with error handling
  void _safeUpdateState<T extends NeurologicalAssessmentEvent>(
    T event,
    Emitter<NeurologicalAssessmentState> emit,
    NeurologicalAssessmentData Function(NeurologicalAssessmentData)
    updateFunction,
    String errorMessage,
  ) {
    final currentState = state;
    if (currentState is! NeurologicalAssessmentLoaded) return;

    try {
      final updatedData = updateFunction(currentState.data);
      emit(currentState.copyWith(data: updatedData));
    } catch (e) {
      emit(NeurologicalAssessmentError(message: '$errorMessage: $e'));
    }
  }

  // Load any previously-saved assessment (so the doctor can view/edit it),
  // then pre-fill patient identity (name/age/sex) from the patient record.
  Future<void> _onPrefillPatientIdentity(
    PrefillPatientIdentity event,
    Emitter<NeurologicalAssessmentState> emit,
  ) async {
    final current = state;
    final int startStep =
        current is NeurologicalAssessmentLoaded ? current.stepIndex : 0;
    NeurologicalAssessmentData data = current is NeurologicalAssessmentLoaded
        ? current.data
        : NeurologicalAssessmentData(assessmentType: 'Neurological Assessment');

    // Stay in Loading until everything is fetched, so steps build once with the
    // saved data instead of caching an empty form first.
    emit(NeurologicalAssessmentLoading());

    // 1) Load existing saved (completed) data for this appointment.
    bool serverFound = false;
    if (appointmentId > 0) {
      try {
        final existing =
            await AssessmentService().getExistingNeurologicalData(appointmentId);
        if (existing != null) {
          data = existing;
          serverFound = true;
        }
      } catch (_) {
        // best-effort; fall back to blank form
      }
    }

    if (serverFound) {
      // Completed assessment on the server wins — drop any stale local draft.
      await AssessmentDraftStore.instance
          .clear(_draftType, appointmentId, patientId);
    } else {
      // No server assessment — offer a local draft if one was saved.
      final draft = await AssessmentDraftStore.instance
          .load(_draftType, appointmentId, patientId);
      if (draft != null && draft['data'] is Map) {
        emit(NeurologicalAssessmentDraftAvailable(
          stepIndex: (draft['step'] as int?) ?? 0,
          data: NeurologicalAssessmentData.fromJson(
              Map<String, dynamic>.from(draft['data'] as Map)),
          savedAt: draft['savedAt'] as String?,
        ));
        return;
      }
    }

    // 2) Pre-fill patient identity on top.
    data = await _prefillIdentity(data);

    emit(NeurologicalAssessmentLoaded(stepIndex: startStep, data: data));
  }

  // Step 1: Patient Data
  void _onUpdatePatientData(
    UpdatePatientData event,
    Emitter<NeurologicalAssessmentState> emit,
  ) {
    _safeUpdateState(
      event,
      emit,
      (data) => data.copyWith(
        fullName: event.patientData.fullName,
        age: event.patientData.age,
        sex: event.patientData.sex,
        occupation: event.patientData.occupation,
        address: event.patientData.address,
        dateOfAdmission: event.patientData.dateOfAdmission,
        dateOfAssessment: event.patientData.dateOfAssessment,
        opdNumber: event.patientData.opdNumber,
        ipdNumber: event.patientData.ipdNumber,
        ptNumber: event.patientData.ptNumber,
      ),
      'Failed to update patient data',
    );
  }

  // Step 2: Chief Complaints
  void _onUpdateChiefComplaints(
    UpdateChiefComplaints event,
    Emitter<NeurologicalAssessmentState> emit,
  ) {
    _safeUpdateState(
      event,
      emit,
      (data) => data.copyWith(
        chiefComplaint: event.complaintsData.chiefComplaint,
        otherComplaints: event.complaintsData.otherComplaints,
        chiefComplaintDuration: event.complaintsData.chiefComplaintDuration,
        chiefComplaintSeverity: event.complaintsData.chiefComplaintSeverity,
        historyOfPresentIllness: event.complaintsData.historyOfPresentIllness,
        onset: event.complaintsData.onset,
        precipitatingFactor: event.complaintsData.precipitatingFactor,
        customPrecipitatingFactor:
            event.complaintsData.customPrecipitatingFactor,
        qualityOfPain: event.complaintsData.qualityOfPain,
        relievingFactor: event.complaintsData.relievingFactor,
        customRelievingFactor: event.complaintsData.customRelievingFactor,
        siteOfPain: event.complaintsData.siteOfPain,
        temporalVariation: event.complaintsData.temporalVariation,
      ),
      'Failed to update chief complaints',
    );
  }

  // Step 3: Past & Personal History
  void _onUpdatePastPersonalHistory(
    UpdatePastPersonalHistory event,
    Emitter<NeurologicalAssessmentState> emit,
  ) {
    _safeUpdateState(
      event,
      emit,
      (data) => data.copyWith(
        medicalHistory: event.historyData.medicalHistory,
        surgicalHistory: event.historyData.surgicalHistory,
        familyHistory: event.historyData.familyHistory,
        prevMedicalConditions: event.historyData.prevMedicalConditions,
        prevMedicalSince: event.historyData.prevMedicalSince,
        prevSurgicalProcedures: event.historyData.prevSurgicalProcedures,
        prevSurgicalSince: event.historyData.prevSurgicalSince,
        currentMedications: event.historyData.currentMedications,
        additionalMedications: event.historyData.additionalMedications,
        drugAllergies: event.historyData.drugAllergies,
        physiotherapy: event.historyData.physiotherapy,
        appetite: event.historyData.appetite,
        bowel: event.historyData.bowel,
        sleep: event.historyData.sleep,
        diet: event.historyData.diet,
        bladder: event.historyData.bladder,
        habits: event.historyData.habits,
        customHabit: event.historyData.customHabit,
        alcoholDuration: event.historyData.alcoholDuration,
        smokingDuration: event.historyData.smokingDuration,
        tobaccoDuration: event.historyData.tobaccoDuration,
      ),
      'Failed to update past & personal history',
    );
  }

  // Step 4: Observations
  void _onUpdateObservations(
    UpdateObservations event,
    Emitter<NeurologicalAssessmentState> emit,
  ) {
    _safeUpdateState(
      event,
      emit,
      (data) => data.copyWith(
        swelling: event.observationsData.swelling,
        built: event.observationsData.built,
        nutrition: event.observationsData.nutrition,
        facialExpression: event.observationsData.facialExpression,
        skinColour: event.observationsData.skinColour,
        clubbings: event.observationsData.clubbings,
        conditionOfSkin: event.observationsData.conditionOfSkin,
        decubitus: event.observationsData.decubitus,
        redness: event.observationsData.redness,
        cyanosis: event.observationsData.cyanosis,
        jointStiffness: event.observationsData.jointStiffness,
        customJointStiffness: event.observationsData.customJointStiffness,
        affectedSites: event.observationsData.affectedSites,
        romData: event.observationsData.romData,
        anteriorView: event.observationsData.anteriorView,
        lateralView: event.observationsData.lateralView,
        posteriorView: event.observationsData.posteriorView,
        gaitAssessmentList: event.observationsData.gaitAssessmentList,
      ),
      'Failed to update observations',
    );
  }

  // Step 5: Neurological Examination
  void _onUpdateNeurologicalExam(
    UpdateNeurologicalExam event,
    Emitter<NeurologicalAssessmentState> emit,
  ) {
    _safeUpdateState(
      event,
      emit,
      (data) => data.copyWith(
        gcs: event.examData.gcs,
        iq: event.examData.iq,
        memory: event.examData.memory,
        speech: event.examData.speech,
        rednessExam: event.examData.rednessExam,
        emotionalStatus: event.examData.emotionalStatus,
        delusion: event.examData.delusion,
        hallucination: event.examData.hallucination,
        tremors: event.examData.tremors,
        upperLimbSynergy: event.examData.upperLimbSynergy,
        lowerLimbSynergy: event.examData.lowerLimbSynergy,
        balanceTest: event.examData.balanceTest,
      ),
      'Failed to update neurological exam',
    );
  }

  // Navigation
  void _onGoToStep(GoToStep event, Emitter<NeurologicalAssessmentState> emit) {
    final currentState = state;
    if (currentState is! NeurologicalAssessmentLoaded) return;

    try {
      if (event.stepIndex < 0) {
        emit(
          NeurologicalAssessmentError(
            message: 'Invalid step index: ${event.stepIndex}',
          ),
        );
        return;
      }

      emit(currentState.copyWith(stepIndex: event.stepIndex));
    } catch (e) {
      emit(
        NeurologicalAssessmentError(message: 'Failed to navigate to step: $e'),
      );
    }
  }
}
