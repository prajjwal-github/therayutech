import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:image_picker/image_picker.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_bloc.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_event.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_state.dart';
import 'package:therayu_doctor/yoga_app/models/yoga_profile_data.dart';

class Step1PersonalDetails extends StatefulWidget {
  const Step1PersonalDetails({super.key});

  @override
  State<Step1PersonalDetails> createState() => _Step1PersonalDetailsState();
}

class _Step1PersonalDetailsState extends State<Step1PersonalDetails> {
  final _formKey = GlobalKey<FormState>();
  File? _selectedImage;

  late TextEditingController _firstNameController;
  late TextEditingController _middleNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _dobController;
  late TextEditingController _emailController;
  String? _gender;
  DateTime? _dateOfBirth;

  @override
  void initState() {
    super.initState();
    final state = context.read<YogaProfileBloc>().state;
    if (state is YogaProfileLoaded) {
      YogaProfileData data = state.data;
      _firstNameController = TextEditingController(text: data.firstName);
      _middleNameController = TextEditingController(text: data.middleName);
      _lastNameController = TextEditingController(text: data.lastName);
      _dobController = TextEditingController(
        text: data.dob != null
            ? '${data.dob?.day}/${data.dob?.month}/${data.dob?.year}'
            : "",
      );
      _emailController = TextEditingController(text: data.email);
      _gender = data.gender;
      _dateOfBirth = data.dob;
      _selectedImage = data.profilePic;
    } else {
      _firstNameController = TextEditingController();
      _middleNameController = TextEditingController();
      _lastNameController = TextEditingController();
      _dobController = TextEditingController();
      _emailController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _dobController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Select Image")));
      return;
    }
    // Then validate form
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<YogaProfileBloc>();
      bloc.add(
        UpdatePersonalDetails(
          YogaProfileData(
            profilePic: _selectedImage,
            firstName: _firstNameController.text.trim(),
            middleName: _middleNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            email: _emailController.text.trim(),
            gender: _gender,
            dob: _dateOfBirth,
          ),
        ),
      );
      bloc.add(const GoToStep(1));
    }
  }

  Future<File?> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
    } catch (e) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Couldn't pick image. Please try again."),
        ),
      );
    }

    return null;
  }

  Widget lableRadioButton({required String label}) {
    return Row(
      children: [
        SizedBox(
          height: 24,
          width: 24,
          child: Radio<String>(
            value: label,
            fillColor: WidgetStateColor.resolveWith((Set<WidgetState> states) {
              if (states.contains(WidgetState.selected)) {
                return const Color(0xFF6BBBCD); // Active/selected color
              }
              return const Color.fromRGBO(
                63,
                165,
                177,
                0.49,
              ); // Unselected color
            }),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
      ],
    );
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
              StepIndicator(
                currentStep: 1,
                totalSteps: 4,
                onStepTapped: (stepIndex) {
                  context.read<YogaProfileBloc>().add(GoToStep(stepIndex));
                },
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      const StepHeader(title: 'Personal Information'),
                      const SizedBox(height: 20),
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              backgroundColor: const Color(0xFFD9D9D9),
                              radius: 60,
                              backgroundImage: _selectedImage != null
                                  ? FileImage(_selectedImage!)
                                  : null,
                              child: _selectedImage == null
                                  ? const Icon(
                                      Icons.image_outlined,
                                      size: 50,
                                      color: Colors.black,
                                    )
                                  : null,
                            ),
                            InkWell(
                              onTap: () async {
                                final File? imageFile = await _pickImage();
                                if (imageFile != null) {
                                  setState(() {
                                    _selectedImage = imageFile;
                                  });
                                }
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Add image",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      height: 15 / 22,
                                    ),
                                  ),
                                  SizedBox(width: 3),
                                  Icon(Icons.add_circle_outline_outlined),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: const [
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            lableTextFormFieldComponent(
                              label: 'First Name',
                              hint: "Name",
                              controller: _firstNameController,
                            ),
                            const SizedBox(height: 20),
                            lableTextFormFieldComponent(
                              label: 'Middle Name',
                              hint: 'Middle Name',
                              controller: _middleNameController,
                              isRequired: false,
                            ),
                            const SizedBox(height: 20),
                            lableTextFormFieldComponent(
                              label: 'Last Name',
                              hint: 'Last Name',
                              controller: _lastNameController,
                            ),
                            const SizedBox(height: 20),
                            lableTextFormFieldComponent(
                              label: "Email",
                              hint: "example@abc.com",
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) => (value ?? "").isEmpty
                                  ? "Required"
                                  : RegExp(
                                      r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
                                    ).hasMatch(value ?? "")
                                  ? null
                                  : "Please Enter valid email",
                            ),
                            const SizedBox(height: 20),
                            InkWell(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _dateOfBirth ?? DateTime.now(),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() {
                                    _dateOfBirth = date;
                                    _dobController.text =
                                        '${_dateOfBirth?.day}/${_dateOfBirth?.month}/${_dateOfBirth?.year}';
                                  });
                                }
                              },
                              child: lableTextFormFieldComponent(
                                label: "Date of Birth",
                                controller: _dobController,
                                hint: 'Select Date',
                                enabled: false,
                                isRequired: true,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Gender Selection
                            FormField<String>(
                              initialValue: _gender,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                return null;
                              },
                              builder: (FormFieldState<String> state) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Gender',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                        height: 1.5,
                                        color: Color(0xFF6F7482),
                                      ),
                                    ),

                                    RadioGroup(
                                      groupValue: _gender,
                                      onChanged: (value) {
                                        setState(() {
                                          _gender = value;
                                        });
                                        state.didChange(value);
                                      },
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          lableRadioButton(label: "Male"),
                                          lableRadioButton(label: "Female"),
                                          lableRadioButton(label: "Other"),
                                        ],
                                      ),
                                    ),

                                    // Display the error message if there is one
                                    if (state.hasError) ...[
                                      const SizedBox(height: 4),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 10,
                                        ),
                                        child: Text(
                                          state.errorText ?? "",
                                          style: TextStyle(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.error,
                                            fontSize: Theme.of(
                                              context,
                                            ).textTheme.bodySmall?.fontSize,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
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
