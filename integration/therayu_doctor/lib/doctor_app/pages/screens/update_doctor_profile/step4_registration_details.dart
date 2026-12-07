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
import 'package:therayu_doctor/yoga_app/components/singleselect_form_field_component.dart';

class Step4RegistrationDetails extends StatefulWidget {
  const Step4RegistrationDetails({super.key});

  @override
  State<Step4RegistrationDetails> createState() =>
      _Step4RegistrationDetailsState();
}

class _Step4RegistrationDetailsState extends State<Step4RegistrationDetails> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _registrationNumberController;

  // Councils depend on the doctor's discipline (from Education in step 2):
  // Ayurvedic doctors register with the Indian-medicine councils (CR #19).
  static const List<String> _physioCouncils = [
    'Indian Association of Physiotherapists',
    'State Physiotherapy Council',
  ];
  static const List<String> _ayurvedicCouncils = [
    'Central Council of Indian Medicine (CCIM)',
    'National Commission for Indian System of Medicine (NCISM)',
    'Maharashtra Council of Indian Medicine',
    'Board of Ayurvedic & Unani Systems of Medicine',
    'State Council of Indian Medicine',
  ];
  bool _isAyurvedic = false;
  List<String> get _registrationCouncils =>
      _isAyurvedic ? _ayurvedicCouncils : _physioCouncils;

  String? _selectedRegistrationCouncil;
  late TextEditingController _registrationYearController;

  final labelColor = Color(0xFF6F7482);

  @override
  void initState() {
    super.initState();
    final state = context.read<UpdateDoctorProfileBloc>().state;
    if (state is UpdateDoctorProfileLoaded) {
      final data = state.data;
      final q = (data.qualification ?? '').toLowerCase();
      _isAyurvedic = q.contains('bams') || q.contains('ayurved');
      _registrationNumberController = TextEditingController(
        text: data.registrationNumber,
      );
      _selectedRegistrationCouncil = data.registrationCouncil;
      _registrationYearController = TextEditingController(
        text: data.registrationYear,
      );
    } else {
      _registrationNumberController = TextEditingController();
      _registrationYearController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _registrationNumberController.dispose();
    _registrationYearController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<UpdateDoctorProfileBloc>();
      bloc.add(
        UpdateRegistrationDetails(
          UpdateDoctorProfileData(
            registrationNumber: _registrationNumberController.text,
            registrationCouncil: _selectedRegistrationCouncil,
            registrationYear: _registrationYearController.text,
          ),
        ),
      );
      bloc.add(const GoToStep(4));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      backgroundColor: Colors.white,
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: Column(
            children: [
              // progress steps
              StepIndicator(
                currentStep: 4,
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //title
                      StepHeader(title: 'Registration Details'),
                      const SizedBox(height: 8),
                      const Text(
                        'Optional — you can add these later, before you start '
                        'accepting appointments.',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: Color(0xFF6F7482),
                        ),
                      ),
                      const SizedBox(height: 30),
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
                            lableTextFormFieldComponent(
                              label: "Registration Number",
                              hint: "e.g. 123456",
                              controller: _registrationNumberController,
                              isRequired: false,
                            ),
                            SingleSelectFormField(
                              label: "Registration Council",
                              labelColor: labelColor,
                              options: _registrationCouncils,
                              initialValue: _selectedRegistrationCouncil,
                              hint: "Select Council",
                              border: Border(),
                              isRequired: false,
                              onSelectionChanged: (value) {
                                setState(() {
                                  _selectedRegistrationCouncil = value;
                                });
                              },
                            ),
                            // Registration Year — optional; only validate the
                            // format if the doctor chooses to fill it.
                            lableTextFormFieldComponent(
                              label: "Registration Year",
                              hint: "YYYY",
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null;
                                }
                                if (!RegExp(r'^\d{4}$').hasMatch(value.trim())) {
                                  return 'Enter a valid year (YYYY)';
                                }
                                return null;
                              },
                              keyboardType: TextInputType.number,
                              controller: _registrationYearController,
                            ),
                            const SizedBox(),
                          ],
                        ),
                      ),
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
                  onPressed: () {
                    _onNext();
                  },
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.0,
                ),
              ),
              // Skip this optional step and move on to bank details.
              TextButton(
                onPressed: () =>
                    context.read<UpdateDoctorProfileBloc>().add(const GoToStep(4)),
                child: const Text(
                  'Skip for now',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3FA5B1),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
