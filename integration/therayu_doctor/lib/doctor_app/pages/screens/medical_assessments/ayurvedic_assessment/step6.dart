import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class Step6AdditionalParameters extends StatefulWidget {
  const Step6AdditionalParameters({super.key});

  @override
  State<Step6AdditionalParameters> createState() =>
      _Step6AdditionalParametersState();
}

class _Step6AdditionalParametersState extends State<Step6AdditionalParameters> {
  String? speechPattern;
  String? gunaPredominance;
  String? agniAppearance;
  String? ojasStatus;
  List<String> ojasSignsSelected = [];
  String? manasParikshaMood;
  String? mentalClarity;

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  void _loadExistingData() {
    final state = context.read<AyurvedicAssessmentBloc>().state;
    if (state is AssessmentLoaded) {
      setState(() {
        speechPattern = state.data.speechPattern;
        gunaPredominance = state.data.gunaPredominance;
        agniAppearance = state.data.agniAppearance;
        ojasStatus = state.data.ojasStatus;
        ojasSignsSelected = state.data.ojasSignsSelected ?? [];
        manasParikshaMood = state.data.manasParikshaMood;
        mentalClarity = state.data.mentalClarity;
      });
    }
  }

  void _updateData() {
    final currentState = context.read<AyurvedicAssessmentBloc>().state;
    if (currentState is AssessmentLoaded) {
      context.read<AyurvedicAssessmentBloc>().add(
        UpdateAdditionalParameters(
          currentState.data.copyWith(
            speechPattern: speechPattern,
            gunaPredominance: gunaPredominance,
            agniAppearance: agniAppearance,
            ojasStatus: ojasStatus,
            ojasSignsSelected: ojasSignsSelected,
            manasParikshaMood: manasParikshaMood,
            mentalClarity: mentalClarity,
          ),
        ),
      );
    }
  }

  void _toggleOjasSign(String sign) {
    setState(() {
      if (ojasSignsSelected.contains(sign)) {
        ojasSignsSelected.remove(sign);
      } else {
        ojasSignsSelected.add(sign);
      }
    });
  }

  void _onBack() {
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(4));
  }

  void _onNext() {
    _updateData();
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(6));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFACACAC)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Ayurvedic Assessment',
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
            currentStep: 6,
            totalSteps: 7,
            onStepTapped: (stepIndex) {
              context.read<AyurvedicAssessmentBloc>().add(GoToStep(stepIndex));
            },
          ),
          // content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // header
                  StepHeader(
                    assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                    title: 'Additional Ayurvedic Parameters',
                  ),

                  const SizedBox(height: 24),

                  // Prakriti Assessment
                  _buildSectionTitle('Prakriti Assessment'),
                  const SizedBox(height: 16),
                  _buildSubSectionTitle('Speech Pattern'),
                  const SizedBox(height: 12),
                  _buildRadioGroup(
                    value: speechPattern,
                    options: [
                      'Vata',
                      'Pitta',
                      'Kapha',
                      'Vata-Pitta',
                      'Pitta-Kapha',
                      'Vata-Kapha',
                      'Tridoshaja',
                    ],
                    onChanged: (value) => setState(() => speechPattern = value),
                  ),

                  const SizedBox(height: 24),

                  // Guna Predominance
                  _buildSubSectionTitle('Guna Predominance'),
                  const SizedBox(height: 12),
                  _buildRadioGroup(
                    value: gunaPredominance,
                    options: ['Sattva', 'Rajas', 'Tamas'],
                    onChanged: (value) =>
                        setState(() => gunaPredominance = value),
                  ),

                  const SizedBox(height: 24),

                  // Agni Pariksha
                  _buildSectionTitle('Agni Pariksha'),
                  const SizedBox(height: 16),
                  _buildSubSectionTitle('Appearance'),
                  const SizedBox(height: 12),
                  _buildRadioGroup(
                    value: agniAppearance,
                    options: [
                      'Sama',
                      'Manda (Low Kapha)',
                      'Tikshna (High Pitta)',
                      'Vishama (Irregular, Vata)',
                    ],
                    onChanged: (value) =>
                        setState(() => agniAppearance = value),
                  ),

                  const SizedBox(height: 24),

                  // Ojas Assessment
                  _buildSectionTitle('Ojas Assessment'),
                  const SizedBox(height: 16),
                  _buildSubSectionTitle('Ojas Status'),
                  const SizedBox(height: 12),
                  _buildRadioGroup(
                    value: ojasStatus,
                    options: ['Pravara', 'Madhyama', 'Avara'],
                    onChanged: (value) => setState(() => ojasStatus = value),
                  ),

                  const SizedBox(height: 16),
                  _buildSubSectionTitle('Signs'),
                  // const SizedBox(height: 12),
                  _buildCheckboxGroup(
                    selectedOptions: ojasSignsSelected,
                    options: [
                      'Fatigue',
                      'Lustrous skin',
                      'Weakness',
                      'Good stamina',
                      'None',
                    ],
                    onChanged: _toggleOjasSign,
                  ),

                  const SizedBox(height: 24),

                  // Manas Pariksha
                  _buildSectionTitle('Manas Pariksha'),
                  const SizedBox(height: 16),
                  _buildSubSectionTitle('Mood'),
                  const SizedBox(height: 12),
                  _buildRadioGroup(
                    value: manasParikshaMood,
                    options: ['Sattvic', 'Rajasic', 'Tamasic'],
                    onChanged: (value) =>
                        setState(() => manasParikshaMood = value),
                  ),

                  const SizedBox(height: 16),
                  _buildSubSectionTitle('Mental Clarity'),
                  const SizedBox(height: 12),
                  _buildRadioGroup(
                    value: mentalClarity,
                    options: ['Clear', 'Confused', 'Anxious', 'Depressed'],
                    onChanged: (value) => setState(() => mentalClarity = value),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // navigation buttons
          AssessmentNavigation(onBackPressed: _onBack, onNextPressed: _onNext),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
        fontSize: 18,
        color: Color(primaryColor),
      ),
    );
  }

  Widget _buildSubSectionTitle(String title) {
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

  Widget _buildRadioGroup({
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: options.map((option) {
        final isSelected = value?.toLowerCase() == option.toLowerCase();

        return InkWell(
          onTap: () => onChanged(option.toLowerCase()),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.only(bottom: 16),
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
                    color: Colors.white,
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
                const SizedBox(width: 12),
                Text(
                  option,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Color(primaryColor),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCheckboxGroup({
    required List<String> selectedOptions,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        ...options.map((option) {
          final isSelected = selectedOptions.contains(option);

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: InkWell(
              onTap: () => onChanged(option),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [
                                Color(secondaryColor),
                                Color(0xff55C3D0),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected ? null : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? const Color.fromARGB(0, 208, 208, 208)
                            : const Color(0xff5A5A5A),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      option,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                        color: Color(primaryColor),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
