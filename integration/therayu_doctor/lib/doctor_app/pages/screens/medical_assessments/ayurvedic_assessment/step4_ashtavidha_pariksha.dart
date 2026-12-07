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

class Step4AshtavidhaPariksha extends StatefulWidget {
  const Step4AshtavidhaPariksha({super.key});

  @override
  State<Step4AshtavidhaPariksha> createState() =>
      _Step4AshtavidhaParikshaState();
}

class _Step4AshtavidhaParikshaState extends State<Step4AshtavidhaPariksha> {
  final TextEditingController _nadiGatiOtherController =
      TextEditingController();
  final TextEditingController _mutraColorOtherController =
      TextEditingController();

  String? _selectedNadiGati;
  String? _selectedMutraColor;
  String? _selectedMutraFrequency;
  String? _selectedMalaPariksha;
  String? _selectedJihvaPariksha;

  @override
  void initState() {
    super.initState();
    _initializeFromState();
  }

  void _initializeFromState() {
    final state = context.read<AyurvedicAssessmentBloc>().state;
    if (state is AssessmentLoaded) {
      final data = state.data;
      _selectedNadiGati = data.nadiGati;
      _selectedMutraColor = data.mutraColor;
      _selectedMutraFrequency = data.mutraFrequency;
      _selectedMalaPariksha = data.malaPariksha;
      _selectedJihvaPariksha = data.jihvaPariksha;
      _nadiGatiOtherController.text = data.nadiGatiOther ?? '';
      _mutraColorOtherController.text = data.mutraColorOther ?? '';
    }
  }

  @override
  void dispose() {
    _nadiGatiOtherController.dispose();
    _mutraColorOtherController.dispose();
    super.dispose();
  }

  void _updateData() {
    context.read<AyurvedicAssessmentBloc>().add(
      UpdateAshtavidhaPariksha(
        AyurvedicAssessmentData(
          nadiGati: _selectedNadiGati,
          nadiGatiOther: _nadiGatiOtherController.text.isNotEmpty
              ? _nadiGatiOtherController.text
              : null,
          mutraColor: _selectedMutraColor,
          mutraColorOther: _mutraColorOtherController.text.isNotEmpty
              ? _mutraColorOtherController.text
              : null,
          mutraFrequency: _selectedMutraFrequency,
          malaPariksha: _selectedMalaPariksha,
          jihvaPariksha: _selectedJihvaPariksha,
        ),
      ),
    );
  }

  void _onBack() {
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(2));
  }

  void _onNext() {
    _updateData();
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(4));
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
            currentStep: 4,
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
                    title: 'Ashtavidha Pariksha - Part 1',
                  ),

                  const SizedBox(height: 22),

                  // Nadi Pariksha
                  _buildSectionTitle('Nadi Pariksha'),
                  const SizedBox(height: 18),
                  _buildSubSectionTitle('Nadi Gati'),
                  const SizedBox(height: 23),
                  _buildRadioGroup(
                    options: ['Mand', 'Sarpa', 'Hamsa', 'Other'],
                    selectedValue: _selectedNadiGati,
                    onChanged: (value) {
                      setState(() {
                        _selectedNadiGati = value;
                      });
                      _updateData();
                    },
                    otherController: _nadiGatiOtherController,
                    onOtherChanged: () => _updateData(),
                  ),

                  const SizedBox(height: 30),

                  // Mutra Pariksha
                  _buildSectionTitle('Mutra Pariksha'),
                  const SizedBox(height: 8),
                  _buildSubSectionTitle('Color'),
                  const SizedBox(height: 16),
                  _buildRadioGroup(
                    options: ['Sweta', 'Peeta', 'Rakta', 'Neela', 'Other'],
                    selectedValue: _selectedMutraColor,
                    onChanged: (value) {
                      setState(() {
                        _selectedMutraColor = value;
                      });
                      _updateData();
                    },
                    otherController: _mutraColorOtherController,
                    onOtherChanged: () => _updateData(),
                  ),

                  const SizedBox(height: 32),

                  _buildSubSectionTitle('Frequency'),
                  const SizedBox(height: 16),
                  _buildRadioGroup(
                    options: ['Normal', 'Increased', 'Decreased'],
                    selectedValue: _selectedMutraFrequency,
                    onChanged: (value) {
                      setState(() {
                        _selectedMutraFrequency = value;
                      });
                      _updateData();
                    },
                  ),

                  const SizedBox(height: 40),

                  // Mala Pariksha
                  _buildSectionTitle('Mala Pariksha'),
                  const SizedBox(height: 14),
                  _buildHorizontalRadioGroup(
                    options: ['Sam', 'Niram'],
                    selectedValue: _selectedMalaPariksha,
                    onChanged: (value) {
                      setState(() {
                        _selectedMalaPariksha = value;
                      });
                      _updateData();
                    },
                  ),

                  const SizedBox(height: 34),

                  // Jihva Pariksha
                  _buildSectionTitle('Jihva Pariksha'),
                  const SizedBox(height: 16),
                  _buildHorizontalRadioGroup(
                    options: ['Sam', 'Niram'],
                    selectedValue: _selectedJihvaPariksha,
                    onChanged: (value) {
                      setState(() {
                        _selectedJihvaPariksha = value;
                      });
                      _updateData();
                    },
                  ),

                  const SizedBox(height: 60),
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
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Color(primaryColor),
      ),
    );
  }

  Widget _buildRadioGroup({
    required List<String> options,
    required String? selectedValue,
    required Function(String?) onChanged,
    TextEditingController? otherController,
    VoidCallback? onOtherChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: options.map((option) {
        final isSelected = selectedValue?.toLowerCase() == option.toLowerCase();
        final isOther = option.toLowerCase() == 'other';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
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
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                        color: Color(primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isOther && isSelected && otherController != null)
              Container(
                decoration: BoxDecoration(
                  color: Color(0x1aa9a9a9),
                  border: Border.all(color: Color(0xffebebeb)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: otherController,
                  onChanged: (_) => onOtherChanged?.call(),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    letterSpacing: -0.32,
                    color: Color(0xFF333333),
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: 'Specify other factor...',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      letterSpacing: -0.32,
                      color: Color(0xFF939393),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildHorizontalRadioGroup({
    required List<String> options,
    required String? selectedValue,
    required Function(String?) onChanged,
  }) {
    return Row(
      children: options.map((option) {
        final isSelected = selectedValue?.toLowerCase() == option.toLowerCase();

        return Expanded(
          child: Container(
            margin: EdgeInsets.only(left: 1),
            child: InkWell(
              onTap: () => onChanged(option.toLowerCase()),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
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
                            : const Color(0xFFBDBDBD),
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
                  const SizedBox(width: 15),
                  Text(
                    option,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(primaryColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
