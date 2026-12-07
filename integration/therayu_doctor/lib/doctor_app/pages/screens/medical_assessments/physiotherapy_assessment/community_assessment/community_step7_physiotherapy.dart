import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/community_assessment/community_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/community_assessment/community_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/community_assessment/community_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/community_assesssment_data.dart';
import 'package:therayu_doctor/services/assessment_service.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class CommunityStep7PhysiotherapyTreatment extends StatefulWidget {
  const CommunityStep7PhysiotherapyTreatment({super.key});

  @override
  State<CommunityStep7PhysiotherapyTreatment> createState() =>
      _CommunityStep7PhysiotherapyTreatmentState();
}

class _CommunityStep7PhysiotherapyTreatmentState
    extends State<CommunityStep7PhysiotherapyTreatment> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for all text fields
  late TextEditingController _numberOfSessionsController;
  late TextEditingController _followUpSessionsController;
  late TextEditingController _ergonomicAdviceController;
  late TextEditingController _dietPlanController;

  @override
  void initState() {
    super.initState();
    final state = context.read<CommunityAssessmentBloc>().state;

    if (state is CommunityAssessmentLoaded) {
      final data = state.data;
      // Note: These fields need to be added to CommunityAssessmentData model
      _numberOfSessionsController = TextEditingController(
        text: data.numberOfSessions ?? '',
      );
      _followUpSessionsController = TextEditingController(
        text: data.followUpSessions ?? '',
      );
      _ergonomicAdviceController = TextEditingController(
        text: data.ergonomicAdvice ?? '',
      );
      _dietPlanController = TextEditingController(text: data.dietPlan ?? '');
    } else {
      _numberOfSessionsController = TextEditingController();
      _followUpSessionsController = TextEditingController();
      _ergonomicAdviceController = TextEditingController();
      _dietPlanController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _numberOfSessionsController.dispose();
    _followUpSessionsController.dispose();
    _ergonomicAdviceController.dispose();
    _dietPlanController.dispose();
    super.dispose();
  }

  void _onNext() {
    final bloc = context.read<CommunityAssessmentBloc>();
    bloc.add(
      UpdatePhysiotherapyTreatment(
        CommunityAssessmentData(
          numberOfSessions: _numberOfSessionsController.text,
          followUpSessions: _followUpSessionsController.text,
          ergonomicAdvice: _ergonomicAdviceController.text,
          dietPlan: _dietPlanController.text,
          assessmentType: 'Community Assessment',
        ),
      ),
    );
    final state = bloc.state;
    if (state is CommunityAssessmentLoaded) {
      _submitAssessment(bloc.appointmentId, state.data);
    }
  }

  Future<void> _submitAssessment(int appointmentId, CommunityAssessmentData data) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await AssessmentService().submitCommunityAssessment(appointmentId, data);
      if (mounted) {
        Navigator.of(context).pop();
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Assessment Saved'),
            content: const Text('Community assessment submitted successfully.'),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('Finish'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Submission Failed'),
            content: const Text("Couldn't save data. Please try again."),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  void _onBack() {
    // Save current data before going back
    final bloc = context.read<CommunityAssessmentBloc>();
    bloc.add(
      UpdatePhysiotherapyTreatment(
        CommunityAssessmentData(
          numberOfSessions: _numberOfSessionsController.text,
          followUpSessions: _followUpSessionsController.text,
          ergonomicAdvice: _ergonomicAdviceController.text,
          dietPlan: _dietPlanController.text,
          assessmentType: 'Community Assessment',
        ),
      ),
    );

    bloc.add(GoToStep(5)); // Go back to previous step (Step 6)
  }

  @override
  Widget build(BuildContext context) {
    return Form(
        key: _formKey,
        child: Column(
          children: [
            const Divider(height: 1, color: Color(0xFFD8D8D8)),
            StepIndicator(
              currentStep: 7,
              totalSteps: 7,
              onStepTapped: (stepIndex) {
                context.read<CommunityAssessmentBloc>().add(
                  GoToStep(stepIndex),
                );
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with icon
                    StepHeader(
                      title: 'Physiotherapy Treatment',
                      assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                    ),
                    const SizedBox(height: 28),

                    // Number of Sessions and Follow-Up Sessions Row
                    Row(
                      children: [
                        // Number of Sessions
                        Expanded(
                          child: LabeledTextField(
                            label: 'Number of Sessions',
                            controller: _numberOfSessionsController,
                            hint: "Enter No. of sessions",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Follow-Up Sessions
                        Expanded(
                          child: LabeledTextField(
                            label: 'Follow-Up Sessions',
                            controller: _followUpSessionsController,
                            hint: "Enter Sessions",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Ergonomic Advice
                    LabeledTextField(
                      label: 'Ergonomic Advice',
                      controller: _ergonomicAdviceController,
                      hint: "Enter Ergonomic Advice...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 20),

                    // Diet Plan (optional)
                    LabeledTextField(
                      label: 'Diet Plan (optional)',
                      controller: _dietPlanController,
                      hint: "Enter Diet Plan...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // Navigation Buttons
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  // Back Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _onBack,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Color(secondaryColor)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Back',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(secondaryColor),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Next Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _onNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(secondaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}
