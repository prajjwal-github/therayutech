// clinical_assessments_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/clinical_asssessment/clinical_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/clinical_asssessment/clinical_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/clinical_asssessment/clinical_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/clinical_assessment/clinical_step2_chief_complaints.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/clinical_assessment/clinical_step3_history.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/clinical_assessment/clinical_step1_patient_data.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/clinical_assessment/clinical_step4_obervations.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/assessment_resume_prompt.dart';

class ClinicalAssessmentsScreen extends StatelessWidget {
  final int appointmentId;
  final int patientId;

  const ClinicalAssessmentsScreen(
      {super.key, this.appointmentId = 0, this.patientId = 0});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ClinicalAssessmentBloc(
        appointmentId: appointmentId,
        patientId: patientId,
      )..add(LoadExistingClinicalAssessment()),
      child: const _ClinicalAssessmentBody(),
    );
  }
}

class _ClinicalAssessmentBody extends StatelessWidget {
  const _ClinicalAssessmentBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClinicalAssessmentBloc, ClinicalAssessmentState>(
      builder: (context, state) {
        if (state is ClinicalAssessmentLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ClinicalAssessmentError) {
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

        if (state is ClinicalAssessmentDraftAvailable) {
          return AssessmentResumePrompt(
            savedAt: state.savedAt,
            onResume: () =>
                context.read<ClinicalAssessmentBloc>().add(ResumeClinicalDraft()),
            onDiscard: () => context
                .read<ClinicalAssessmentBloc>()
                .add(DiscardClinicalDraft()),
          );
        }

        if (state is ClinicalAssessmentLoaded) {
          switch (state.stepIndex) {
            case 0:
              return const ClinicalStep1PatientData();
            case 1:
              return const ClinicalStep2ChiefComplaints();
            case 2:
              return const ClinicalStep3History();
            case 3:
              return const ClinicalStep4Observations();
            default:
              return const Center(child: Text('Assessment Complete'));
          }
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
