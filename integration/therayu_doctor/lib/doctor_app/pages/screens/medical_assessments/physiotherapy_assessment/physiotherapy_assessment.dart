import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/physiotherapy_assessment/physiotherapy_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/physiotherapy_assessment/physiotherapy_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/clinical_assessment/clinical_assessment.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/community_assessment/community_assessment.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/medical_assessments/physiotherapy_assessment/neurological_assessment/neurological_assessment.dart';
import 'package:therayu_doctor/utils/colors.dart';

class PhysiotherapyAssessment extends StatefulWidget {
  final int appointmentId;
  final int patientId;

  /// Assessment already chosen in the picker: "Clinical" / "Neurological" /
  /// "Community". The page opens straight into it.
  final String subType;

  const PhysiotherapyAssessment(
      {super.key,
      this.appointmentId = 0,
      this.patientId = 0,
      this.subType = 'Clinical'});

  @override
  State<PhysiotherapyAssessment> createState() =>
      _PhysiotherapyAssessmentState();
}

class _PhysiotherapyAssessmentState extends State<PhysiotherapyAssessment> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PhysiotherapyAssessmentBloc(initialType: widget.subType),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFFACACAC)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title:
              BlocBuilder<
                PhysiotherapyAssessmentBloc,
                PhysioAssessmentTypeState
              >(
                builder: (context, state) {
                  String titleText = "";
                  switch (state.assessmentType) {
                    case "Community":
                      titleText = "Community Assessment";
                      break;
                    case "Clinical":
                      titleText = "Clinical Assessment";
                      break;
                    case "Neurological":
                      titleText = "Neurological Assessment";
                      break;
                  }
                  return Text(
                    titleText,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(primaryColor),
                      letterSpacing: -0.32,
                    ),
                  );
                },
              ),
          centerTitle: false,
        ),
        body: Container(
          color: Colors.white,
          width: double.maxFinite,
          child: Column(
            children: [
              const Divider(height: 1, color: Color(0xFFD8D8D8)),
              // The assessment type is chosen in the picker before opening this
              // page, so the in-page type switcher was removed — the doctor no
              // longer has to toggle modes here.
              const SizedBox(height: 12),
              // Assessment form
              Expanded(
                child:
                    BlocBuilder<
                      PhysiotherapyAssessmentBloc,
                      PhysioAssessmentTypeState
                    >(
                      builder: (context, state) {
                        return Stack(
                          children: [
                            Visibility(
                              visible: state.assessmentType == "Community",
                              maintainState: true,
                              child: CommunityAssessmentsScreen(appointmentId: widget.appointmentId, patientId: widget.patientId),
                            ),
                            Visibility(
                              visible: state.assessmentType == "Clinical",
                              maintainState: true,
                              child: ClinicalAssessmentsScreen(appointmentId: widget.appointmentId, patientId: widget.patientId),
                            ),
                            Visibility(
                              visible: state.assessmentType == "Neurological",
                              maintainState: true,
                              child: NeurologicalAssessmentsScreen(appointmentId: widget.appointmentId, patientId: widget.patientId),
                            ),
                          ],
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomAssessmentDropdown extends StatelessWidget {
  final String selectedValue;
  final bool isExpanded;
  final VoidCallback onTap;
  final ValueChanged<String> onSelected;

  const CustomAssessmentDropdown({
    super.key,
    required this.selectedValue,
    required this.isExpanded,
    required this.onTap,
    required this.onSelected,
  });

  String _getDisplayText(String value) {
    switch (value) {
      case "Community":
        return "Community Assessment";
      case "Clinical":
        return "Clinical Assessment";
      case "Neurological":
        return "Neurological Assessment";
      default:
        return value;
    }
  }

  // Get list of unselected options
  List<Map<String, String>> _getUnselectedOptions() {
    const allOptions = [
      {"value": "Clinical", "label": "Clinical Assessment"},
      {"value": "Neurological", "label": "Neurological Assessment"},
      {"value": "Community", "label": "Community Assessment"},
    ];

    return allOptions
        .where((option) => option["value"] != selectedValue)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final unselectedOptions = _getUnselectedOptions();

    return Column(
      children: [
        // Main dropdown button
        GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(color: Colors.white),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _getDisplayText(selectedValue),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: Color(primaryColor),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: const Color(0xFF666666),
                  size: 24,
                ),
              ],
            ),
          ),
        ),

        // Dropdown options - only show unselected options
        if (isExpanded && unselectedOptions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 50),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E5E5)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: unselectedOptions.map((option) {
                final isLast =
                    unselectedOptions.indexOf(option) ==
                    unselectedOptions.length - 1;
                return Column(
                  children: [
                    _buildDropdownItem(
                      option["value"]!,
                      option["label"]!,
                      false, // All options shown here are unselected
                    ),
                    if (!isLast) // Don't add divider after last item
                      const Divider(height: 1, color: Color(0xFFF0F0F0)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDropdownItem(String value, String label, bool isSelected) {
    return GestureDetector(
      onTap: () => onSelected(value),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                            colors: [Color(secondaryColor), Color(0xff55C3D0)],
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: Color(primaryColor),
                  letterSpacing: -0.32,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
