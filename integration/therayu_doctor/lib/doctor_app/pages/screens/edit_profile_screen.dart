import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_states.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// One-page profile editor — replaces the multi-step form for routine edits.
/// Prefills from the loaded profile, saves the changed fields, and reflects
/// success/failure honestly (the backend returns 200 even on failure, so we
/// also inspect the result state).
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PhysioProfileBloc()..add(LoadPhysioProfile()),
      child: const _EditProfileView(),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView();

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _middle = TextEditingController();
  final _last = TextEditingController();
  final _specialisation = TextEditingController();
  final _qualification = TextEditingController();
  final _college = TextEditingController();
  final _experience = TextEditingController();
  final _about = TextEditingController();

  bool _prefilled = false;
  bool _saving = false;
  File? _pickedImage;
  String? _existingPicUrl;

  @override
  void dispose() {
    for (final c in [
      _first, _middle, _last, _specialisation, _qualification,
      _college, _experience, _about,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked =
          await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (picked != null) setState(() => _pickedImage = File(picked.path));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't open gallery. Please try again.")),
        );
      }
    }
  }

  void _save(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    context.read<PhysioProfileBloc>().add(
          UpdateProfile(UpdateDoctorProfileData(
            firstName: _first.text.trim(),
            middleName: _middle.text.trim(),
            lastName: _last.text.trim(),
            speciality: _specialisation.text.trim(),
            qualification: _qualification.text.trim(),
            college: _college.text.trim(),
            experience: _experience.text.trim(),
            about: _about.text.trim(),
            profilePic: _pickedImage,
          )),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Edit Profile',
            style: TextStyle(
                color: Color(primaryColor),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 18)),
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        elevation: 1,
      ),
      body: BlocConsumer<PhysioProfileBloc, PhysioProfileState>(
        listener: (context, state) {
          if (state is PhysioProfileLoaded && !_prefilled) {
            final p = state.profileData;
            _first.text = p.firstName ?? '';
            _middle.text = p.middleName ?? '';
            _last.text = p.lastName ?? '';
            _specialisation.text = p.specialisation ?? '';
            _qualification.text = p.qualification ?? '';
            _college.text = p.college ?? '';
            _experience.text = p.experience?.toString() ?? '';
            _about.text = p.about ?? '';
            _existingPicUrl = p.profilePic;
            _prefilled = true;
            setState(() {});
          } else if (state is PhysioProfileSaveSuccess) {
            setState(() => _saving = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated successfully.')),
            );
            Navigator.of(context).pop(true);
          } else if (state is PhysioProfileSaveError) {
            setState(() => _saving = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Couldn't save changes. Please try again."),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is PhysioProfileLoading && !_prefilled) {
            return const Center(child: CircularProgressIndicator());
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                Center(child: _avatar()),
                const SizedBox(height: 24),
                _field(_first, 'First name', required: true),
                _field(_middle, 'Middle name'),
                _field(_last, 'Last name', required: true),
                _field(_specialisation, 'Specialisation'),
                _field(_qualification, 'Qualification'),
                _field(_college, 'College / University'),
                _field(_experience, 'Experience (years)',
                    keyboard: TextInputType.number, digitsOnly: true),
                _field(_about, 'About', maxLines: 4),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _saving ? null : () => _save(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(secondaryColor),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Save Changes',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                fontSize: 16)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _avatar() {
    ImageProvider? img;
    if (_pickedImage != null) {
      img = FileImage(_pickedImage!);
    } else if (_existingPicUrl != null && _existingPicUrl!.isNotEmpty) {
      img = NetworkImage(_existingPicUrl!);
    }
    return Stack(
      children: [
        CircleAvatar(
          radius: 52,
          backgroundColor: const Color(secondaryColor).withValues(alpha: 0.15),
          backgroundImage: img,
          child: img == null
              ? const Icon(Icons.person, size: 52, color: Color(secondaryColor))
              : null,
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onTap: _pickImage,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                  color: Color(secondaryColor), shape: BoxShape.circle),
              child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboard,
    bool digitsOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        keyboardType: keyboard,
        inputFormatters:
            digitsOnly ? [FilteringTextInputFormatter.digitsOnly] : null,
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(secondaryColor)),
          ),
        ),
      ),
    );
  }
}
