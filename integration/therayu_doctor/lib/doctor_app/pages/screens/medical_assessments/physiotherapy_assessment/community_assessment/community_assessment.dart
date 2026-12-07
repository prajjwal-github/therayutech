// community_assessments_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/community_assessment/community_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/community_assessment/community_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/community_assessment/community_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/community_assessment/community_step2_chief_complaints.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/community_assessment/community_step3_history.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/community_assessment/community_step1_patient_data.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/community_assessment/community_step4_observations.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/community_assessment/community_step5_postnatalHistory.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/community_assessment/community_step6_diagnosis.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/community_assessment/community_step7_physiotherapy.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/assessment_resume_prompt.dart';

class CommunityAssessmentsScreen extends StatelessWidget {
  final int appointmentId;
  final int patientId;

  const CommunityAssessmentsScreen(
      {super.key, this.appointmentId = 0, this.patientId = 0});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CommunityAssessmentBloc(
        appointmentId: appointmentId,
        patientId: patientId,
      )..add(PrefillPatientIdentity()),
      child: const _CommunityAssessmentBody(),
    );
  }
}

class _CommunityAssessmentBody extends StatelessWidget {
  const _CommunityAssessmentBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CommunityAssessmentBloc, CommunityAssessmentState>(
      builder: (context, state) {
        if (state is CommunityAssessmentLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is CommunityAssessmentError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  "Couldn't load assessment. Please try again.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Go Back'),
                ),
              ],
            ),
          );
        }

        if (state is CommunityAssessmentDraftAvailable) {
          return AssessmentResumePrompt(
            savedAt: state.savedAt,
            onResume: () => context
                .read<CommunityAssessmentBloc>()
                .add(ResumeCommunityDraft()),
            onDiscard: () => context
                .read<CommunityAssessmentBloc>()
                .add(DiscardCommunityDraft()),
          );
        }

        if (state is CommunityAssessmentLoaded) {
          switch (state.stepIndex) {
            case 0:
              return const CommunityStep1PatientData();
            case 1:
              return const CommunityStep2ChiefComplaints();
            case 2:
              return const CommunityStep3History();
            case 3:
              return const CommunityStep4Observations();
            case 4:
              return const CommunityStep5Postnatal();
            case 5:
              return const CommunityStep6Diagnosis();
            case 6:
              return const CommunityStep7PhysiotherapyTreatment();
            default:
              return const Center(child: Text('Assessment Complete'));
          }
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
