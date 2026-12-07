import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/neurological_asssessment/neurological_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/neurological_assessment_data.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class NeurologicalStep1PatientData extends StatefulWidget {
  const NeurologicalStep1PatientData({super.key});

  @override
  State<NeurologicalStep1PatientData> createState() =>
      _NeurologicalStep1PatientDataState();
}

class _NeurologicalStep1PatientDataState
    extends State<NeurologicalStep1PatientData> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _occupationController;
  late TextEditingController _addressController;
  late TextEditingController _opdController;
  late TextEditingController _asmtController;
  late TextEditingController _ipdController;
  late TextEditingController _ptController;
  String? _gender;
  DateTime? _admissionDate;
  DateTime? _assessmentDate;

  @override
  void initState() {
    super.initState();
    final state = context.read<NeurologicalAssessmentBloc>().state;

    if (state is NeurologicalAssessmentLoaded) {
      final data = state.data;
      _nameController = TextEditingController(text: data.fullName ?? '');
      _ageController = TextEditingController(
        text: data.age != null ? data.age.toString() : '',
      );
      _occupationController = TextEditingController(
        text: data.occupation ?? '',
      );
      _addressController = TextEditingController(text: data.address ?? '');
      _opdController = TextEditingController(text: data.opdNumber ?? '');
      _asmtController = TextEditingController(text: data.assessmentNumber ?? '');
      _ipdController = TextEditingController(text: data.ipdNumber ?? '');
      _ptController = TextEditingController(text: data.ptNumber ?? '');
      _gender = data.sex;
      _admissionDate = data.dateOfAdmission;
      _assessmentDate = data.dateOfAssessment;
    } else {
      _nameController = TextEditingController();
      _ageController = TextEditingController();
      _occupationController = TextEditingController();
      _addressController = TextEditingController();
      _opdController = TextEditingController();
      _asmtController = TextEditingController();
      _ipdController = TextEditingController();
      _ptController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _occupationController.dispose();
    _addressController.dispose();
    _opdController.dispose();
    _asmtController.dispose();
    _ipdController.dispose();
    _ptController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<NeurologicalAssessmentBloc>();
      bloc.add(
        UpdatePatientData(
          NeurologicalAssessmentData(
            fullName: _nameController.text,
            age: int.tryParse(_ageController.text),
            sex: _gender,
            occupation: _occupationController.text,
            address: _addressController.text,
            dateOfAdmission: _admissionDate,
            dateOfAssessment: _assessmentDate,
            opdNumber: _opdController.text,
            ipdNumber: _ipdController.text,
            ptNumber: _ptController.text,
            assessmentType: 'Neurological Assessment',
          ),
        ),
      );
      bloc.add(GoToStep(1));
    }
  }

  Future<void> _selectAdmissionDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _admissionDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _admissionDate = picked);
  }

  Future<void> _selectAssessmentDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _assessmentDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _assessmentDate = picked);
  }

  String _formatDate(DateTime? d) {
    if (d == null) return '';
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NeurologicalAssessmentBloc,
        NeurologicalAssessmentState>(
      // The patient identity is pre-filled asynchronously after this form is
      // built — sync the controllers (and lock state) when it arrives.
      listenWhen: (prev, curr) => curr is NeurologicalAssessmentLoaded,
      listener: (context, state) {
        if (state is! NeurologicalAssessmentLoaded) return;
        final d = state.data;
        final ageStr = d.age?.toString() ?? '';
        if ((d.fullName ?? '') != _nameController.text ||
            ageStr != _ageController.text ||
            d.sex != _gender) {
          setState(() {
            if ((d.fullName ?? '').isNotEmpty) _nameController.text = d.fullName!;
            if (ageStr.isNotEmpty) _ageController.text = ageStr;
            if (d.sex != null) _gender = d.sex;
          });
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            StepIndicator(
              currentStep: 1,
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
                      assetPath: AyurvedicAssessment.patientDataIcon,
                      title: 'Patient Data',
                    ),
                    const SizedBox(height: 28),

                    // Full Name (locked when auto-filled from patient record)
                    LabeledTextField(
                      label: 'Full Name',
                      controller: _nameController,
                      enabled: _nameController.text.trim().isEmpty,
                      hint: "Enter patient's full name",
                      prefixIcon: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        child: SvgPicture.asset(
                          AyurvedicAssessment.patientNameIcon,
                          width: 13,
                          height: 15,
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 20),

                    // Age and Sex
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Age
                        SizedBox(
                          width: 80,
                          child: LabeledTextField(
                            label: "Age",
                            controller: _ageController,
                            enabled: _ageController.text.trim().isEmpty,
                            hint: "Years",
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.isEmpty) return "Required";
                              final n = int.tryParse(v);
                              if (n == null || n < 0) return "Invalid";
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 24),

                        // Sex (locked when auto-filled from patient record)
                        Expanded(
                          child: IgnorePointer(
                            ignoring: _gender != null && _gender!.isNotEmpty,
                            child: SexSelector(
                            value: _gender,
                            onChanged: (val) => setState(() => _gender = val),
                            title: "Sex",
                            labelColor: const Color(primaryColor),
                            selectedColor: const Color(secondaryColor),
                          ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Occupation
                    LabeledTextField(
                      label: "Occupation",
                      controller: _occupationController,
                      hint: "Enter Occupation",
                      prefixIcon: const Icon(
                        Icons.work_outline,
                        color: Color(0xFF939393),
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Address
                    LabeledTextField(
                      label: "Address",
                      controller: _addressController,
                      hint: "Enter full address",
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        color: Color(0xFF939393),
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Date of Admission
                    GestureDetector(
                      onTap: _selectAdmissionDate,
                      child: AbsorbPointer(
                        child: LabeledTextField(
                          label: "Date of Admission",
                          controller: TextEditingController(
                            text: _formatDate(_admissionDate),
                          ),
                          hint: "Select date",
                          prefixIcon: const Icon(
                            Icons.calendar_today,
                            color: Color(0xFF939393),
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Date of Assessment
                    GestureDetector(
                      onTap: _selectAssessmentDate,
                      child: AbsorbPointer(
                        child: LabeledTextField(
                          label: "Date of Assessment",
                          controller: TextEditingController(
                            text: _formatDate(_assessmentDate),
                          ),
                          hint: "Select date",
                          prefixIcon: const Icon(
                            Icons.calendar_today,
                            color: Color(0xFF939393),
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Registration Numbers block
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE9ECEF)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.tag,
                                size: 20,
                                color: Color(secondaryColor),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "Registration Numbers:",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(primaryColor),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // CR6: auto-generated assessment number (read-only).
                          if (_asmtController.text.isNotEmpty) ...[
                            LabeledTextField(
                              label: "Assessment No.",
                              controller: _asmtController,
                              enabled: false,
                            ),
                            const SizedBox(height: 16),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: LabeledTextField(
                                  label: "OPD No.",
                                  controller: _opdController,
                                  hint: "OPD",
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: LabeledTextField(
                                  label: "IPD No.",
                                  controller: _ipdController,
                                  hint: "IPD",
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: LabeledTextField(
                                  label: "PT No.",
                                  controller: _ptController,
                                  hint: "PT",
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            AssessmentNavigation(onNextPressed: _onNext),
          ],
        ),
      ),
    );
  }
}
