import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/ayurvedic_assessment/step1_patient_data.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/ayurvedic_assessment/step2_chief_complaints.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/ayurvedic_assessment/step3_medical_history.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/ayurvedic_assessment/step4_ashtavidha_pariksha.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/ayurvedic_assessment/step5_ashtavidha_pariksha.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/ayurvedic_assessment/step6.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/ayurvedic_assessment/step7.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/assessment_resume_prompt.dart';

class AyurvedicAssessmentsScreen extends StatelessWidget {
  final int appointmentId;
  final int patientId;

  const AyurvedicAssessmentsScreen(
      {super.key, this.appointmentId = 0, this.patientId = 0});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AyurvedicAssessmentBloc(
        appointmentId: appointmentId,
        patientId: patientId,
      )..add(LoadExistingAyurvedicAssessment()),
      child: const _AssessmentBody(),
    );
  }
}

class _AssessmentBody extends StatelessWidget {
  const _AssessmentBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AyurvedicAssessmentBloc, AssessmentState>(
      builder: (context, state) {
        if (state is AssessmentLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is AssessmentError) {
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

        if (state is AssessmentDraftAvailable) {
          return AssessmentResumePrompt(
            savedAt: state.savedAt,
            onResume: () => context
                .read<AyurvedicAssessmentBloc>()
                .add(ResumeAyurvedicDraft()),
            onDiscard: () => context
                .read<AyurvedicAssessmentBloc>()
                .add(DiscardAyurvedicDraft()),
          );
        }

        if (state is AssessmentLoaded) {
          switch (state.stepIndex) {
            case 0:
              return const Step1PatientData();
            case 1:
              return const Step2ChiefComplaints();
            case 2:
              return const Step3MedicalHistory();
            case 3:
              return const Step4AshtavidhaPariksha();
            case 4:
              return const Step5AshtavidhaParikshaP2();
            case 5:
              return const Step6AdditionalParameters();
            case 6:
              return const Step7DiagnosisFormulation();
            default:
              return const Center(child: Text('Assessment Complete'));
          }
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
