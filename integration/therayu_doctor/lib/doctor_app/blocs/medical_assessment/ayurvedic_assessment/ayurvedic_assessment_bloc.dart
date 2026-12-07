import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/ayurvedic_assessment_data.dart';
import 'package:therayu_doctor/services/assessment_draft_store.dart';
import 'package:therayu_doctor/services/assessment_service.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/patient_profile_service.dart';
import 'ayurvedic_assessment_event.dart';
import 'ayurvedic_assessment_state.dart';

class AyurvedicAssessmentBloc extends Bloc<AssessmentEvent, AssessmentState> {
  final int appointmentId;
  final int patientId;

  static const _draftType = 'Ayurvedic';

  AyurvedicAssessmentBloc({this.appointmentId = 0, this.patientId = 0})
    : super(AssessmentLoading()) {
    on<LoadExistingAyurvedicAssessment>(_onLoadExisting);
    on<ResumeAyurvedicDraft>(_onResumeDraft);
    on<DiscardAyurvedicDraft>(_onDiscardDraft);
    on<UpdatePatientData>(_onUpdatePatientData);
    on<UpdateChiefComplaints>(_onUpdateChiefComplaints);
    on<UpdateMedicalHistory>(_onUpdateMedicalHistory);
    on<UpdateAshtavidhaPariksha>(_onUpdateAshtavidhaPariksha);
    on<UpdateAshtavidhaParikshaP2>(_onUpdateAshtavidhaParikshaP2);
    on<UpdateAdditionalParameters>(_onUpdateAdditionalParameters);
    on<UpdateDiagnosisFormulation>(_onUpdateDiagnosisFormulation);
    on<GoToStep>(_onGoToStep);
  }

