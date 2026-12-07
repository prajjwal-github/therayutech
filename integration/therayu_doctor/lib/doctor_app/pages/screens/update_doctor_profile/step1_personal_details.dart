import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_state.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';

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
  late TextEditingController _aboutController;
  String? _gender;
  DateTime? _dateOfBirth;

  final _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    final state = context.read<UpdateDoctorProfileBloc>().state;
    if (state is UpdateDoctorProfileLoaded) {
      final data = state.data;
      _firstNameController = TextEditingController(text: data.firstName);
      _middleNameController = TextEditingController(text: data.middleName);
      _lastNameController = TextEditingController(text: data.lastName);
      _dobController = TextEditingController(
        text: data.dob != null ? _dateFormat.format(data.dob!) : '',
      );
      _aboutController = TextEditingController(text: data.about ?? '');
      // Normalise to the dropdown's casing so a saved "MALE"/"male" still binds.
      _gender = const ['Male', 'Female', 'Other'].firstWhere(
        (g) => g.toLowerCase() == (data.gender ?? '').toLowerCase(),
        orElse: () => '',
      );
      if (_gender!.isEmpty) _gender = null;
      _dateOfBirth = data.dob;
      _selectedImage = data.profilePic;
    } else {
      _firstNameController = TextEditingController();
      _middleNameController = TextEditingController();
      _lastNameController = TextEditingController();
      _dobController = TextEditingController();
      _aboutController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _dobController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  void _onNext() {
    // Profile photo is optional — doctors can add it later from their profile.
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<UpdateDoctorProfileBloc>();
      bloc.add(
        UpdatePersonalDetails(
          UpdateDoctorProfileData(
            profilePic: _selectedImage,
            firstName: _firstNameController.text,
            middleName: _middleNameController.text,
            lastName: _lastNameController.text,
            gender: _gender,
            dob: _dateOfBirth,
            about: _aboutController.text.trim().isEmpty
                ? null
                : _aboutController.text.trim(),
          ),
        ),
      );
      bloc.add(const GoToStep(1));
    }
  }

  Future<void> _showImageSourceSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    try {
      final XFile? image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() => _selectedImage = File(image.path));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't open camera/gallery. Please try again."),
          ),
        );
      }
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
              StepIndicator(
                currentStep: 1,
                totalSteps: 5,
                onStepTapped: (stepIndex) {
                  context.read<UpdateDoctorProfileBloc>().add(GoToStep(stepIndex));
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

                      // Profile photo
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
                                  ? const Icon(Icons.image_outlined,
                                      size: 50, color: Colors.black)
                                  : null,
                            ),
                            InkWell(
                              onTap: _showImageSourceSheet,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Add photo',
                                        style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w400)),
                                    SizedBox(width: 3),
                                    Icon(Icons.add_circle_outline_outlined),
                                  ],
                                ),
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
                              hint: 'First Name',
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

                            // Date of Birth
                            InkWell(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _dateOfBirth ??
                                      DateTime(DateTime.now().year - 25),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() {
                                    _dateOfBirth = date;
                                    _dobController.text =
                                        _dateFormat.format(date);
                                  });
                                }
                              },
                              child: lableTextFormFieldComponent(
                                label: 'Date of Birth',
                                controller: _dobController,
                                hint: 'DD/MM/YYYY',
                                enabled: false,
                                isRequired: true,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Gender
                            const Text(
                              'Gender',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                                color: Color(0xFF6F7482),
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: const ['Male', 'Female', 'Other']
                                      .contains(_gender)
                                  ? _gender
                                  : null,
                              isExpanded: true,
                              decoration: InputDecoration(
                                hintText: 'Select gender',
                                prefixIcon: const Icon(Icons.wc_outlined,
                                    color: Color(0xFF6BBBCD)),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 14),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide:
                                      const BorderSide(color: Color(0xFFACACAC)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide:
                                      const BorderSide(color: Color(0xFFACACAC)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide:
                                      const BorderSide(color: Color(0xFF3FA5B1)),
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(
                                    value: 'Male', child: Text('Male')),
                                DropdownMenuItem(
                                    value: 'Female', child: Text('Female')),
                                DropdownMenuItem(
                                    value: 'Other', child: Text('Other')),
                              ],
                              onChanged: (value) =>
                                  setState(() => _gender = value),
                              validator: (value) =>
                                  (value == null || value.isEmpty)
                                      ? 'Required'
                                      : null,
                            ),
                            const SizedBox(height: 20),

                            // About / Bio
                            lableTextFormFieldComponent(
                              label: 'About / Bio',
                              hint:
                                  'Brief description about your experience and approach...',
                              controller: _aboutController,
                              isRequired: false,
                              maxLines: 4,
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
