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

class CommunityStep5Postnatal extends StatefulWidget {
  const CommunityStep5Postnatal({super.key});

  @override
  State<CommunityStep5Postnatal> createState() =>
      _CommunityStep5PostnatalState();
}

class _CommunityStep5PostnatalState extends State<CommunityStep5Postnatal> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for Obstetric History
  late TextEditingController _gScoreController;
  late TextEditingController _lScoreController;
  late TextEditingController _pScoreController;
  late TextEditingController _aScoreController;

  // Controllers for text fields
  late TextEditingController _previousPregnancyController;
  late TextEditingController _lmpController;
  late TextEditingController _eddController;

  // State variables
  String? _maritalStatus;
  int? _durationOfMarriage;
  String? _consanguinity;
  String? _menstrualHistory;

  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _gScoreController = TextEditingController();
    _lScoreController = TextEditingController();
    _pScoreController = TextEditingController();
    _aScoreController = TextEditingController();
    _previousPregnancyController = TextEditingController();
    _lmpController = TextEditingController();
    _eddController = TextEditingController();
  }

  void _initializeFromBloc(CommunityAssessmentData data) {
    if (!_isInitialized) {
      _gScoreController.text = data.gScore ?? '';
      _lScoreController.text = data.lScore ?? '';
      _pScoreController.text = data.pScore ?? '';
      _aScoreController.text = data.aScore ?? '';
      _previousPregnancyController.text = data.previousPregnancy ?? '';
      _maritalStatus = data.maritalStatus;
      _durationOfMarriage = data.durationOfMarriage;
      _consanguinity = data.consanguinity;
      _menstrualHistory = data.menstrualHistory;
      _lmpController.text = data.lmp ?? '';
      _eddController.text = data.edd ?? '';
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _gScoreController.dispose();
    _lScoreController.dispose();
    _pScoreController.dispose();
    _aScoreController.dispose();
    _previousPregnancyController.dispose();
    _lmpController.dispose();
    _eddController.dispose();
    super.dispose();
  }

  void _onBack() {
    context.read<CommunityAssessmentBloc>().add(GoToStep(3));
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final postnatalData = CommunityAssessmentData(
        assessmentType: 'Community Assessment',
        gScore: _gScoreController.text.isEmpty ? null : _gScoreController.text,
        lScore: _lScoreController.text.isEmpty ? null : _lScoreController.text,
        pScore: _pScoreController.text.isEmpty ? null : _pScoreController.text,
        aScore: _aScoreController.text.isEmpty ? null : _aScoreController.text,
        previousPregnancy: _previousPregnancyController.text.isEmpty
            ? null
            : _previousPregnancyController.text,
        maritalStatus: _maritalStatus,
        durationOfMarriage: _durationOfMarriage,
        consanguinity: _consanguinity,
        menstrualHistory: _menstrualHistory,
        lmp: _lmpController.text.isEmpty ? null : _lmpController.text,
        edd: _eddController.text.isEmpty ? null : _eddController.text,
      );

      context.read<CommunityAssessmentBloc>().add(
        UpdatePostnatal(postnatalData),
      );
      context.read<CommunityAssessmentBloc>().add(GoToStep(5));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CommunityAssessmentBloc, CommunityAssessmentState>(
      builder: (context, state) {
        if (state is CommunityAssessmentLoaded) {
          _initializeFromBloc(state.data);

          return Form(
              key: _formKey,
              child: Column(
                children: [
                  const Divider(height: 1, color: Color(0xFFD8D8D8)),
                  StepIndicator(
                    currentStep: 5,
                    totalSteps: 7,
                    onStepTapped: (stepIndex) {
                      context.read<CommunityAssessmentBloc>().add(
                        GoToStep(stepIndex),
                      );
                    },
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          StepHeader(
                            assetPath: Assessment.postnatalIcon,
                            title: 'Postnatal',
                          ),
                          const SizedBox(height: 28),

                          // Obstetric History Section
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    "Obstetric History",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                      color: Color(primaryColor),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: LabeledTextField(
                                      label: "G Score",
                                      controller: _gScoreController,
                                      hint: "Enter G Score",
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: LabeledTextField(
                                      label: "L Score",
                                      controller: _lScoreController,
                                      hint: "Enter L Score",
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: LabeledTextField(
                                      label: "P Score",
                                      controller: _pScoreController,
                                      hint: "Enter P Score",
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: LabeledTextField(
                                      label: "A Score",
                                      controller: _aScoreController,
                                      hint: "Enter A Score",
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // Previous Pregnancy
                          LabeledTextField(
                            label: "Previous Pregnancy",
                            controller: _previousPregnancyController,
                            hint: "Enter Previous Pregnancy Details...",
                            maxLines: 3,
                            textAlignVertical: TextAlignVertical.top,
                          ),
                          const SizedBox(height: 24),

                          // Marital Status
                          HorizontalRadioButtonGroup(
                            label: "Marital Status",
                            selectedValue: _maritalStatus,
                            options: const ['Married', 'Unmarried'],
                            onChanged: (value) =>
                                setState(() => _maritalStatus = value),
                            columns: 2,
                          ),
                          const SizedBox(height: 24),

                          // Duration of Marriage
                          NumberInputField(
                            label: "Duration of Marriage",
                            value: _durationOfMarriage,
                            onChanged: (value) =>
                                setState(() => _durationOfMarriage = value),
                            hint: "Years",
                            minValue: 0,
                            maxValue: 100,
                          ),
                          const SizedBox(height: 24),

                          // Consanguinity
                          RadioButtonGroup(
                            label: "Consanguinity",
                            selectedValue: _consanguinity,
                            options: const ['1°', '2°', '3°'],
                            onChanged: (value) =>
                                setState(() => _consanguinity = value),
                          ),
                          const SizedBox(height: 24),

                          // Menstrual History
                          HorizontalRadioButtonGroup(
                            label: "Menstrual History",
                            selectedValue: _menstrualHistory,
                            options: const ['Regular', 'Irregular'],
                            onChanged: (value) =>
                                setState(() => _menstrualHistory = value),
                            columns: 2,
                          ),
                          const SizedBox(height: 24),

                          // LMP
                          LabeledTextField(
                            label: "LMP",
                            controller: _lmpController,
                            hint: "Enter last menstrual period details...",
                            maxLines: 2,
                            textAlignVertical: TextAlignVertical.top,
                          ),
                          const SizedBox(height: 24),

                          // EDD
                          LabeledTextField(
                            label: "EDD",
                            controller: _eddController,
                            hint: "Enter expected date of delivery details...",
                            maxLines: 2,
                            textAlignVertical: TextAlignVertical.top,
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
        } else if (state is CommunityAssessmentError) {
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

// Custom Number Input Field Component
class NumberInputField extends StatelessWidget {
  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String? hint;
  final int? minValue;
  final int? maxValue;

  const NumberInputField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
    this.minValue,
    this.maxValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0x1aA9A9A9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Color(primaryColor),
                  ),
                  decoration: InputDecoration(
                    hintText: hint ?? 'Enter value',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      color: Color(0xFF939393),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                  controller: TextEditingController(
                    text: value?.toString() ?? '',
                  ),
                  onChanged: (val) {
                    if (val.isEmpty) {
                      onChanged(null);
                      return;
                    }
                    final parsedValue = int.tryParse(val);
                    if (parsedValue != null) {
                      if (minValue != null && parsedValue < minValue!) return;
                      if (maxValue != null && parsedValue > maxValue!) return;
                      onChanged(parsedValue);
                    }
                  },
                ),
              ),
              Container(width: 1, height: 30, color: const Color(0xFFEBEBEB)),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      final currentValue = value ?? 0;
                      final newValue = currentValue + 1;
                      if (maxValue == null || newValue <= maxValue!) {
                        onChanged(newValue);
                      }
                    },
                    child: Container(
                      width: 40,
                      height: 23,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFEBEBEB),
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_up,
                        size: 16,
                        color: Color(0xFF939393),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      final currentValue = value ?? 0;
                      final newValue = currentValue - 1;
                      final minVal = minValue ?? 0;
                      if (newValue >= minVal) {
                        onChanged(newValue);
                      }
                    },
                    child: SizedBox(
                      width: 40,
                      height: 23,
                      child: const Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: Color(0xFF939393),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
