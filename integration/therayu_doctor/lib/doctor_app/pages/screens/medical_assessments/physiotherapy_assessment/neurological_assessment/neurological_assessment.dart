// neurological_assessments_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/neurological_assessment/neurological_step1_patient_data.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/neurological_assessment/neurological_step2_chief_complaints.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/neurological_assessment/neurological_step3_history.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/neurological_assessment/neurological_step4_observations.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/neurological_assessment/neurological_step5_higher_mental_functions.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/assessment_resume_prompt.dart';

class NeurologicalAssessmentsScreen extends StatelessWidget {
  final int appointmentId;
  final int patientId;

  const NeurologicalAssessmentsScreen(
      {super.key, this.appointmentId = 0, this.patientId = 0});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NeurologicalAssessmentBloc(
        appointmentId: appointmentId,
        patientId: patientId,
      )..add(PrefillPatientIdentity()),
      child: const _NeurologicalAssessmentBody(),
    );
  }
}

class _NeurologicalAssessmentBody extends StatelessWidget {
  const _NeurologicalAssessmentBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NeurologicalAssessmentBloc, NeurologicalAssessmentState>(
      builder: (context, state) {
        if (state is NeurologicalAssessmentLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is NeurologicalAssessmentError) {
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

        if (state is NeurologicalAssessmentDraftAvailable) {
          return AssessmentResumePrompt(
            savedAt: state.savedAt,
            onResume: () => context
                .read<NeurologicalAssessmentBloc>()
                .add(ResumeNeurologicalDraft()),
            onDiscard: () => context
                .read<NeurologicalAssessmentBloc>()
                .add(DiscardNeurologicalDraft()),
          );
        }

        if (state is NeurologicalAssessmentLoaded) {
          switch (state.stepIndex) {
            case 0:
              return const NeurologicalStep1PatientData();
            case 1:
              return const NeurologicalStep2ChiefComplaints();
            case 2:
              return const NeurologicalStep3History();
            case 3:
              return const NeurologicalStep4Observations();
            case 4:
              return const NeurologicalStep5HigherMentalFunctions();
            default:
              return const Center(child: Text('Assessment Complete'));
          }
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
