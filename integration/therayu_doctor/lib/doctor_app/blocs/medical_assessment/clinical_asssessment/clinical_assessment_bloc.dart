import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/clinical_asssessment/clinical_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/clinical_asssessment/clinical_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/clinical_assessment_data.dart';
import 'package:therayu_doctor/services/assessment_draft_store.dart';
import 'package:therayu_doctor/services/assessment_service.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/patient_profile_service.dart';

class ClinicalAssessmentBloc
    extends Bloc<ClinicalAssessmentEvent, ClinicalAssessmentState> {
  final int appointmentId;
  final int patientId;

  static const _draftType = 'Clinical';

  ClinicalAssessmentBloc({this.appointmentId = 0, this.patientId = 0})
    : super(ClinicalAssessmentLoading()) {
    on<LoadExistingClinicalAssessment>(_onLoadExisting);
    on<ResumeClinicalDraft>(_onResumeDraft);
    on<DiscardClinicalDraft>(_onDiscardDraft);
    on<UpdatePatientData>(_onUpdatePatientData);
    on<UpdateChiefComplaints>(_onUpdateChiefComplaints);
    on<UpdateHistory>(_onUpdateHistory);
    on<UpdateObservations>(_onUpdateObservations);
    on<GoToStep>(_onGoToStep);
  }

  // Autosave every edit/step change to the on-device draft. Gated to
  // Loaded→Loaded transitions so the initial load and resume/discard (which
  // come from Loading/DraftAvailable) don't create or duplicate a draft.
  @override
  void onChange(Change<ClinicalAssessmentState> change) {
    super.onChange(change);
    final cur = change.currentState;
    final next = change.nextState;
    if (cur is ClinicalAssessmentLoaded && next is ClinicalAssessmentLoaded) {
      AssessmentDraftStore.instance.saveDebounced(
        _draftType,
        appointmentId,
        patientId,
        step: next.stepIndex,
        data: next.data.toJson(),
      );
    }
  }

  Future<void> _onLoadExisting(
    LoadExistingClinicalAssessment event,
    Emitter<ClinicalAssessmentState> emit,
  ) async {
    emit(ClinicalAssessmentLoading());
    try {
      final existing = appointmentId > 0
          ? await AssessmentService().getExistingClinicalData(appointmentId)
          : null;
      if (existing != null) {
        // A completed assessment exists on the server — it wins. Drop any
        // stale local draft and open it for editing.
        await AssessmentDraftStore.instance
            .clear(_draftType, appointmentId, patientId);
        emit(ClinicalAssessmentLoaded(
            stepIndex: 0, data: await _prefillPatientIdentity(existing)));
        return;
      }
      // No server assessment — offer a local draft if one was saved.
      final draft = await AssessmentDraftStore.instance
          .load(_draftType, appointmentId, patientId);
      if (draft != null && draft['data'] is Map) {
        emit(ClinicalAssessmentDraftAvailable(
          stepIndex: (draft['step'] as int?) ?? 0,
          data: ClinicalAssessmentData.fromJson(
              Map<String, dynamic>.from(draft['data'] as Map)),
          savedAt: draft['savedAt'] as String?,
        ));
        return;
      }
      var data = ClinicalAssessmentData(assessmentType: 'Clinical Assessment');
      data = await _prefillPatientIdentity(data);
      emit(ClinicalAssessmentLoaded(stepIndex: 0, data: data));
    } catch (_) {
      var data = ClinicalAssessmentData(assessmentType: 'Clinical Assessment');
      data = await _prefillPatientIdentity(data);
      emit(ClinicalAssessmentLoaded(stepIndex: 0, data: data));
    }
  }

  void _onResumeDraft(
    ResumeClinicalDraft event,
    Emitter<ClinicalAssessmentState> emit,
  ) {
    final s = state;
    if (s is ClinicalAssessmentDraftAvailable) {
      emit(ClinicalAssessmentLoaded(stepIndex: s.stepIndex, data: s.data));
    }
  }

  Future<void> _onDiscardDraft(
    DiscardClinicalDraft event,
    Emitter<ClinicalAssessmentState> emit,
  ) async {
    await AssessmentDraftStore.instance
        .clear(_draftType, appointmentId, patientId);
    var data = ClinicalAssessmentData(assessmentType: 'Clinical Assessment');
    data = await _prefillPatientIdentity(data);
    emit(ClinicalAssessmentLoaded(stepIndex: 0, data: data));
  }

  /// Pre-fill patient identity (name, age, sex, occupation) from the patient
  /// record so the doctor doesn't re-type it. These fields are shown disabled
  /// in the form. Best-effort — failure leaves the form blank/editable.
  Future<ClinicalAssessmentData> _prefillPatientIdentity(
      ClinicalAssessmentData data) async {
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
  void _safeUpdateState<T extends ClinicalAssessmentEvent>(
    T event,
    Emitter<ClinicalAssessmentState> emit,
    ClinicalAssessmentData Function(ClinicalAssessmentData) updateFunction,
    String errorMessage,
  ) {
    final currentState = state;
    if (currentState is! ClinicalAssessmentLoaded) return;

    try {
      final updatedData = updateFunction(currentState.data);
      emit(currentState.copyWith(data: updatedData));
    } catch (e) {
      emit(ClinicalAssessmentError(message: '$errorMessage: $e'));
    }
  }

  // Step 1: Patient Data
  void _onUpdatePatientData(
    UpdatePatientData event,
    Emitter<ClinicalAssessmentState> emit,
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

  void _onUpdateChiefComplaints(
    UpdateChiefComplaints event,
    Emitter<ClinicalAssessmentState> emit,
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
  void _onUpdateHistory(
    UpdateHistory event,
    Emitter<ClinicalAssessmentState> emit,
  ) {
    _safeUpdateState(
      event,
      emit,
      (data) => data.copyWith(
        medicalHistory: event.historyData.medicalHistory,
        surgicalHistory: event.historyData.surgicalHistory,
        familyHistory: event.historyData.familyHistory,
        // Structured Previous History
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
    Emitter<ClinicalAssessmentState> emit,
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

  void _onGoToStep(GoToStep event, Emitter<ClinicalAssessmentState> emit) {
    final currentState = state;
    if (currentState is! ClinicalAssessmentLoaded) return;

    try {
      if (event.stepIndex < 0) {
        emit(
          ClinicalAssessmentError(
            message: 'Invalid step index: ${event.stepIndex}',
          ),
        );
        return;
      }

      emit(currentState.copyWith(stepIndex: event.stepIndex));
    } catch (e) {
      emit(ClinicalAssessmentError(message: 'Failed to navigate to step: $e'));
    }
  }
}
