import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_state.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/yoga_app/components/multiselect_form_field_component.dart';
import 'package:therayu_doctor/yoga_app/components/singleselect_form_field_component.dart';

class Step2ProfessionalDetails extends StatefulWidget {
  const Step2ProfessionalDetails({super.key});

  @override
  State<Step2ProfessionalDetails> createState() =>
      _Step2ProfessionalDetailsState();
}

class _Step2ProfessionalDetailsState extends State<Step2ProfessionalDetails> {
  final _formKey = GlobalKey<FormState>();

  // Education → discipline → specialities. Choosing an Ayurvedic vs Physio
  // qualification filters which specialities are offered (client CR #11/#12).
  static const List<String> _physioQualifications = [
    'Bachelor of Physiotherapy (BPTh)',
    'Master of Physiotherapy (MPTh)',
    'PhD (Physiotherapy)',
  ];
  static const List<String> _ayurvedicQualifications = [
    'BAMS',
    'BAMS - MD',
    'MS (Ayurveda)',
  ];
  static const List<String> _physioSpecialities = [
    'Orthopaedic Physiotherapist',
    'Neuro Physiotherapist',
    'Sports Physiotherapist',
    'Ortho Manual Therapist',
    'Community Physiotherapist',
    "Women's Health Physiotherapist",
    'Paediatric Physiotherapist',
    'Cardiopulmonary Physiotherapist',
    'Oncology Physiotherapist',
  ];
  static const List<String> _ayurvedicSpecialities = [
    'Kayachikitsa (General Medicine)',
    'Panchakarma',
    'Kaumarbhritya (Paediatrics)',
    'Prasuti Tantra & Stri Roga (Gynaecology)',
    'Shalya Tantra (Surgery)',
    'Shalakya Tantra (ENT & Ophthalmology)',
    'Swasthavritta (Preventive Medicine)',
  ];

  List<String> get _qualification =>
      [..._physioQualifications, ..._ayurvedicQualifications];
  bool get _isAyurvedic => _ayurvedicQualifications.contains(_selectedEducation);
  List<String> get _specialities => _selectedEducation == null
      ? const []
      : (_isAyurvedic ? _ayurvedicSpecialities : _physioSpecialities);

  List<String> _selectedSpecialities = [];
  late TextEditingController _experienceController;
  late TextEditingController _collegeController;
  String? _selectedEducation;

  final labelColor = Color(0xFF6F7482);

  @override
  void initState() {
    super.initState();
    final state = context.read<UpdateDoctorProfileBloc>().state;
    if (state is UpdateDoctorProfileLoaded) {
      final data = state.data;
      _selectedSpecialities = data.speciality?.split(",") ?? [];
      _experienceController = TextEditingController(text: data.experience ?? "");
      _collegeController = TextEditingController(text: data.college ?? "");
      _selectedEducation = data.qualification;
    } else {
      _experienceController = TextEditingController();
      _collegeController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _experienceController.dispose();
    _collegeController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<UpdateDoctorProfileBloc>();
      bloc.add(
        UpdateProfessionalDetails(
          UpdateDoctorProfileData(
            speciality: _selectedSpecialities.join(","),
            experience: _experienceController.text.trim(),
            qualification: _selectedEducation,
            college: _collegeController.text.trim(),
          ),
        ),
      );
      bloc.add(const GoToStep(2));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
      backgroundColor: Colors.white,
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: Column(
            children: [
              // progress steps
              StepIndicator(
                currentStep: 2,
                totalSteps: 5,
                onStepTapped: (stepIndex) {
                  context.read<UpdateDoctorProfileBloc>().add(
                    GoToStep(stepIndex),
                  );
                },
              ),
              // body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //title
                      StepHeader(title: 'Professional Information'),
                      const SizedBox(height: 46),
                      //body
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 11),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x170A3547),
                              offset: Offset(-3, 0),
                              blurRadius: 18,
                            ),
                            BoxShadow(
                              color: Color(0x170A3547),
                              offset: Offset(3, 4),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                        child: Column(
                          spacing: 20,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(),
                            // Education Qualification (chosen first — drives the
                            // speciality options below).
                            SingleSelectFormField(
                              label: "Education Qualification",
                              labelColor: labelColor,
                              labelFontWeight: FontWeight.w400,
                              options: _qualification,
                              initialValue: _selectedEducation,
                              hint: "Select qualification",
                              border: Border(),
                              isRequired: true,
                              onSelectionChanged: (value) {
                                setState(() {
                                  _selectedEducation = value;
                                  // Clear specialities that don't belong to the
                                  // new discipline.
                                  _selectedSpecialities = _selectedSpecialities
                                      .where((s) => _specialities.contains(s))
                                      .toList();
                                });
                              },
                            ),

                            // Speciality — filtered by the chosen education.
                            MultiSelectFormField(
                              key: ValueKey('spec-${_selectedEducation ?? ''}'),
                              label: "Speciality",
                              labelColor: labelColor,
                              labelFontWeight: FontWeight.w400,
                              options: _specialities,
                              initialValue: _selectedSpecialities,
                              hint: _selectedEducation == null
                                  ? "Select education first"
                                  : "Select applicable speciality (optional)",
                              border: Border(),
                              // CR16: speciality is optional at registration.
                              isRequired: false,
                              onSelectionChanged: (newSelection) =>
                                  setState(() {
                                    _selectedSpecialities = newSelection;
                                  }),
                            ),

                            // College / University
                            lableTextFormFieldComponent(
                              label: "College / University",
                              hint: "e.g. KLE University",
                              controller: _collegeController,
                              isRequired: true,
                            ),

                            // Years of Experience
                            lableTextFormFieldComponent(
                              label: "Years of Experience",
                              hint: "e.g. 5",
                              controller: _experienceController,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Required';
                                }
                                final n = int.tryParse(value.trim());
                                if (n == null || n < 0) {
                                  return 'Enter a valid number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomButton(
                  text: 'Save and next',
                  height: 36,
                  width: 304,
                  onPressed: _onNext,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.0,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