  // Autosave every edit/step change to the on-device draft. Gated to
  // Loaded→Loaded transitions so the initial load and resume/discard don't
  // create or duplicate a draft.
  @override
  void onChange(Change<AssessmentState> change) {
    super.onChange(change);
    final cur = change.currentState;
    final next = change.nextState;
    if (cur is AssessmentLoaded && next is AssessmentLoaded) {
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
    LoadExistingAyurvedicAssessment event,
    Emitter<AssessmentState> emit,
  ) async {
    emit(AssessmentLoading());
    try {
      final existing = appointmentId > 0
          ? await AssessmentService().getExistingAyurvedicData(appointmentId)
          : null;
      if (existing != null) {
        // A completed assessment exists on the server — it wins. Drop any
        // stale local draft and open it for editing.
        await AssessmentDraftStore.instance
            .clear(_draftType, appointmentId, patientId);
        emit(AssessmentLoaded(
            stepIndex: 0, data: await _prefillPatientIdentity(existing)));
        return;
      }
      // No server assessment — offer a local draft if one was saved.
      final draft = await AssessmentDraftStore.instance
          .load(_draftType, appointmentId, patientId);
      if (draft != null && draft['data'] is Map) {
        emit(AssessmentDraftAvailable(
          stepIndex: (draft['step'] as int?) ?? 0,
          data: AyurvedicAssessmentData.fromJson(
              Map<String, dynamic>.from(draft['data'] as Map)),
          savedAt: draft['savedAt'] as String?,
        ));
        return;
      }
      var data = await _prefillPatientIdentity(AyurvedicAssessmentData());
      emit(AssessmentLoaded(stepIndex: 0, data: data));
    } catch (_) {
      var data = await _prefillPatientIdentity(AyurvedicAssessmentData());
      emit(AssessmentLoaded(stepIndex: 0, data: data));
    }
  }

  void _onResumeDraft(
    ResumeAyurvedicDraft event,
    Emitter<AssessmentState> emit,
  ) {
    final s = state;
    if (s is AssessmentDraftAvailable) {
      emit(AssessmentLoaded(stepIndex: s.stepIndex, data: s.data));
    }
  }

  Future<void> _onDiscardDraft(
    DiscardAyurvedicDraft event,
    Emitter<AssessmentState> emit,
  ) async {
    await AssessmentDraftStore.instance
        .clear(_draftType, appointmentId, patientId);
    final data = await _prefillPatientIdentity(AyurvedicAssessmentData());
    emit(AssessmentLoaded(stepIndex: 0, data: data));
  }

  /// Pre-fill patient identity (name/age/sex/occupation) from the patient
  /// record. Best-effort — these fields are shown disabled in the form.
  Future<AyurvedicAssessmentData> _prefillPatientIdentity(
      AyurvedicAssessmentData data) async {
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
      );
    } catch (_) {
      return data;
    }
  }

  void _onUpdatePatientData(
    UpdatePatientData event,
    Emitter<AssessmentState> emit,
  ) {
    if (state is AssessmentLoaded) {
      final currentState = state as AssessmentLoaded;

      try {
        emit(
          currentState.copyWith(
            data: currentState.data.copyWith(
              fullName: event.patientData.fullName,
              age: event.patientData.age,
              sex: event.patientData.sex,
              consultationDate: event.patientData.consultationDate,
              consultationTime: event.patientData.consultationTime,
              consultationMode: event.patientData.consultationMode,
              currentMedications: event.patientData.currentMedications,
            ),
          ),
        );
      } catch (e) {
        emit(AssessmentError(message: 'Failed to update patient data: $e'));
      }
    }
  }

  void _onUpdateChiefComplaints(
    UpdateChiefComplaints event,
    Emitter<AssessmentState> emit,
  ) {
    if (state is AssessmentLoaded) {
      final currentState = state as AssessmentLoaded;

      try {
        emit(
          currentState.copyWith(
            data: currentState.data.copyWith(
              commonComplaint: event.complaintsData.commonComplaint,
              otherComplaints: event.complaintsData.otherComplaints,
              chiefComplaintDuration:
                  event.complaintsData.chiefComplaintDuration,
              chiefComplaintSeverity:
                  event.complaintsData.chiefComplaintSeverity,
            ),
          ),
        );
      } catch (e) {
        emit(AssessmentError(message: 'Failed to update chief complaints: $e'));
      }
    }
  }

  void _onUpdateMedicalHistory(
    UpdateMedicalHistory event,
    Emitter<AssessmentState> emit,
  ) {
    if (state is AssessmentLoaded) {
      final currentState = state as AssessmentLoaded;

      try {
        emit(
          currentState.copyWith(
            data: currentState.data.copyWith(
              knownConditions: event.medicalHistoryData.knownConditions,
              pastSurgeries: event.medicalHistoryData.pastSurgeries,
              allergyType: event.medicalHistoryData.allergyType,
              foodAllergyDetails: event.medicalHistoryData.foodAllergyDetails,
              drugAllergyDetails: event.medicalHistoryData.drugAllergyDetails,
              environmentalAllergyDetails:
                  event.medicalHistoryData.environmentalAllergyDetails,
              familyConditions: event.medicalHistoryData.familyConditions,
              dietType: event.medicalHistoryData.dietType,
              dietHabits: event.medicalHistoryData.dietHabits,
              sleepPattern: event.medicalHistoryData.sleepPattern,
            ),
          ),
        );
      } catch (e) {
        emit(AssessmentError(message: 'Failed to update medical history: $e'));
      }
    }
  }

  void _onUpdateAshtavidhaPariksha(
    UpdateAshtavidhaPariksha event,
    Emitter<AssessmentState> emit,
  ) {
    if (state is AssessmentLoaded) {
      final currentState = state as AssessmentLoaded;

      try {
        emit(
          currentState.copyWith(
            data: currentState.data.copyWith(
              nadiGati: event.ashtavidhaParikshaData.nadiGati,
              nadiGatiOther: event.ashtavidhaParikshaData.nadiGatiOther,
              mutraColor: event.ashtavidhaParikshaData.mutraColor,
              mutraColorOther: event.ashtavidhaParikshaData.mutraColorOther,
              mutraFrequency: event.ashtavidhaParikshaData.mutraFrequency,
              malaPariksha: event.ashtavidhaParikshaData.malaPariksha,
              jihvaPariksha: event.ashtavidhaParikshaData.jihvaPariksha,
            ),
          ),
        );
      } catch (e) {
        emit(
          AssessmentError(message: 'Failed to update ashtavidha pariksha: $e'),
        );
      }
    }
  }

  void _onUpdateAshtavidhaParikshaP2(
    UpdateAshtavidhaParikshaP2 event,
    Emitter<AssessmentState> emit,
  ) {
    if (state is AssessmentLoaded) {
      final currentState = state as AssessmentLoaded;

      try {
        emit(
          currentState.copyWith(
            data: currentState.data.copyWith(
              speechPattern: event.ashtavidhaParikshaP2Data.speechPattern,
              otherSounds: event.ashtavidhaParikshaP2Data.otherSounds,
              skinTexture: event.ashtavidhaParikshaP2Data.skinTexture,
              temperature: event.ashtavidhaParikshaP2Data.temperature,
              scleraColor: event.ashtavidhaParikshaP2Data.scleraColor,
              eyeAppearance: event.ashtavidhaParikshaP2Data.eyeAppearance,
              visionComplaints: event.ashtavidhaParikshaP2Data.visionComplaints,
              visionOtherFactor:
                  event.ashtavidhaParikshaP2Data.visionOtherFactor,
              bodyBuild: event.ashtavidhaParikshaP2Data.bodyBuild,
              gait: event.ashtavidhaParikshaP2Data.gait,
              gaitOtherFactor: event.ashtavidhaParikshaP2Data.gaitOtherFactor,
            ),
          ),
        );
      } catch (e) {
        emit(
          AssessmentError(
            message: 'Failed to update ashtavidha pariksha part 2: $e',
          ),
        );
      }
    }
  }

  void _onUpdateAdditionalParameters(
    UpdateAdditionalParameters event,
    Emitter<AssessmentState> emit,
  ) {
    if (state is AssessmentLoaded) {
      final currentState = state as AssessmentLoaded;

      try {
        emit(
          currentState.copyWith(
            data: currentState.data.copyWith(
              gunaPredominance: event.additionalParametersData.gunaPredominance,
              agniAppearance: event.additionalParametersData.agniAppearance,
              ojasStatus: event.additionalParametersData.ojasStatus,
              ojasSignsSelected:
                  event.additionalParametersData.ojasSignsSelected,
              manasParikshaMood:
                  event.additionalParametersData.manasParikshaMood,
              mentalClarity: event.additionalParametersData.mentalClarity,
            ),
          ),
        );
      } catch (e) {
        emit(
          AssessmentError(
            message: 'Failed to update additional parameters: $e',
          ),
        );
      }
    }
  }

  void _onUpdateDiagnosisFormulation(
    UpdateDiagnosisFormulation event,
    Emitter<AssessmentState> emit,
  ) {
    if (state is AssessmentLoaded) {
      final currentState = state as AssessmentLoaded;

      try {
        emit(
          currentState.copyWith(
            data: currentState.data.copyWith(
              doshaImbalanceSelected:
                  event.diagnosisFormulationData.doshaImbalanceSelected,
              doshaImbalanceDetails:
                  event.diagnosisFormulationData.doshaImbalanceDetails,
              dhatuImbalanceSelected:
                  event.diagnosisFormulationData.dhatuImbalanceSelected,
              dhatuImbalanceDetails:
                  event.diagnosisFormulationData.dhatuImbalanceDetails,
              treatmentDiet: event.diagnosisFormulationData.treatmentDiet,
              treatmentLifestyle:
                  event.diagnosisFormulationData.treatmentLifestyle,
              treatmentExercises:
                  event.diagnosisFormulationData.treatmentExercises,
            ),
          ),
        );
      } catch (e) {
        emit(
          AssessmentError(
            message: 'Failed to update diagnosis formulation: $e',
          ),
        );
      }
    }
  }

  void _onGoToStep(GoToStep event, Emitter<AssessmentState> emit) {
    if (state is AssessmentLoaded) {
      final currentState = state as AssessmentLoaded;

      try {
        if (event.stepIndex < 0) {
          emit(
            AssessmentError(message: 'Invalid step index: ${event.stepIndex}'),
          );
          return;
        }

        emit(currentState.copyWith(stepIndex: event.stepIndex));
      } catch (e) {
        emit(AssessmentError(message: 'Failed to navigate to step: $e'));
      }
    }
  }
}
