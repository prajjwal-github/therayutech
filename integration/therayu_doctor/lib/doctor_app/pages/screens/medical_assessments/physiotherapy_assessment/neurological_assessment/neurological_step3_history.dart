// neurological_step3_history.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/previous_history_section.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/neurological_assessment_data.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class NeurologicalStep3History extends StatefulWidget {
  const NeurologicalStep3History({super.key});

  @override
  State<NeurologicalStep3History> createState() =>
      _NeurologicalStep3HistoryState();
}

class _NeurologicalStep3HistoryState extends State<NeurologicalStep3History> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _surgicalHistoryController;
  late TextEditingController _physiotherapyController;
  late TextEditingController _customHabitController;

  // State variables
  List<String> _medicalHistory = [];
  List<String> _familyHistory = [];
  // Structured Previous History (Previous History Assessment.docx)
  List<String> _pmhConditions = [];
  String _pmhSince = '';
  List<String> _pshProcedures = [];
  String _pshSince = '';
  List<String> _currentMeds = [];
  String _additionalMeds = '';
  String _drugAllergies = '';
  String? _appetite;
  String? _bowel;
  String? _sleep;
  String? _diet;
  String? _bladder;
  String? _habits;
  // String? _customHabit;

  // Habit durations
  String? _alcoholDuration;
  String? _smokingDuration;
  String? _tobaccoDuration;

  // Dropdown states
  bool _isMedicalHistoryExpanded = false;
  bool _isFamilyHistoryExpanded = false;

  bool _isInitialized = false;

  // Options
  final List<String> _medicalHistoryOptions = [
    'Hypertension',
    'Diabetes',
    'Heart Disease',
    'Stroke',
    'Epilepsy',
    'Depression',
    'Anxiety',
    'Migraine',
    'Arthritis',
    'Asthma',
    'Cancer',
    'Kidney Disease',
  ];

  final List<String> _familyHistoryOptions = [
    'Hypertension',
    'Diabetes',
    'Heart Disease',
    'Stroke',
    'Epilepsy',
    'Depression',
    'Alzheimer\'s Disease',
    'Parkinson\'s Disease',
    'Cancer',
    'Mental Illness',
  ];

  @override
  void initState() {
    super.initState();
    _surgicalHistoryController = TextEditingController();
    _physiotherapyController = TextEditingController();
    _customHabitController = TextEditingController();
  }

  void _initializeFromBloc(NeurologicalAssessmentData data) {
    if (!_isInitialized) {
      _medicalHistory = List<String>.from(data.medicalHistory ?? []);
      _surgicalHistoryController.text = data.surgicalHistory ?? '';
      _familyHistory = List<String>.from(data.familyHistory ?? []);
      _pmhConditions = List<String>.from(data.prevMedicalConditions ?? []);
      _pmhSince = data.prevMedicalSince ?? '';
      _pshProcedures = List<String>.from(data.prevSurgicalProcedures ?? []);
      _pshSince = data.prevSurgicalSince ?? '';
      _currentMeds = List<String>.from(data.currentMedications ?? []);
      _additionalMeds = data.additionalMedications ?? '';
      _drugAllergies = data.drugAllergies ?? '';
      _physiotherapyController.text = data.physiotherapy ?? '';
      _appetite = data.appetite;
      _bowel = data.bowel;
      _sleep = data.sleep;
      _diet = data.diet;
      _bladder = data.bladder;
      _habits = data.habits;
      // _customHabit = data.customHabit;
      _customHabitController.text = data.customHabit ?? '';
      _alcoholDuration = data.alcoholDuration;
      _smokingDuration = data.smokingDuration;
      _tobaccoDuration = data.tobaccoDuration;
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _surgicalHistoryController.dispose();
    _physiotherapyController.dispose();
    _customHabitController.dispose();
    super.dispose();
  }

  void _onBack() {
    context.read<NeurologicalAssessmentBloc>().add(GoToStep(1));
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final historyData = NeurologicalAssessmentData(
        assessmentType: 'Neurological Assessment',
        medicalHistory: _medicalHistory,
        surgicalHistory: _surgicalHistoryController.text,
        familyHistory: _familyHistory,
        prevMedicalConditions: _pmhConditions,
        prevMedicalSince: _pmhSince.trim().isEmpty ? null : _pmhSince.trim(),
        prevSurgicalProcedures: _pshProcedures,
        prevSurgicalSince: _pshSince.trim().isEmpty ? null : _pshSince.trim(),
        currentMedications: _currentMeds,
        additionalMedications:
            _additionalMeds.trim().isEmpty ? null : _additionalMeds.trim(),
        drugAllergies:
            _drugAllergies.trim().isEmpty ? null : _drugAllergies.trim(),
        physiotherapy: _physiotherapyController.text,
        appetite: _appetite,
        bowel: _bowel,
        sleep: _sleep,
        diet: _diet,
        bladder: _bladder,
        habits: _habits,
        customHabit: _customHabitController.text.isEmpty
            ? null
            : _customHabitController.text,
        alcoholDuration: _alcoholDuration,
        smokingDuration: _smokingDuration,
        tobaccoDuration: _tobaccoDuration,
      );

      context.read<NeurologicalAssessmentBloc>().add(
        UpdatePastPersonalHistory(historyData),
      );
      context.read<NeurologicalAssessmentBloc>().add(GoToStep(3));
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
                    currentStep: 3,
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
                            assetPath: Assessment.pastHistoryIcon,
                            title: 'Past History',
                          ),
                          const SizedBox(height: 28),

                          // Past History Section
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Structured Previous History (Medical /
                              // Surgical / Current Medications).
                              PreviousHistorySection(
                                medicalConditions: _pmhConditions,
                                medicalSince: _pmhSince,
                                surgicalProcedures: _pshProcedures,
                                surgicalSince: _pshSince,
                                currentMedications: _currentMeds,
                                additionalMedications: _additionalMeds,
                                drugAllergies: _drugAllergies,
                                onMedicalConditionsChanged: (v) =>
                                    setState(() => _pmhConditions = v),
                                onMedicalSinceChanged: (v) => _pmhSince = v,
                                onSurgicalProceduresChanged: (v) =>
                                    setState(() => _pshProcedures = v),
                                onSurgicalSinceChanged: (v) => _pshSince = v,
                                onCurrentMedicationsChanged: (v) =>
                                    setState(() => _currentMeds = v),
                                onAdditionalMedicationsChanged: (v) =>
                                    _additionalMeds = v,
                                onDrugAllergiesChanged: (v) =>
                                    _drugAllergies = v,
                              ),
                              const SizedBox(height: 19),

                              // Family History
                              MultiSelectDropdown(
                                label: "Family History",
                                selectedValues: _familyHistory,
                                options: _familyHistoryOptions,
                                hint: "Select all that apply",
                                isExpanded: _isFamilyHistoryExpanded,
                                onTap: () => setState(
                                  () => _isFamilyHistoryExpanded =
                                      !_isFamilyHistoryExpanded,
                                ),
                                onSelectionChanged: (newSelection) =>
                                    setState(() {
                                      _familyHistory = newSelection;
                                    }),
                              ),
                              const SizedBox(height: 23),

                              // Physiotherapy
                              LabeledTextField(
                                label: "Physiotherapy",
                                controller: _physiotherapyController,
                                hint: "Describe any physiotherapy treatments",
                                maxLines: 1,
                                textAlignVertical: TextAlignVertical.top,
                              ),
                            ],
                          ),
                          // ),
                          const SizedBox(height: 36),

                          // Personal History Section
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StepHeader(
                                assetPath: Assessment.personalHistoryIcon,
                                title: 'Personal History',
                              ),
                              const SizedBox(height: 23),

                              // Appetite
                              HorizontalRadioButtonGroup(
                                label: "Appetite",
                                selectedValue: _appetite,
                                options: const ['Adequate', 'Inadequate'],
                                onChanged: (value) =>
                                    setState(() => _appetite = value),
                              ),
                              const SizedBox(height: 19),

                              // Bowel
                              HorizontalRadioButtonGroup(
                                label: "Bowel",
                                selectedValue: _bowel,
                                options: const ['Regular', 'Constipated'],
                                onChanged: (value) =>
                                    setState(() => _bowel = value),
                              ),
                              const SizedBox(height: 21),

                              // Sleep
                              RadioButtonGroup(
                                label: "Sleep",
                                selectedValue: _sleep,
                                options: const [
                                  'Normal (6–8 hours)',
                                  'Disturb',
                                  'Excessive (>8 hours)',
                                ],
                                onChanged: (value) =>
                                    setState(() => _sleep = value),
                              ),
                              const SizedBox(height: 24),

                              // Diet
                              RadioButtonGroup(
                                label: "Diet",
                                selectedValue: _diet,
                                options: const [
                                  'Vegetarian',
                                  'Non-Vegetarian',
                                  'Vegan',
                                ],
                                onChanged: (value) =>
                                    setState(() => _diet = value),
                              ),
                              const SizedBox(height: 26),

                              // Bladder
                              RadioButtonGroup(
                                label: "Bladder",
                                selectedValue: _bladder,
                                options: const [
                                  'Adequate',
                                  'Regular',
                                  'Catheterised',
                                ],
                                onChanged: (value) =>
                                    setState(() => _bladder = value),
                              ),
                              const SizedBox(height: 25),

                              // Habits
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Habits",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                      color: Color(primaryColor),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Column(
                                    children: ['Alcohol', 'Smoking', 'Tobacco', 'None', 'Other'].map((
                                      option,
                                    ) {
                                      bool isSelected = _habits == option;
                                      bool showDuration =
                                          isSelected &&
                                          (option == 'Alcohol' ||
                                              option == 'Smoking' ||
                                              option == 'Tobacco');
                                      bool showOtherInput =
                                          isSelected && option == 'Other';

                                      return Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            GestureDetector(
                                              onTap: () => setState(() {
                                                _habits = option;
                                                if (option == 'Other') {
                                                  // Clear other durations when selecting Other
                                                  _alcoholDuration = null;
                                                  _smokingDuration = null;
                                                  _tobaccoDuration = null;
                                                } else if (option !=
                                                        'Alcohol' &&
                                                    option != 'Smoking' &&
                                                    option != 'Tobacco') {
                                                  // Clear all durations and custom text when selecting None
                                                  _alcoholDuration = null;
                                                  _smokingDuration = null;
                                                  _tobaccoDuration = null;
                                                  _customHabitController
                                                      .clear();
                                                }
                                              }),
                                              child: Row(
                                                children: [
                                                  // Radio button
                                                  Container(
                                                    width: 20,
                                                    height: 20,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? const Color(
                                                                secondaryColor,
                                                              )
                                                            : const Color(
                                                                0xFF939393,
                                                              ),
                                                        width: 1,
                                                      ),
                                                    ),
                                                    child: isSelected
                                                        ? Center(
                                                            child: Container(
                                                              width: 12,
                                                              height: 12,
                                                              decoration: const BoxDecoration(
                                                                gradient: LinearGradient(
                                                                  colors: [
                                                                    Color(
                                                                      secondaryColor,
                                                                    ),
                                                                    Color(
                                                                      0xff55C3D0,
                                                                    ),
                                                                  ],
                                                                ),
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                            ),
                                                          )
                                                        : null,
                                                  ),
                                                  const SizedBox(width: 15),

                                                  // Option text
                                                  Text(
                                                    option,
                                                    style: const TextStyle(
                                                      fontFamily: 'Poppins',
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontSize: 14,
                                                      color: Color(
                                                        primaryColor,
                                                      ),
                                                    ),
                                                  ),

                                                  if (showDuration) ...[
                                                    const Spacer(),
                                                    _buildDurationDropdown(
                                                      option,
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),

                                            if (showOtherInput) ...[
                                              const SizedBox(height: 8),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  left: 35,
                                                ),
                                                child: TextFormField(
                                                  controller:
                                                      _customHabitController,
                                                  decoration: InputDecoration(
                                                    hintText:
                                                        'Specify other factor...',
                                                    hintStyle: const TextStyle(
                                                      fontSize: 12,
                                                      color: Color(0xFF939393),
                                                    ),
                                                    filled: true,
                                                    fillColor: const Color(
                                                      0x1AA9A9A9,
                                                    ),
                                                    contentPadding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 8,
                                                          horizontal: 12,
                                                        ),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                      borderSide:
                                                          const BorderSide(
                                                            color: Color(
                                                              0xFFEBEBEB,
                                                            ),
                                                          ),
                                                    ),
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                6,
                                                              ),
                                                          borderSide:
                                                              const BorderSide(
                                                                color: Color(
                                                                  0xFFEBEBEB,
                                                                ),
                                                              ),
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // ),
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

  Widget _buildDurationDropdown(String habitType) {
    String? currentDuration;
    switch (habitType) {
      case 'Alcohol':
        currentDuration = _alcoholDuration;
        break;
      case 'Smoking':
        currentDuration = _smokingDuration;
        break;
      case 'Tobacco':
        currentDuration = _tobaccoDuration;
        break;
    }

    return Container(
      width: 120,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFEBEBEB)),
        borderRadius: BorderRadius.circular(6),
        color: Colors.white,
      ),
      child: DropdownButton<String>(
        value: currentDuration,
        hint: const Text(
          'Duration',
          style: TextStyle(fontSize: 12, color: Color(0xFF939393)),
        ),
        icon: const Icon(
          Icons.keyboard_arrow_down,
          color: Color(0xFF939393),
          size: 20,
        ),
        underline: Container(),
        isDense: true,
        items:
            [
              '< 1 year',
              '1-2 years',
              '2-5 years',
              '5-10 years',
              '> 10 years',
            ].map((String duration) {
              return DropdownMenuItem<String>(
                value: duration,
                child: Text(
                  duration,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(primaryColor),
                  ),
                ),
              );
            }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            switch (habitType) {
              case 'Alcohol':
                _alcoholDuration = newValue;
                break;
              case 'Smoking':
                _smokingDuration = newValue;
                break;
              case 'Tobacco':
                _tobaccoDuration = newValue;
                break;
            }
          });
        },
      ),
    );
  }
}
