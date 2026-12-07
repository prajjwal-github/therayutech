import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/neurological_assessment_data.dart';
import 'package:therayu_doctor/utils/images.dart';

class NeurologicalStep2ChiefComplaints extends StatefulWidget {
  const NeurologicalStep2ChiefComplaints({super.key});

  @override
  State<NeurologicalStep2ChiefComplaints> createState() =>
      _NeurologicalStep2ChiefComplaintsState();
}

class _NeurologicalStep2ChiefComplaintsState
    extends State<NeurologicalStep2ChiefComplaints> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _historyController;
  late TextEditingController _customPrecipitatingController;
  late TextEditingController _customRelievingController;

  // State variables
  String? _chiefComplaint;
  List<String> _otherComplaints = [];
  String? _duration;
  String _severity = 'Mild';
  String? _onset;
  String? _precipitatingFactor;
  List<String> _qualityOfPain = [];
  String? _relievingFactor;
  List<String> _siteOfPain = [];
  String? _temporalVariation;

  // Dropdown states
  bool _isChiefComplaintsExpanded = false;
  bool _isOtherComplaintsExpanded = false;
  bool _isQualityOfPainExpanded = false;

  bool _isInitialized = false;

  // Options
  final List<String> _chiefComplaintOptions = [
    'Stroke [CVA] rehabilitation',
    'Parkinson’s disease',
    'Multiple sclerosis',
    'Spinal cord injury',
    'Weakness',
    'Peripheral nerve injuries',
    'Foot drop',
    'Balance and coordination problems',
  ];

  final List<String> _otherComplaintOptions = [
    'Difficulty walking or using stairs',
    'Postural Issues',
    'Fatigue or reduced stamina',
    'Falls or fear of falling',
    'Rehabilitation after prolonged bed rest',
    'Generalized weakness or stiffness',
    'Loss of consciousness',
    'Balance and coordination problems',
  ];

  final List<String> _durationOptions = [
    'Less than 1 month',
    '1 month',
    '3 months',
    '6 months',
    '1 year',
    'More than 1 year',
  ];

  final List<String> _qualityOfPainOptions = [
    'Throbbing',
    'Sharp',
    'Aching',
    'Pounding',
    'Crushing',
    'Sore',
    'Miserable',
  ];

  @override
  void initState() {
    super.initState();
    _historyController = TextEditingController();
    _customPrecipitatingController = TextEditingController();
    _customRelievingController = TextEditingController();
  }

  void _initializeFromBloc(NeurologicalAssessmentData data) {
    if (!_isInitialized) {
      _chiefComplaint = data.chiefComplaint;
      _otherComplaints = List<String>.from(data.otherComplaints ?? []);
      _duration = data.chiefComplaintDuration;
      _severity = data.chiefComplaintSeverity ?? 'Mild';
      _historyController.text = data.historyOfPresentIllness ?? '';
      _onset = data.onset;
      _precipitatingFactor = data.precipitatingFactor;
      _customPrecipitatingController.text =
          data.customPrecipitatingFactor ?? '';
      _qualityOfPain = List<String>.from(data.qualityOfPain ?? []);
      _relievingFactor = data.relievingFactor;
      _customRelievingController.text = data.customRelievingFactor ?? '';
      _siteOfPain = List<String>.from(data.siteOfPain ?? []);
      _temporalVariation = data.temporalVariation;
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _historyController.dispose();
    _customPrecipitatingController.dispose();
    _customRelievingController.dispose();
    super.dispose();
  }

  void _onBack() {
    context.read<NeurologicalAssessmentBloc>().add(GoToStep(0));
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final complaintsData = NeurologicalAssessmentData(
        assessmentType: 'Neurological Assessment',
        chiefComplaint: _chiefComplaint,
        otherComplaints: _otherComplaints,
        chiefComplaintDuration: _duration,
        chiefComplaintSeverity: _severity,
        historyOfPresentIllness: _historyController.text,
        onset: _onset,
        precipitatingFactor: _precipitatingFactor,
        customPrecipitatingFactor: _customPrecipitatingController.text.isEmpty
            ? null
            : _customPrecipitatingController.text,
        qualityOfPain: _qualityOfPain,
        relievingFactor: _relievingFactor,
        customRelievingFactor: _customRelievingController.text.isEmpty
            ? null
            : _customRelievingController.text,
        siteOfPain: _siteOfPain,
        temporalVariation: _temporalVariation,
      );

      context.read<NeurologicalAssessmentBloc>().add(
        UpdateChiefComplaints(complaintsData),
      );
      context.read<NeurologicalAssessmentBloc>().add(GoToStep(2));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NeurologicalAssessmentBloc, NeurologicalAssessmentState>(
      builder: (context, state) {
        if (state is NeurologicalAssessmentLoaded) {
          _initializeFromBloc(state.data);

          return Form(
              key: _formKey,
              child: Column(
                children: [
                  const Divider(height: 1, color: Color(0xFFD8D8D8)),
                  StepIndicator(
                    currentStep: 2,
                    totalSteps: 5,
                    onStepTapped: (stepIndex) {
                      context.read<NeurologicalAssessmentBloc>().add(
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
                            assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                            title: 'Chief Complaints',
                          ),
                          const SizedBox(height: 28),

                          // Chief Complaints Dropdown
                          CustomDropdown(
                            label: "Chief Complaints",
                            value: _chiefComplaint,
                            options: _chiefComplaintOptions,
                            hint: "Select one that applies",
                            isExpanded: _isChiefComplaintsExpanded,
                            onTap: () => setState(
                              () => _isChiefComplaintsExpanded =
                                  !_isChiefComplaintsExpanded,
                            ),
                            onSelected: (value) => setState(() {
                              _chiefComplaint = _chiefComplaint == value
                                  ? null
                                  : value;
                              _isChiefComplaintsExpanded = false;
                            }),
                          ),
                          const SizedBox(height: 20),

                          // Other Complaints Multi-select
                          MultiSelectDropdown(
                            label: "Other Complaints",
                            selectedValues: _otherComplaints,
                            options: _otherComplaintOptions,
                            hint: "Select all that apply",
                            isExpanded: _isOtherComplaintsExpanded,
                            onTap: () => setState(
                              () => _isOtherComplaintsExpanded =
                                  !_isOtherComplaintsExpanded,
                            ),
                            onSelectionChanged: (newSelection) => setState(() {
                              _otherComplaints = newSelection;
                            }),
                          ),
                          const SizedBox(height: 20),

                          // Duration of Chief Complaint
                          RadioButtonGroup(
                            label: "Duration of Chief Complaint",
                            selectedValue: _duration,
                            options: _durationOptions,
                            onChanged: (value) =>
                                setState(() => _duration = value),
                          ),
                          const SizedBox(height: 20),

                          // Severity Assessment
                          HorizontalRadioButtonGroup(
                            label: "Severity Assessment",
                            selectedValue: _severity,
                            options: const ['Mild', 'Severe'],
                            onChanged: (value) =>
                                setState(() => _severity = value),
                          ),
                          const SizedBox(height: 29),

                          // History of Present Illness
                          LabeledTextField(
                            label: "History of Present Illness",
                            controller: _historyController,
                            hint:
                                "Enter detailed history through online consultation...",
                            maxLines: 3,
                            textAlignVertical: TextAlignVertical.top,
                          ),
                          const SizedBox(height: 27),

                          // Onset
                          HorizontalRadioButtonGroup(
                            label: "Onset",
                            selectedValue: _onset,
                            options: const ['Sudden', 'Gradual'],
                            onChanged: (value) =>
                                setState(() => _onset = value),
                          ),
                          const SizedBox(height: 26),

                          // Precipitating Factor
                          HorizontalRadioButtonGroup(
                            label: "Precipitating Factor",
                            selectedValue: _precipitatingFactor,
                            options: const ['On Movement', 'Other'],
                            onChanged: (value) =>
                                setState(() => _precipitatingFactor = value),
                            showOtherOption: true,
                            otherController: _customPrecipitatingController,
                          ),
                          const SizedBox(height: 24),

                          // Quality of Pain Multi-select
                          MultiSelectDropdown(
                            label: "Quality of Pain",
                            selectedValues: _qualityOfPain,
                            options: _qualityOfPainOptions,
                            hint: "Select all that apply",
                            isExpanded: _isQualityOfPainExpanded,
                            onTap: () => setState(
                              () => _isQualityOfPainExpanded =
                                  !_isQualityOfPainExpanded,
                            ),
                            onSelectionChanged: (newSelection) => setState(() {
                              _qualityOfPain = newSelection;
                            }),
                          ),
                          const SizedBox(height: 21),

                          // Relieving Factor
                          RadioButtonGroup(
                            label: "Relieving Factor",
                            selectedValue: _relievingFactor,
                            options: const [
                              'On Rest',
                              'Medication',
                              'Movement',
                              'Other',
                            ],
                            onChanged: (value) =>
                                setState(() => _relievingFactor = value),
                            showOtherOption: true,
                            otherController: _customRelievingController,
                          ),
                          const SizedBox(height: 20),

                          PainSiteSelector(),
                          const SizedBox(height: 24),

                          // Temporal Variation
                          RadioButtonGroup(
                            label: "Temporal Variation",
                            selectedValue: _temporalVariation,
                            options: const ['Morning', 'Evening', 'Night'],
                            onChanged: (value) =>
                                setState(() => _temporalVariation = value),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),

                  // Navigation
                  AssessmentNavigation(
                    onBackPressed: _onBack,
                    onNextPressed: _onNext,
                  ),
                ],
              ),
            );
        } else if (state is NeurologicalAssessmentError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                    "Couldn't load data. Please try again.",
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
