import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/medical_assessment/ayurvedic_assessment/ayurvedic_assessment_state.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/navigation_buttons.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/ayurvedic_assessment_data.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class Step1PatientData extends StatefulWidget {
  const Step1PatientData({super.key});

  @override
  State<Step1PatientData> createState() => _Step1PatientDataState();
}

class _Step1PatientDataState extends State<Step1PatientData> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _medicationsController;
  String? _gender;
  String? _consultationMode = 'Offline';
  DateTime? _consultationDate;
  TimeOfDay? _consultationTime;
  bool _identityLocked = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AyurvedicAssessmentBloc>().state;

    if (state is AssessmentLoaded) {
      final data = state.data;
      _nameController = TextEditingController(text: data.fullName ?? '');
      _ageController = TextEditingController(
        text: data.age != null ? data.age.toString() : '',
      );
      _medicationsController = TextEditingController(
        text: data.currentMedications ?? '',
      );
      _gender = data.sex;
      _consultationMode = data.consultationMode ?? 'Offline';
      _consultationDate = data.consultationDate;
      _consultationTime = data.consultationTime;
      // Identity auto-filled from the patient record → lock it.
      _identityLocked = (data.fullName ?? '').trim().isNotEmpty;
    } else {
      _nameController = TextEditingController();
      _ageController = TextEditingController();
      _medicationsController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _medicationsController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<AyurvedicAssessmentBloc>();
      bloc.add(
        UpdatePatientData(
          AyurvedicAssessmentData(
            fullName: _nameController.text,
            age: int.tryParse(_ageController.text),
            sex: _gender,
            consultationDate: _consultationDate,
            consultationTime: _consultationTime,
            consultationMode: _consultationMode,
            currentMedications: _medicationsController.text,
          ),
        ),
      );
      bloc.add(GoToStep(1));
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _consultationDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _consultationDate = picked);
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _consultationTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _consultationTime = picked);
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
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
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
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            const Divider(height: 1, color: Color(0xFFD8D8D8)),
            // progress steps
            StepIndicator(
              currentStep: 1,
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
                    // patient data header
                    StepHeader(
                      assetPath: AyurvedicAssessment.patientDataIcon,
                      title: "Patient Data",
                    ),

                    const SizedBox(height: 24),

                    // full Name
                    const Text(
                      "Full Name",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      enabled: !_identityLocked,
                      onChanged: (value) =>
                          setState(() {}), // trigger rebuild for validation
                      decoration: InputDecoration(
                        hintText: "Enter patient's full name",
                        hintStyle: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          color: const Color(0xFF939393),
                          letterSpacing: -0.32,
                        ),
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
                        filled: true,
                        fillColor: const Color(0x1AA9A9A9),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: const Color(0xFFEBEBEB),
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: const Color(0xFFEBEBEB),
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: const Color(0xFFEBEBEB),
                            width: 1,
                          ),
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 20),

                    // age and sex row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // age section
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Age",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                                color: Color(primaryColor),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: 80,
                              height: 50,
                              child: TextFormField(
                                controller: _ageController,
                                enabled: !_identityLocked,
                                keyboardType: TextInputType.number,
                                onChanged: (value) => setState(
                                  () {},
                                ), // trigger rebuild for validation
                                decoration: InputDecoration(
                                  hintText: "Years",
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 12,
                                  ),
                                  filled: true,
                                  fillColor: const Color(0x1AA9A9A9),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 12,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: const Color(0xFFEBEBEB),
                                      width: 1,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: const Color(0xFFEBEBEB),
                                      width: 1,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: const Color(0xFFEBEBEB),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return "Required";
                                  }
                                  final n = int.tryParse(v);
                                  if (n == null || n < 0) return "Invalid";
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 24),
                        // sex section
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Sex",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                  color: Color(primaryColor),
                                ),
                              ),
                              const SizedBox(height: 22),
                              // radio buttons
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  // male
                                  GestureDetector(
                                    onTap: _identityLocked
                                        ? null
                                        : () =>
                                            setState(() => _gender = 'Male'),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: _gender == 'Male'
                                                  ? const Color(secondaryColor)
                                                  : Colors.grey.shade400,
                                              width: 1,
                                            ),
                                          ),
                                          child: _gender == 'Male'
                                              ? Center(
                                                  child: Container(
                                                    width: 12,
                                                    height: 12,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient: LinearGradient(
                                                        colors: [
                                                          Color(secondaryColor),
                                                          Color(0xff55C3D0),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          "Male",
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
                                  const SizedBox(width: 24),
                                  // female
                                  GestureDetector(
                                    onTap: _identityLocked
                                        ? null
                                        : () =>
                                            setState(() => _gender = 'Female'),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: _gender == 'Female'
                                                  ? const Color(secondaryColor)
                                                  : Colors.grey.shade400,
                                              width: 1,
                                            ),
                                          ),
                                          child: _gender == 'Female'
                                              ? Center(
                                                  child: Container(
                                                    width: 12,
                                                    height: 12,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient: LinearGradient(
                                                        colors: [
                                                          Color(secondaryColor),
                                                          Color(0xff55C3D0),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          "Female",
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
                                  const SizedBox(width: 24),
                                  // other
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _gender = 'Other'),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: _gender == 'Other'
                                                  ? const Color(secondaryColor)
                                                  : Colors.grey.shade400,
                                              width: 1,
                                            ),
                                          ),
                                          child: _gender == 'Other'
                                              ? Center(
                                                  child: Container(
                                                    width: 12,
                                                    height: 12,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient: LinearGradient(
                                                        colors: [
                                                          Color(secondaryColor),
                                                          Color(0xff55C3D0),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          "Other",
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
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // date of Consultation
                    const Text(
                      "Date of Consultation",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _selectDate,
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: TextEditingController(
                            text: _consultationDate == null
                                ? ''
                                : "${_consultationDate!.year}-${_consultationDate!.month.toString().padLeft(2, '0')}-${_consultationDate!.day.toString().padLeft(2, '0')}",
                          ),
                          decoration: InputDecoration(
                            hintText: "Select date",
                            hintStyle: TextStyle(color: Colors.grey.shade500),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(
                                top: 16.45,
                                left: 15,
                                bottom: 18.44,
                                right: 24,
                              ),
                              child: SvgPicture.asset(
                                AyurvedicAssessment.selectDateIcon,
                                width: 16,
                                height: 15.11,
                              ),
                            ),
                            filled: true,
                            fillColor: const Color(0x1AA9A9A9),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: const Color(0xFFEBEBEB),
                                width: 1,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: const Color(0xFFEBEBEB),
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: const Color(0xFFEBEBEB),
                                width: 1,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              _consultationDate == null ? "Required" : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // time of consultation
                    const Text(
                      "Time of Consultation",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _selectTime,
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: TextEditingController(
                            text: _consultationTime == null
                                ? ''
                                : _consultationTime!.format(context),
                          ),
                          decoration: InputDecoration(
                            hintText: "Select time",
                            hintStyle: TextStyle(color: Colors.grey.shade500),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(
                                top: 16.45,
                                left: 15,
                                bottom: 18.44,
                                right: 24,
                              ),
                              child: SvgPicture.asset(
                                AyurvedicAssessment.selectTimeIcon,
                                width: 17,
                                height: 16.66,
                              ),
                            ),
                            filled: true,
                            fillColor: const Color(0x1AA9A9A9),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: const Color(0xFFEBEBEB),
                                width: 1,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: const Color(0xFFEBEBEB),
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: const Color(0xFFEBEBEB),
                                width: 1,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              _consultationTime == null ? "Required" : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // consultation mode
                    const Text(
                      "Consultation Mode",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: ['Offline', 'Online'].map((mode) {
                        bool isSelected = _consultationMode == mode;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _consultationMode = mode),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? Color(secondaryColor)
                                          : Colors.grey.shade400,
                                      width: 1,
                                    ),
                                  ),
                                  child: isSelected
                                      ? Center(
                                          child: Container(
                                            width: 12,
                                            height: 12,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: LinearGradient(
                                                colors: [
                                                  Color(secondaryColor),
                                                  Color(0xff55C3D0),
                                                ],
                                              ),
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  mode,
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
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // current medications
                    const Text(
                      "Current Medications",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _medicationsController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText:
                            "List all medications, dosages, and frequency...",
                        hintStyle: TextStyle(color: Colors.grey.shade500),
                        filled: true,
                        fillColor: const Color(0x1AA9A9A9),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: const Color(0xFFEBEBEB),
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: const Color(0xFFEBEBEB),
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: const Color(0xFFEBEBEB),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // navigation buttons
            AssessmentNavigation(onNextPressed: _onNext),
          ],
        ),
      ),
    );
  }
}
