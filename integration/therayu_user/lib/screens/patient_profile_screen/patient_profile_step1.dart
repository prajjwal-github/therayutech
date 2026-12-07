import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_bloc.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_event.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_state.dart';
import 'package:therayu_user/components/assesssment_navigations.dart';
import 'package:therayu_user/components/form_components.dart';
import 'package:therayu_user/components/step_indicator.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/create_user_profile.dart';
import 'package:therayu_user/utils/colors.dart';

class PatientProfileStep1Personal extends StatefulWidget {
  const PatientProfileStep1Personal({super.key});

  @override
  State<PatientProfileStep1Personal> createState() =>
      _PatientProfileStep1PersonalState();
}

class _PatientProfileStep1PersonalState
    extends State<PatientProfileStep1Personal> {
  final _formKey = GlobalKey<FormState>();
  final _dateFormat = DateFormat('dd/MM/yyyy');

  late TextEditingController _firstNameController;
  late TextEditingController _middleNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _dobController;
  String? _gender;
  DateTime? _dateOfBirth;
  Uint8List? _profileImage;
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    final state = context.read<PatientProfileBloc>().state;

    if (state is PatientProfileLoaded) {
      final data = state.data;
      _firstNameController = TextEditingController(text: data.firstName ?? '');
      _middleNameController = TextEditingController(text: data.middleName ?? '');
      _lastNameController = TextEditingController(text: data.lastName ?? '');
      _dobController = TextEditingController(
        text: data.dob != null ? _dateFormat.format(data.dob!) : '',
      );
      _gender = data.gender;
      _dateOfBirth = data.dob;
    } else {
      _firstNameController = TextEditingController();
      _middleNameController = TextEditingController();
      _lastNameController = TextEditingController();
      _dobController = TextEditingController();
    }

  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _dobController.dispose();
    super.dispose();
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
              title: Text(AppLocalizations.of(context).takePhoto),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(AppLocalizations.of(context).chooseFromGallery),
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
        final bytes = await image.readAsBytes();
        setState(() {
          _profileImage = bytes;
          _profileImagePath = image.path;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).cameraGalleryError),
          ),
        );
      }
    }
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_gender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).selectGender)),
        );
        return;
      }
      final bloc = context.read<PatientProfileBloc>();
      bloc.add(
        UpdatePersonalInfo(
          UserProfileData(
            firstName: _firstNameController.text.trim(),
            middleName: _middleNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            dob: _dateOfBirth,
            gender: _gender,
            localImagePath: _profileImagePath,
          ),
        ),
      );
      bloc.add(GoToStep(1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(primaryColor)),
          onPressed: () => Navigator.of(context, rootNavigator: true)
              .pushNamedAndRemoveUntil('login', (route) => false),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            StepIndicator(
              currentStep: 1,
              totalSteps: 3,
              onStepTapped: (stepIndex) {
                context.read<PatientProfileBloc>().add(GoToStep(stepIndex));
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.secPersonalInfo,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        letterSpacing: -0.32,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Profile photo
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFD9D9D9),
                            radius: 60,
                            backgroundImage: _profileImage != null
                                ? MemoryImage(_profileImage!)
                                : null,
                            child: _profileImage == null
                                ? const Icon(Icons.image_outlined,
                                    size: 50, color: Colors.black)
                                : null,
                          ),
                          InkWell(
                            onTap: _showImageSourceSheet,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(t.addPhoto,
                                      style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400)),
                                  const SizedBox(width: 3),
                                  const Icon(Icons.add_circle_outline_outlined),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 9.59),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                              color: Color(0x170A3547),
                              blurRadius: 18,
                              offset: Offset(3, 4)),
                          BoxShadow(
                              color: Color(0x170A3547),
                              blurRadius: 18,
                              offset: Offset(-3, 0)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Mobile field removed from registration — it's
                          // already captured at OTP login, so showing it here
                          // was redundant.
                          LabeledTextField(
                            label: t.ppFirstName,
                            controller: _firstNameController,
                            hint: t.ppFirstName,
                            validator: (v) =>
                                v == null || v.trim().isEmpty ? t.required : null,
                          ),
                          const SizedBox(height: 20),

                          LabeledTextField(
                            label: t.ppMiddleName,
                            controller: _middleNameController,
                            hint: t.ppMiddleName,
                          ),
                          const SizedBox(height: 20),

                          LabeledTextField(
                            label: t.ppLastName,
                            controller: _lastNameController,
                            hint: t.ppLastName,
                            validator: (v) =>
                                v == null || v.trim().isEmpty ? t.required : null,
                          ),
                          const SizedBox(height: 20),

                          // DOB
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
                            child: LabeledTextField(
                              label: t.epDob,
                              controller: _dobController,
                              hint: t.dobFormat,
                              enabled: false,
                              validator: (v) =>
                                  v == null || v.trim().isEmpty ? t.required : null,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Gender
                          SexSelector(
                            value: _gender,
                            onChanged: (val) => setState(() => _gender = val),
                            title: t.epGender,
                            labelColor: const Color(primaryColor),
                            selectedColor: const Color(secondaryColor),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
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
