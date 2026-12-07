import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/ayurvedic_assessment_data.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class Step3MedicalHistory extends StatefulWidget {
  const Step3MedicalHistory({super.key});

  @override
  State<Step3MedicalHistory> createState() => _Step3MedicalHistoryState();
}

class _Step3MedicalHistoryState extends State<Step3MedicalHistory> {
  final TextEditingController _pastSurgeriesController =
      TextEditingController();
  final TextEditingController _foodAllergyController = TextEditingController();
  final TextEditingController _drugAllergyController = TextEditingController();
  final TextEditingController _environmentalAllergyController =
      TextEditingController();

  // Known Conditions
  List<String> selectedKnownConditions = [];
  final List<String> knownConditions = [
    'Diabetes',
    'Hypertension',
    'Thyroid disorders',
    'Asthma',
    'Arthritis',
    'Digestive disorders',
    'Skin diseases',
    'Heart disease',
  ];

  // Control dropdown expansion
  bool _isKnownConditionsExpanded = false;
  bool _isInitialized = false;

  // Allergies
  String selectedAllergyType = '';

  // Family History
  List<String> selectedFamilyConditions = [];
  final List<String> familyConditions = [
    'Diabetes',
    'Hypertension',
    'Heart disease',
    'Cancer',
    'Thyroid disorders',
    'Arthritis',
    'None',
  ];

  // Control family conditions dropdown expansion
  bool _isFamilyConditionsExpanded = false;

  // Lifestyle History
  String selectedDietType = 'Vegetarian';
  String selectedDietHabits = 'Regular meals';
  String selectedSleepPattern = 'Normal (6-8 hours)';

  @override
  void initState() {
    super.initState();
  }

  void _initializeFromBloc(AyurvedicAssessmentData data) {
    if (!_isInitialized) {
      selectedKnownConditions = List<String>.from(data.knownConditions ?? []);
      _pastSurgeriesController.text = data.pastSurgeries ?? '';
      selectedAllergyType = data.allergyType ?? '';
      _foodAllergyController.text = data.foodAllergyDetails ?? '';
      _drugAllergyController.text = data.drugAllergyDetails ?? '';
      _environmentalAllergyController.text =
          data.environmentalAllergyDetails ?? '';
      selectedFamilyConditions = List<String>.from(data.familyConditions ?? []);
      selectedDietType = data.dietType ?? 'Vegetarian';
      selectedDietHabits = data.dietHabits ?? 'Regular meals';
      selectedSleepPattern = data.sleepPattern ?? 'Normal (6-8 hours)';
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _pastSurgeriesController.dispose();
    _foodAllergyController.dispose();
    _drugAllergyController.dispose();
    _environmentalAllergyController.dispose();
    super.dispose();
  }

  void _onNextPressed() {
    final medicalHistoryData = AyurvedicAssessmentData(
      knownConditions: selectedKnownConditions,
      pastSurgeries: _pastSurgeriesController.text.trim(),
      allergyType: selectedAllergyType.isEmpty ? null : selectedAllergyType,
      foodAllergyDetails: _foodAllergyController.text.trim(),
      drugAllergyDetails: _drugAllergyController.text.trim(),
      environmentalAllergyDetails: _environmentalAllergyController.text.trim(),
      familyConditions: selectedFamilyConditions,
      dietType: selectedDietType,
      dietHabits: selectedDietHabits,
      sleepPattern: selectedSleepPattern,
    );

    context.read<AyurvedicAssessmentBloc>().add(
      UpdateMedicalHistory(medicalHistoryData),
    );
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(3));
  }

