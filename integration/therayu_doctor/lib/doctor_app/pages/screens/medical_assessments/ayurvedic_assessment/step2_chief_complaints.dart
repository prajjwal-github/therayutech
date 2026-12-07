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

class Step2ChiefComplaints extends StatefulWidget {
  const Step2ChiefComplaints({super.key});

  @override
  State<Step2ChiefComplaints> createState() => _Step2ChiefComplaintsState();
}

class _Step2ChiefComplaintsState extends State<Step2ChiefComplaints> {
  String? _commonComplaint;
  List<String> _otherComplaints = [];
  String? _duration;
  String? _severity = 'Mild';

  bool _isCommonComplaintsExpanded = false;
  bool _isOtherComplaintsExpanded = false;
  bool _isInitialized = false;

  final List<String> _commonComplaintOptions = [
    'Abdominal pain',
    'Acidity/Heartburn',
    'Fatigue/Weakness',
    'Joint pain',
    'Headache',
    'Sleep disturbance',
    'Constipation',
    'Diarrhoea',
  ];

  final List<String> _otherComplaintOptions = [
    'Abdominal pain',
    'Acidity/Heartburn',
    'Fatigue/Weakness',
    'Joint pain',
    'Headache',
    'Sleep disturbance',
    'Constipation',
    'Diarrhoea',
  ];

  final List<String> _durationOptions = [
    '< Less than a month',
    '1 month',
    '3 months',
    '6 months',
    '1 year',
    'More than 1 year',
  ];

  void _initializeFromBloc(AyurvedicAssessmentData data) {
    if (!_isInitialized) {
      _commonComplaint = data.commonComplaint;
      _otherComplaints = List<String>.from(data.otherComplaints ?? []);
      _duration = data.chiefComplaintDuration;
      _severity = data.chiefComplaintSeverity ?? 'Mild';
      _isInitialized = true;
    }
  }

  void _onBack() {
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(0));
  }

  void _onNext() {
    final complaintsData = AyurvedicAssessmentData(
      commonComplaint: _commonComplaint,
      otherComplaints: _otherComplaints,
      chiefComplaintDuration: _duration,
      chiefComplaintSeverity: _severity,
    );

    context.read<AyurvedicAssessmentBloc>().add(
      UpdateChiefComplaints(complaintsData),
    );
    context.read<AyurvedicAssessmentBloc>().add(GoToStep(2));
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
                // progress Steps
                StepIndicator(
                  currentStep: 2,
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
                        // header
                        StepHeader(
                          assetPath: AyurvedicAssessment.chiefComplaintsIcon,
                          title: 'Chief Complaints',
                        ),
                        const SizedBox(height: 24),

                        // common complaints
                        const Text(
                          "Common Complaints",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            color: Color(primaryColor),
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => setState(
                            () => _isCommonComplaintsExpanded =
                                !_isCommonComplaintsExpanded,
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
                                    _commonComplaint ?? "Select one that apply",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14,
                                      letterSpacing: -0.32,
                                      color: _commonComplaint != null
                                          ? const Color(0xFF333333)
                                          : const Color(0xFF939393),
                                    ),
                                  ),
                                ),
                                Icon(
                                  _isCommonComplaintsExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: const Color(0xFF666666),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (_isCommonComplaintsExpanded) ...[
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
                                children: _commonComplaintOptions.map((
                                  complaint,
                                ) {
                                  bool isSelected =
                                      _commonComplaint == complaint;
                                  return GestureDetector(
                                    onTap: () => setState(() {
                                      _commonComplaint = isSelected
                                          ? null
                                          : complaint;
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
                                              shape: BoxShape.circle,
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
                                                ? Center(
                                                    child: Container(
                                                      width: 12,
                                                      height: 12,
                                                      decoration:
                                                          const BoxDecoration(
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
                                                            shape:
                                                                BoxShape.circle,
                                                          ),
                                                    ),
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              complaint,
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 14,
                                                color: const Color(
                                                  primaryColor,
                                                ),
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

                        // other complaints
                        const Text(
                          "Other Complaints",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            color: Color(primaryColor),
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => setState(
                            () => _isOtherComplaintsExpanded =
                                !_isOtherComplaintsExpanded,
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
                                    _otherComplaints.isEmpty
                                        ? "Select all that apply"
                                        : "${_otherComplaints.length} selected",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14,
                                      letterSpacing: -0.32,
                                      color: _otherComplaints.isEmpty
                                          ? const Color(0xFF939393)
                                          : const Color(0xFF333333),
                                    ),
                                  ),
                                ),
                                Icon(
                                  _isOtherComplaintsExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: const Color(0xFF666666),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (_isOtherComplaintsExpanded) ...[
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
                              children: _otherComplaintOptions.map((complaint) {
                                bool isSelected = _otherComplaints.contains(
                                  complaint,
                                );
                                return GestureDetector(
                                  onTap: () => setState(() {
                                    if (isSelected) {
                                      _otherComplaints.remove(complaint);
                                    } else {
                                      _otherComplaints.add(complaint);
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
                                            complaint,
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

                        // duration of chief complaint
                        const Text(
                          "Duration of Chief Complaint",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            color: Color(primaryColor),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Column(
                          children: _durationOptions.map((duration) {
                            bool isSelected = _duration == duration;
                            return GestureDetector(
                              onTap: () => setState(() => _duration = duration),
                              child: Container(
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
                                    Text(
                                      duration,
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
                        ),

                        const SizedBox(height: 20),

                        // severity assessment
                        const Text(
                          "Severity Assessment",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            color: Color(primaryColor),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: ['Mild', 'Severe'].map((severity) {
                            bool isSelected = _severity == severity;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _severity = severity),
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
                                    const SizedBox(width: 10),
                                    Text(
                                      severity,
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
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),

                // navigation buttons
                AssessmentNavigation(
                  onBackPressed: _onBack,
                  onNextPressed: _onNext,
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
}
