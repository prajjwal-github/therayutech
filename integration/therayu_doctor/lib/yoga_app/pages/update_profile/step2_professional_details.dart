import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_bloc.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_event.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_state.dart';
import 'package:therayu_doctor/yoga_app/models/yoga_profile_data.dart';
import 'package:therayu_doctor/yoga_app/components/multiselect_form_field_component.dart';

class Step2ProfessionalDetails extends StatefulWidget {
  const Step2ProfessionalDetails({super.key});

  @override
  State<Step2ProfessionalDetails> createState() =>
      _Step2ProfessionalDetailsState();
}

class _Step2ProfessionalDetailsState extends State<Step2ProfessionalDetails> {
  final _formKey = GlobalKey<FormState>();

  final List<String> _specialisations = [
    'Hatha',
    'Ashtanga',
    'Vinyasa',
    'Iyengar',
    'Kundalini',
    'Yin',
    'Prenatal',
    'Other',
    'No specialisation',
  ];
  List<String> _selectedSpecialisations = [];
  final List<String> _languages = ['Marathi', 'English', 'Hindi'];
  List<String> _selectedLanguages = [];
  late TextEditingController _aboutController;
  InstructorCategory? _selectedCategory;

  final labelColor = Color(0xFF6F7482);

  @override
  void initState() {
    super.initState();
    final state = context.read<YogaProfileBloc>().state;
    if (state is YogaProfileLoaded) {
      final data = state.data;
      _selectedSpecialisations = data.speciality ?? [];
      _aboutController = TextEditingController(text: data.aboutMe ?? '');
      _selectedLanguages = data.languagesSpoken ?? [];
      _selectedCategory = data.category;
    } else {
      _aboutController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _aboutController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<YogaProfileBloc>();
      bloc.add(
        UpdateProfessionalDetails(
          YogaProfileData(
            speciality: _selectedSpecialisations,
            aboutMe: _aboutController.text,
            languagesSpoken: _selectedLanguages,
            category: _selectedCategory,
          ),
        ),
      );
      bloc.add(const GoToStep(2));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, scrolledUnderElevation: 0),
      backgroundColor: Colors.white,
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: Column(
            children: [
              // progress steps
              StepIndicator(
                currentStep: 2,
                totalSteps: 3,
                onStepTapped: (stepIndex) {
                  context.read<YogaProfileBloc>().add(GoToStep(stepIndex));
                },
              ),
              // body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //title
                      StepHeader(title: 'Professional Details'),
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
                            // Speciality
                            MultiSelectFormField(
                              label: "Yoga Specialisations",
                              labelColor: labelColor,
                              labelFontWeight: FontWeight.w400,
                              options: _specialisations,
                              initialValue: _selectedSpecialisations,
                              hint: "Select applicable specialisation",
                              border: Border(),
                              onSelectionChanged: (newSelection) =>
                                  setState(() {
                                    _selectedSpecialisations = newSelection;
                                  }),
                              isRequired: true,
                            ),
                            // About Me
                            lableTextFormFieldComponent(
                              label: "About me",
                              hint: "Short paragraph",
                              controller: _aboutController,
                              maxLines: 5,
                              maxLength: 500,
                              keyboardType: TextInputType.multiline,
                              isRequired: true,
                            ),
                            // Languages
                            MultiSelectFormField(
                              label: "Languages Spoken",
                              labelColor: labelColor,
                              labelFontWeight: FontWeight.w400,
                              options: _languages,
                              hint: "Select applicable languages",
                              border: Border(),
                              initialValue: _selectedLanguages,
                              onSaved: (newValue) {},
                              onSelectionChanged: (newSelection) =>
                                  setState(() {
                                    _selectedLanguages = newSelection;
                                  }),
                              isRequired: true,
                            ),
                            // Category
                            DropdownButtonFormField<InstructorCategory>(
                              initialValue: _selectedCategory,
                              decoration: InputDecoration(
                                labelText: 'Category',
                                labelStyle: TextStyle(
                                  color: labelColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                                hintText: 'Select category',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                              ),
                              items: InstructorCategory.values.map((category) {
                                return DropdownMenuItem<InstructorCategory>(
                                  value: category,
                                  child: Text(
                                    category.name.replaceAll('_', ' '),
                                  ),
                                );
                              }).toList(),
                              onChanged: (InstructorCategory? newValue) {
                                setState(() {
                                  _selectedCategory = newValue;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Please select a category';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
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
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