  void _onBackPressed() {
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(1));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AyurvedicAssessmentBloc, AssessmentState>(
      builder: (context, state) {
        if (state is AssessmentLoaded) {
          _initializeFromBloc(state.data);

          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: const Icon(Icons.arrow_back, color: Color(0xFFACACAC)),
              title: const Text(
                "Ayurvedic Assessment",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(primaryColor),
                  letterSpacing: -0.32,
                ),
              ),
              centerTitle: false,
            ),
            body: Column(
              children: [
                const Divider(height: 1, color: Color(0xFFD8D8D8)),
                // progress indicator
                StepIndicator(
                  currentStep: 3,
                  totalSteps: 7,
                  onStepTapped: (stepIndex) {
                    context.read<AyurvedicAssessmentBloc>().add(
                      GoToStep(stepIndex),
                    );
                  },
                ),
                // content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // medical history header
                        StepHeader(
                          assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                          title: 'Medical History',
                        ),
                        const SizedBox(height: 24),

                        // known conditions
                        _buildSubsectionTitle('Known Conditions'),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => setState(
                            () => _isKnownConditionsExpanded =
                                !_isKnownConditionsExpanded,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x1AA9A9A9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFEBEBEB),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    selectedKnownConditions.isEmpty
                                        ? "Select all that apply"
                                        : "${selectedKnownConditions.length} selected",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14,
                                      letterSpacing: -0.32,
                                      color: selectedKnownConditions.isEmpty
                                          ? const Color(0xFF939393)
                                          : const Color(0xFF333333),
                                    ),
                                  ),
                                ),
                                Icon(
                                  _isKnownConditionsExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: const Color(0xFF666666),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (_isKnownConditionsExpanded) ...[
                          const SizedBox(height: 8),
                          Container(
                            height: 250,
                            decoration: BoxDecoration(
                              color: const Color(0x1AA9A9A9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFEBEBEB),
                              ),
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                children: knownConditions.map((condition) {
                                  bool isSelected = selectedKnownConditions
                                      .contains(condition);
                                  return GestureDetector(
                                    onTap: () => setState(() {
                                      if (isSelected) {
                                        selectedKnownConditions.remove(
                                          condition,
                                        );
                                      } else {
                                        selectedKnownConditions.add(condition);
                                      }
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: const Color(0xFFEBEBEB),
                                            width: 0.5,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 20,
                                            height: 20,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              color: isSelected
                                                  ? const Color(secondaryColor)
                                                  : Colors.white,
                                              border: Border.all(
                                                color: isSelected
                                                    ? const Color(
                                                        secondaryColor,
                                                      )
                                                    : const Color(0xFF939393),
                                                width: 1,
                                              ),
                                            ),
                                            child: isSelected
                                                ? const Icon(
                                                    Icons.check,
                                                    color: Colors.white,
                                                    size: 14,
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              condition,
                                              style: const TextStyle(
                                                fontFamily: 'Poppins',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 14,
                                                color: Color(primaryColor),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),

                        // past surgeries
                        _buildSubsectionTitle('Past Surgeries'),
                        const SizedBox(height: 8),
                        _buildTextArea(
                          controller: _pastSurgeriesController,
                          hintText: 'Enter surgery details...',
                        ),
                        const SizedBox(height: 20),

                        // allergies
                        _buildSubsectionTitle('Allergies'),
                        const SizedBox(height: 8),
                        _buildAllergySection(),
                        const SizedBox(height: 20),

                        // family history header
                        StepHeader(
                          assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                          title: 'Family History',
                        ),
                        const SizedBox(height: 24),

                        // conditions in immediate family
                        _buildSubsectionTitle('Conditions in Immediate Family'),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => setState(
                            () => _isFamilyConditionsExpanded =
                                !_isFamilyConditionsExpanded,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x1AA9A9A9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFEBEBEB),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    selectedFamilyConditions.isEmpty
                                        ? "Select all that apply"
                                        : "${selectedFamilyConditions.length} selected",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14,
                                      letterSpacing: -0.32,
                                      color: selectedFamilyConditions.isEmpty
                                          ? const Color(0xFF939393)
                                          : const Color(0xFF333333),
                                    ),
                                  ),
                                ),
                                Icon(
                                  _isFamilyConditionsExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: const Color(0xFF666666),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (_isFamilyConditionsExpanded) ...[
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0x1AA9A9A9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFEBEBEB),
                              ),
                            ),
                            child: Column(
                              children: familyConditions.map((condition) {
                                bool isSelected = selectedFamilyConditions
                                    .contains(condition);
                                return GestureDetector(
                                  onTap: () => setState(() {
                                    if (isSelected) {
                                      selectedFamilyConditions.remove(
                                        condition,
                                      );
                                    } else {
                                      selectedFamilyConditions.add(condition);
                                    }
                                  }),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: const Color(0xFFEBEBEB),
                                          width: 0.5,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            color: isSelected
                                                ? const Color(secondaryColor)
                                                : Colors.white,
                                            border: Border.all(
                                              color: isSelected
                                                  ? const Color(secondaryColor)
                                                  : const Color(0xFF939393),
                                              width: 1,
                                            ),
                                          ),
                                          child: isSelected
                                              ? const Icon(
                                                  Icons.check,
                                                  color: Colors.white,
                                                  size: 14,
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            condition,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 14,
                                              color: Color(primaryColor),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),

                        // lifestyle history header
                        StepHeader(
                          assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                          title: 'Lifestyle History',
                        ),
                        const SizedBox(height: 24),

                        // diet type
                        _buildSubsectionTitle('Diet Type'),
                        const SizedBox(height: 8),
                        _buildRadioGroup(
                          options: ['Vegetarian', 'Non-vegetarian', 'Vegan'],
                          selectedValue: selectedDietType,
                          onChanged: (value) {
                            setState(() {
                              selectedDietType = value;
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        // diet habits
                        _buildSubsectionTitle('Diet Habits'),
                        const SizedBox(height: 8),
                        _buildRadioGroup(
                          options: [
                            'Regular meals',
                            'Irregular meals',
                            'Spicy food preference',
                            'Cold food',
                            'Drinks preference',
                          ],
                          selectedValue: selectedDietHabits,
                          onChanged: (value) {
                            setState(() {
                              selectedDietHabits = value;
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        // sleep Pattern
                        _buildSubsectionTitle('Sleep Pattern'),
                        const SizedBox(height: 8),
                        _buildRadioGroup(
                          options: [
                            'Normal (6-8 hours)',
                            'Disturb',
                            'Excessive (>8 hours)',
                          ],
                          selectedValue: selectedSleepPattern,
                          onChanged: (value) {
                            setState(() {
                              selectedSleepPattern = value;
                            });
                          },
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),

                // navigation buttons
                AssessmentNavigation(
                  onBackPressed: _onBackPressed,
                  onNextPressed: _onNextPressed,
                ),
              ],
            ),
          );
        } else if (state is AssessmentError) {
          return Scaffold(
            body: Center(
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
            ),
          );
        } else {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
      },
    );
  }

  Widget _buildSubsectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w500,
        fontSize: 16,
        color: Color(primaryColor),
      ),
    );
  }

  Widget _buildTextArea({
    required TextEditingController controller,
    required String hintText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0x1AA9A9A9),
        border: Border.all(color: const Color(0xFFEBEBEB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
            fontSize: 14,
            letterSpacing: -0.32,
            color: Color(0xFF939393),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildAllergySection() {
    return Column(
      children: [
        _buildAllergyOption('Food', 'food'),
        if (selectedAllergyType == 'food')
          _buildAllergyDetails(_foodAllergyController),
        _buildAllergyOption('Drugs', 'drugs'),
        if (selectedAllergyType == 'drugs')
          _buildAllergyDetails(_drugAllergyController),
        _buildAllergyOption('Environmental', 'environmental'),
        if (selectedAllergyType == 'environmental')
          _buildAllergyDetails(_environmentalAllergyController),
        _buildAllergyOption('None', 'none'),
      ],
    );
  }

  Widget _buildAllergyOption(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selectedAllergyType == value
                    ? const Color(secondaryColor)
                    : const Color(0xFF939393),
                width: 1,
              ),
            ),
            child: selectedAllergyType == value
                ? Center(
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(secondaryColor), Color(0xff55C3D0)],
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 15),
          GestureDetector(
            onTap: () {
              setState(() {
                selectedAllergyType = value;
              });
            },
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: Color(primaryColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllergyDetails(TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(left: 35, bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0x1AA9A9A9),
        border: Border.all(color: const Color(0xFFEBEBEB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        maxLines: 2,
        decoration: const InputDecoration(
          hintText: 'Enter the details...',
          hintStyle: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
            fontSize: 14,
            letterSpacing: -0.32,
            color: Color(0xFF939393),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildRadioGroup({
    required List<String> options,
    required String selectedValue,
    required Function(String) onChanged,
  }) {
    return Column(
      children: options.map((option) {
        bool isSelected = selectedValue == option;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? const Color(secondaryColor)
                        : const Color(0xFF939393),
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
                                Color(secondaryColor),
                                Color(0xff55C3D0),
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 15),
              GestureDetector(
                onTap: () => onChanged(option),
                child: Text(
                  option,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Color(primaryColor),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
