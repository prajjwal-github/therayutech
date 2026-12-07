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

class Step5AshtavidhaParikshaP2 extends StatefulWidget {
  const Step5AshtavidhaParikshaP2({super.key});

  @override
  State<Step5AshtavidhaParikshaP2> createState() =>
      _Step5AshtavidhaParikshaP2State();
}

class _Step5AshtavidhaParikshaP2State extends State<Step5AshtavidhaParikshaP2> {
  // Shabda Pariksha
  String? speechPattern;
  String? otherSounds;

  // Sparsha Pariksha
  String? skinTexture;
  String? temperature;

  // Druk Pariksha
  String? scleraColor;
  String? eyeAppearance;
  String? visionComplaints;
  String? visionOtherFactor;

  // Akruti Pariksha
  String? bodyBuild;
  String? gait;
  String? gaitOtherFactor;

  final TextEditingController _visionOtherController = TextEditingController();
  final TextEditingController _gaitOtherController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  void _loadExistingData() {
    final state = context.read<AyurvedicAssessmentBloc>().state;
    if (state is AssessmentLoaded) {
      final data = state.data;
      setState(() {
        speechPattern = data.speechPattern;
        otherSounds = data.otherSounds;
        skinTexture = data.skinTexture;
        temperature = data.temperature;
        scleraColor = data.scleraColor;
        eyeAppearance = data.eyeAppearance;
        visionComplaints = data.visionComplaints;
        visionOtherFactor = data.visionOtherFactor;
        bodyBuild = data.bodyBuild;
        gait = data.gait;
        gaitOtherFactor = data.gaitOtherFactor;
      });

      if (visionOtherFactor != null) {
        _visionOtherController.text = visionOtherFactor!;
      }
      if (gaitOtherFactor != null) {
        _gaitOtherController.text = gaitOtherFactor!;
      }
    }
  }

  @override
  void dispose() {
    _visionOtherController.dispose();
    _gaitOtherController.dispose();
    super.dispose();
  }

  void _updateData() {
    final updatedData = AyurvedicAssessmentData(
      speechPattern: speechPattern,
      otherSounds: otherSounds,
      skinTexture: skinTexture,
      temperature: temperature,
      scleraColor: scleraColor,
      eyeAppearance: eyeAppearance,
      visionComplaints: visionComplaints,
      visionOtherFactor: visionComplaints == 'Other'
          ? _visionOtherController.text
          : null,
      bodyBuild: bodyBuild,
      gait: gait,
      gaitOtherFactor: gait == 'Other' ? _gaitOtherController.text : null,
    );

    context.read<AyurvedicAssessmentBloc>().add(
      UpdateAshtavidhaParikshaP2(updatedData),
    );
  }

