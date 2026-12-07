import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/community_assessment/community_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/community_assessment/community_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/community_assessment/community_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/community_assesssment_data.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class CommunityStep6Diagnosis extends StatefulWidget {
  const CommunityStep6Diagnosis({super.key});

  @override
  State<CommunityStep6Diagnosis> createState() =>
      _CommunityStep6DiagnosisState();
}

class _CommunityStep6DiagnosisState extends State<CommunityStep6Diagnosis> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for all text fields
  late TextEditingController _provisionalController;
  late TextEditingController _specialTestsController;
  late TextEditingController _labInvestigationsController;
  late TextEditingController _xRayController;
  late TextEditingController _mriController;
  late TextEditingController _differentialDiagnosisController;
  late TextEditingController _confirmatoryDiagnosisController;
  late TextEditingController _shortTermGoalsController;
  late TextEditingController _longTermGoalsController;
  late TextEditingController _aimOfTreatmentController;
  late TextEditingController _planOfTreatmentController;

  @override
  void initState() {
    super.initState();
    final state = context.read<CommunityAssessmentBloc>().state;

    if (state is CommunityAssessmentLoaded) {
      final data = state.data;
      _provisionalController = TextEditingController(
        text: data.provisional ?? '',
      );
      _specialTestsController = TextEditingController(
        text: data.specialTests ?? '',
      );
      _labInvestigationsController = TextEditingController(
        text: data.labInvestigations ?? '',
      );
      _xRayController = TextEditingController(text: data.xRay ?? '');
      _mriController = TextEditingController(text: data.mri ?? '');
      _differentialDiagnosisController = TextEditingController(
        text: data.differencialDiagnosis ?? '',
      );
      _confirmatoryDiagnosisController = TextEditingController(
        text: data.confirmatoryDiagnosis ?? '',
      );
      _shortTermGoalsController = TextEditingController(
        text: data.shortTermGoals ?? '',
      );
      _longTermGoalsController = TextEditingController(
        text: data.longTermGoals ?? '',
      );
      _aimOfTreatmentController = TextEditingController(
        text: data.aimOfTreatment ?? '',
      );
      _planOfTreatmentController = TextEditingController(
        text: data.planOfTreatment ?? '',
      );
    } else {
      _provisionalController = TextEditingController();
      _specialTestsController = TextEditingController();
      _labInvestigationsController = TextEditingController();
      _xRayController = TextEditingController();
      _mriController = TextEditingController();
      _differentialDiagnosisController = TextEditingController();
      _confirmatoryDiagnosisController = TextEditingController();
      _shortTermGoalsController = TextEditingController();
      _longTermGoalsController = TextEditingController();
      _aimOfTreatmentController = TextEditingController();
      _planOfTreatmentController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _provisionalController.dispose();
    _specialTestsController.dispose();
    _labInvestigationsController.dispose();
    _xRayController.dispose();
    _mriController.dispose();
    _differentialDiagnosisController.dispose();
    _confirmatoryDiagnosisController.dispose();
    _shortTermGoalsController.dispose();
    _longTermGoalsController.dispose();
    _aimOfTreatmentController.dispose();
    _planOfTreatmentController.dispose();
    super.dispose();
  }

  void _onNext() {
    // Save current data to bloc
    final bloc = context.read<CommunityAssessmentBloc>();
    bloc.add(
      UpdateDiagnosis(
        CommunityAssessmentData(
          provisional: _provisionalController.text,
          specialTests: _specialTestsController.text,
          labInvestigations: _labInvestigationsController.text,
          xRay: _xRayController.text,
          mri: _mriController.text,
          differencialDiagnosis: _differentialDiagnosisController.text,
          confirmatoryDiagnosis: _confirmatoryDiagnosisController.text,
          shortTermGoals: _shortTermGoalsController.text,
          longTermGoals: _longTermGoalsController.text,
          aimOfTreatment: _aimOfTreatmentController.text,
          planOfTreatment: _planOfTreatmentController.text,
          assessmentType: 'Community Assessment',
        ),
      ),
    );

    // Navigate to next step (or complete assessment)
    bloc.add(GoToStep(6)); // Adjust based on your next step logic
  }

  void _onBack() {
    // Save current data before going back
    final bloc = context.read<CommunityAssessmentBloc>();
    bloc.add(
      UpdateDiagnosis(
        CommunityAssessmentData(
          provisional: _provisionalController.text,
          specialTests: _specialTestsController.text,
          labInvestigations: _labInvestigationsController.text,
          xRay: _xRayController.text,
          mri: _mriController.text,
          differencialDiagnosis: _differentialDiagnosisController.text,
          confirmatoryDiagnosis: _confirmatoryDiagnosisController.text,
          shortTermGoals: _shortTermGoalsController.text,
          longTermGoals: _longTermGoalsController.text,
          aimOfTreatment: _aimOfTreatmentController.text,
          planOfTreatment: _planOfTreatmentController.text,
          assessmentType: 'Community Assessment',
        ),
      ),
    );

    bloc.add(GoToStep(4)); // Go back to previous step
  }

  @override
  Widget build(BuildContext context) {
    return Form(
        key: _formKey,
        child: Column(
          children: [
            const Divider(height: 1, color: Color(0xFFD8D8D8)),
            StepIndicator(
              currentStep: 6,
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
                    // Header
                    StepHeader(
                      assetPath: Assessment.diagnosisIcon,
                      title: 'Diagnosis',
                    ),
                    const SizedBox(height: 28),

                    // Provisional
                    LabeledTextField(
                      label: 'Provisional',
                      controller: _provisionalController,
                      hint: "Enter Provisional Details...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 28),

                    // Investigations Section
                    Text(
                      'Investigations :',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Special Tests
                    LabeledTextField(
                      label: 'Special Tests',
                      controller: _specialTestsController,
                      hint: "Enter Special Tests...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 20),

                    // Lab Investigations
                    LabeledTextField(
                      label: 'Lab Investigations',
                      controller: _labInvestigationsController,
                      hint: "Enter Lab Investigations...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 20),

                    // X-ray
                    LabeledTextField(
                      label: 'X-ray',
                      controller: _xRayController,
                      hint: "Enter X-ray Details...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 20),

                    // MRI
                    LabeledTextField(
                      label: 'MRI',
                      controller: _mriController,
                      hint: "Enter MRI Details...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 28),

                    // Differential Diagnosis
                    LabeledTextField(
                      label: 'Differential Diagnosis',
                      controller: _differentialDiagnosisController,
                      hint: "Enter Differential Diagnosis...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 20),

                    // Confirmatory Diagnosis
                    LabeledTextField(
                      label: 'Confirmatory Diagnosis',
                      controller: _confirmatoryDiagnosisController,
                      hint: "Enter Confirmatory Diagnosis...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 28),

                    // Treatment Goals Section
                    Text(
                      'Treatment Goals',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Short-Term Goals
                    LabeledTextField(
                      label: 'Short-Term Goals',
                      controller: _shortTermGoalsController,
                      hint: "Enter Short-Term Goals...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 20),

                    // Long-Term Goals
                    LabeledTextField(
                      label: 'Long-Term Goals',
                      controller: _longTermGoalsController,
                      hint: "Enter Long-Term Goals...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 28),

                    // Aim of Treatment
                    LabeledTextField(
                      label: 'Aim of Treatment',
                      controller: _aimOfTreatmentController,
                      hint: "Enter Aim of Treatment...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 20),

                    // Plan of Treatment
                    LabeledTextField(
                      label: 'Plan of Treatment',
                      controller: _planOfTreatmentController,
                      hint: "Enter Plan of Treatment...",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // Navigation Buttons
            AssessmentNavigation(
              onBackPressed: _onBack,
              onNextPressed: _onNext,
            ),
          ],
        ),
    );
  }
}