  void _onBack() {
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(3));
  }

  void _onNext() {
    _updateData();
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(5));
  }

  @override
  Widget build(BuildContext context) {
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
            currentStep: 5,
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
                  // Header
                  StepHeader(
                    assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                    title: 'Ashtavidha Pariksha - Part 2',
                  ),

                  const SizedBox(height: 24),

                  // Shabda Pariksha
                  _buildSection(
                    title: 'Shabda Pariksha',
                    children: [
                      const SizedBox(height: 20),
                      _buildSubSection(
                        title: 'Speech Pattern',
                        options: [
                          'Normal',
                          'Fast (Vata)',
                          'Slow (Kapha)',
                          'Sharp (Pitta)',
                        ],
                        selectedValue: speechPattern,
                        onChanged: (value) =>
                            setState(() => speechPattern = value),
                      ),
                      const SizedBox(height: 20),
                      _buildSubSection(
                        title: 'Other Sounds',
                        options: ['Present', 'Absent'],
                        selectedValue: otherSounds,
                        onChanged: (value) =>
                            setState(() => otherSounds = value),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Sparsha Pariksha
                  _buildSection(
                    title: 'Sparsha Pariksha',
                    children: [
                      const SizedBox(height: 20),
                      _buildSubSection(
                        title: 'Skin Texture',
                        options: [
                          'Ruksha (Dry, Vata)',
                          'Snigdha (Oily, Kapha)',
                          'Ushna (Warm, Pitta)',
                          'Sheeta (Cold)',
                        ],
                        selectedValue: skinTexture,
                        onChanged: (value) =>
                            setState(() => skinTexture = value),
                      ),
                      const SizedBox(height: 20),
                      _buildSubSection(
                        title: 'Temperature',
                        options: ['Normal', 'Warm', 'Cold'],
                        selectedValue: temperature,
                        onChanged: (value) =>
                            setState(() => temperature = value),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Druk Pariksha
                  _buildSection(
                    title: 'Druk Pariksha',
                    children: [
                      const SizedBox(height: 20),
                      _buildSubSection(
                        title: 'Color of Sclera',
                        options: ['Sweta', 'Peeta', 'Rakta'],
                        selectedValue: scleraColor,
                        onChanged: (value) =>
                            setState(() => scleraColor = value),
                      ),
                      const SizedBox(height: 20),
                      _buildSubSection(
                        title: 'Appearance',
                        options: ['Snigdha', 'Ruksha', 'Sunken', 'Puffy'],
                        selectedValue: eyeAppearance,
                        onChanged: (value) =>
                            setState(() => eyeAppearance = value),
                      ),
                      const SizedBox(height: 20),
                      _buildSubSection(
                        title: 'Vision Complaints',
                        options: ['Normal', 'Blurred', 'Burning', 'Other'],
                        selectedValue: visionComplaints,
                        onChanged: (value) =>
                            setState(() => visionComplaints = value),
                      ),
                      if (visionComplaints == 'Other')
                        Padding(
                          padding: const EdgeInsets.only(top: 8, left: 35),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0x1AA9A9A9),
                              border: Border.all(
                                color: const Color(0xFFEBEBEB),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextField(
                              controller: _visionOtherController,
                              onChanged: (_) => _updateData(),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                                letterSpacing: -0.32,
                                color: Color(0xFF333333),
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                hintText: 'Specify other factor...',
                                hintStyle: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14,
                                  letterSpacing: -0.32,
                                  color: Color(0xFF939393),
                                ),
                                contentPadding: EdgeInsets.all(16),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Akruti Pariksha
                  _buildSection(
                    title: 'Akruti Pariksha',
                    children: [
                      const SizedBox(height: 20),
                      _buildSubSection(
                        title: 'Build',
                        options: [
                          'Krusha (Thin, Vata)',
                          'Madhyama (Medium)',
                          'Sthula (Obese,Kapha)',
                        ],
                        selectedValue: bodyBuild,
                        onChanged: (value) => setState(() => bodyBuild = value),
                      ),
                      const SizedBox(height: 20),
                      _buildSubSection(
                        title: 'Gait',
                        options: [
                          'Normal',
                          'Unsteady (Vata)',
                          'Heavy (Kapha)',
                          'Other',
                        ],
                        selectedValue: gait,
                        onChanged: (value) => setState(() => gait = value),
                      ),
                      if (gait == 'Other')
                        Padding(
                          padding: const EdgeInsets.only(top: 8, left: 35),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0x1AA9A9A9),
                              border: Border.all(
                                color: const Color(0xFFEBEBEB),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextField(
                              controller: _gaitOtherController,
                              onChanged: (_) => _updateData(),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                                letterSpacing: -0.32,
                                color: Color(0xFF333333),
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                hintText: 'Specify other factor...',
                                hintStyle: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14,
                                  letterSpacing: -0.32,
                                  color: Color(0xFF939393),
                                ),
                                contentPadding: EdgeInsets.all(16),
                              ),
                            ),
                          ),
                        ),
                    ],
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

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Color(primaryColor),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildSubSection({
    required String title,
    required List<String> options,
    required String? selectedValue,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 8),
        ...options.map((option) {
          final isSelected =
              selectedValue?.toLowerCase() == option.toLowerCase();

          return InkWell(
            onTap: () {
              onChanged(option.toLowerCase());
              _updateData();
            },
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.only(bottom: 12),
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
                  const SizedBox(width: 15),
                  Expanded(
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
            ),
          );
        }),
      ],
    );
  }
}
