import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_bloc.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_event.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_state.dart';
import 'package:therayu_user/components/city_picker_field.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/city_model.dart';
import 'package:therayu_user/models/create_user_profile.dart';
import 'package:therayu_user/models/user_profile/user_profile_model.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/services/user_service.dart';
import 'package:therayu_user/utils/colors.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _occupationCtrl = TextEditingController();
  final _addressLine1Ctrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  String _gender = 'MALE';
  String? _bloodGroup;
  DateTime? _dob;
  int? _cityId;

  String? _profileUrl;
  XFile? _pickedImage;
  bool _uploadingPhoto = false;

  bool _initialized = false;
  String _lastPincode = '';

  @override
  void initState() {
    super.initState();
    _pincodeCtrl.addListener(() {
      final pin = _pincodeCtrl.text.trim();
      if (pin.length == 6 && pin != _lastPincode) {
        _lastPincode = pin;
        _lookupPincode(pin);
      }
    });
  }

  // Pincode → City: when a 6-digit pincode is entered, resolve the area via
  // India Post and auto-select the matching city (same lookup used on the
  // registration wizard's contact step — this screen never had it wired up).
  Future<void> _lookupPincode(String pin) async {
    try {
      final res = await http
          .get(Uri.parse('https://api.postalpincode.in/pincode/$pin'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return;
      final data = jsonDecode(res.body);
      if (data is! List ||
          data.isEmpty ||
          data[0]['Status'] != 'Success' ||
          (data[0]['PostOffice'] as List?)?.isEmpty != false) {
        return;
      }
      final po = data[0]['PostOffice'][0];
      final cityName = (po['District'] ?? po['Block'] ?? '').toString();
      if (cityName.isEmpty) return;
      final results = await ApiService().getCities(cityName);
      if (results.isNotEmpty && mounted) _selectCity(results.first);
    } catch (_) {
      // best-effort — leave city for manual selection
    }
  }

  void _selectCity(CityModel city) {
    setState(() {
      _cityId = city.id;
      _cityCtrl.text = city.displayName;
    });
    // City → Pincode (reverse direction). A city has many pincodes, so this
    // fills a representative one that the patient can adjust. Only when the
    // pincode is empty, so we never clobber a pincode the user typed (that
    // path already resolved the city above).
    _lookupCityPincode(city);
  }

  Future<void> _lookupCityPincode(CityModel city) async {
    if (_pincodeCtrl.text.trim().isNotEmpty) return;
    try {
      final res = await http
          .get(Uri.parse(
              'https://api.postalpincode.in/postoffice/${Uri.encodeComponent(city.name)}'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return;
      final data = jsonDecode(res.body);
      if (data is! List ||
          data.isEmpty ||
          data[0]['Status'] != 'Success' ||
          (data[0]['PostOffice'] as List?)?.isEmpty != false) {
        return;
      }
      final offices = (data[0]['PostOffice'] as List);
      // Prefer a post office in the selected city's district; else the first.
      Map<String, dynamic> match = offices.first as Map<String, dynamic>;
      if (city.district != null) {
        for (final o in offices) {
          if ((o['District'] ?? '').toString().toLowerCase() ==
              city.district!.toLowerCase()) {
            match = o as Map<String, dynamic>;
            break;
          }
        }
      }
      final pin = (match['Pincode'] ?? '').toString();
      if (pin.isNotEmpty && mounted) {
        // Set _lastPincode first so the pincode listener doesn't bounce back
        // into a city lookup (prevents an infinite pincode↔city loop).
        _lastPincode = pin;
        _pincodeCtrl.text = pin;
      }
    } catch (_) {
      // best-effort — leave the pincode for manual entry
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked == null || !mounted) return;
    setState(() {
      _pickedImage = picked;
      _uploadingPhoto = true;
    });
    final messenger = ScaffoldMessenger.of(context);
    final t = AppLocalizations.of(context);
    try {
      final userId = await AppointmentService().getUserId();
      await UserService().uploadProfilePic(userId, picked);
      if (!mounted) return;
      // Reload so the new photo shows across the app.
      context.read<UserProfileBloc>().add(LoadUserProfileData());
      messenger.showSnackBar(
          SnackBar(content: Text(t.photoUpdated)));
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(
            content: Text(t.photoUpdateFailed)));
      }
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Widget _buildAvatar() {
    ImageProvider? img;
    if (_pickedImage != null) {
      img = FileImage(File(_pickedImage!.path));
    } else if ((_profileUrl ?? '').isNotEmpty) {
      img = NetworkImage(_profileUrl!);
    }
    return GestureDetector(
      onTap: _uploadingPhoto ? null : _pickAndUploadPhoto,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: const Color(secondaryColor),
            backgroundImage: img,
            child: img == null
                ? const Icon(Icons.person, size: 48, color: Colors.white)
                : null,
          ),
          if (_uploadingPhoto)
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.35),
              ),
              child: const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                ),
              ),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(primaryColor),
              ),
              child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  static const _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _occupationCtrl.dispose();
    _addressLine1Ctrl.dispose();
    _pincodeCtrl.dispose();
    _cityCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _initFromProfile(UserProfileModel p) {
    if (_initialized) return;
    _initialized = true;
    _profileUrl = p.profileUrl;
    _firstNameCtrl.text = p.firstName ?? '';
    _lastNameCtrl.text = p.lastName ?? '';
    _occupationCtrl.text = p.occupation ?? '';
    _addressLine1Ctrl.text = p.addressLine1 ?? '';
    _pincodeCtrl.text = p.pincode ?? '';
    _cityCtrl.text = p.address ?? ''; // city name for display
    _dob = p.dob;
    _cityId = p.cityId;
    if (p.height != null && p.height! > 0) {
      _heightCtrl.text = p.height!.toStringAsFixed(0);
    }
    if (p.weight != null && p.weight! > 0) {
      _weightCtrl.text = p.weight!.toStringAsFixed(0);
    }
    if (p.gender != null && p.gender!.isNotEmpty) {
      _gender = p.gender!.toUpperCase();
    }
    if (p.bloodGroup != null && _bloodGroups.contains(p.bloodGroup)) {
      _bloodGroup = p.bloodGroup;
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 25),
      firstDate: DateTime(1920),
      lastDate: now,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(secondaryColor)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  void _onSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final profileData = UserProfileData(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim().isEmpty ? null : _lastNameCtrl.text.trim(),
      dob: _dob,
      gender: _gender,
      occupation: _occupationCtrl.text.trim().isEmpty ? null : _occupationCtrl.text.trim(),
      bloodGroup: _bloodGroup,
      addressLine1: _addressLine1Ctrl.text.trim().isEmpty ? null : _addressLine1Ctrl.text.trim(),
      pincode: _pincodeCtrl.text.trim().isEmpty ? null : _pincodeCtrl.text.trim(),
      cityId: _cityId,
      heightCm: double.tryParse(_heightCtrl.text.trim()),
      weightKg: double.tryParse(_weightCtrl.text.trim()),
    );
    context.read<UserProfileBloc>().add(UpdateUserProfile(profileData));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return BlocConsumer<UserProfileBloc, UserProfileState>(
      listenWhen: (_, curr) =>
          curr is UserProfileSaved ||
          curr is UserProfileError,
      listener: (context, state) {
        if (state is UserProfileSaved) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t.profileUpdated),
              backgroundColor: const Color(secondaryColor),
            ),
          );
          Navigator.pop(context);
        } else if (state is UserProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      buildWhen: (_, curr) =>
          curr is UserProfileLoaded ||
          curr is UserProfileLoading ||
          curr is UserProfileError,
      builder: (context, state) {
        if (state is UserProfileLoaded) {
          _initFromProfile(state.userProfileModel);
        }
        final isLoading = state is UserProfileLoading;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              t.rowEditProfile,
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Color(primaryColor),
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile photo — tap to change.
                  Center(child: _buildAvatar()),
                  const SizedBox(height: 20),
                  Text(
                    t.secPersonalInfo,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // First Name
                  _FieldLabel(t.epFirstNameReq),
                  _ProfileField(
                    controller: _firstNameCtrl,
                    hint: t.epFirstNameHint,
                    prefixIcon: Icons.person_outline,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? t.required : null,
                  ),
                  const SizedBox(height: 16),

                  // Last Name
                  _FieldLabel(t.epLastName),
                  _ProfileField(
                    controller: _lastNameCtrl,
                    hint: t.epLastNameHint,
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),

                  // Date of Birth
                  _FieldLabel(t.epDob),
                  GestureDetector(
                    onTap: _pickDob,
                    child: AbsorbPointer(
                      child: TextFormField(
                        readOnly: true,
                        style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 14,
                          color: Color(primaryColor),
                        ),
                        decoration: InputDecoration(
                          hintText: _dob != null
                              ? DateFormat('dd MMM yyyy').format(_dob!)
                              : t.epDobHint,
                          hintStyle: TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 13,
                            color: _dob != null
                                ? const Color(primaryColor)
                                : Colors.grey.shade400,
                          ),
                          prefixIcon: Icon(Icons.calendar_today_outlined,
                              size: 18, color: Colors.grey.shade400),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: Color(secondaryColor), width: 1.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Gender
                  Text(
                    t.epGender,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final opt in ['MALE', 'FEMALE', 'OTHER'])
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _gender = opt),
                            child: Row(
                              children: [
                                _RadioDot(selected: _gender == opt),
                                const SizedBox(width: 6),
                                Text(
                                  opt == 'MALE'
                                      ? t.genderMale
                                      : opt == 'FEMALE'
                                          ? t.genderFemale
                                          : t.genderOther,
                                  style: const TextStyle(
                                    fontFamily: 'PoppinsRegular',
                                    fontSize: 13,
                                    color: Color(primaryColor),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Blood Group
                  _FieldLabel(t.epBloodGroup),
                  DropdownButtonFormField<String>(
                    initialValue: _bloodGroup,
                    hint: Text(
                      t.epBloodGroupHint,
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 13,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    items: _bloodGroups
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) => setState(() => _bloodGroup = v),
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 14,
                      color: Color(primaryColor),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(secondaryColor), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Health — editable here so everything is updatable from
                  // Settings (also drives the BMI shown on the profile).
                  Text(
                    t.epHealth,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel(t.epHeightCm),
                            _ProfileField(
                              controller: _heightCtrl,
                              hint: t.epHeightHint,
                              prefixIcon: Icons.height,
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel(t.epWeightKg),
                            _ProfileField(
                              controller: _weightCtrl,
                              hint: t.epWeightHint,
                              prefixIcon: Icons.monitor_weight_outlined,
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Text(
                    t.epAddress,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Address Line 1
                  _FieldLabel(t.epAddressLine1),
                  _ProfileField(
                    controller: _addressLine1Ctrl,
                    hint: t.epAddressLine1Hint,
                    prefixIcon: Icons.location_on_outlined,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),

                  // City (DB-backed searchable picker)
                  _FieldLabel(t.epCity),
                  CityPickerField(
                    controller: _cityCtrl,
                    onSelected: _selectCity,
                  ),
                  const SizedBox(height: 16),

                  // Pincode
                  _FieldLabel(t.epPincode),
                  _ProfileField(
                    controller: _pincodeCtrl,
                    hint: t.epPincodeHint,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 32),

                  // Save button
                  SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        onPressed: isLoading ? null : _onSave,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(secondaryColor),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5),
                              )
                            : Text(
                                t.saveChanges,
                                style: const TextStyle(
                                  fontFamily: 'PoppinsRegular',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _RadioDot extends StatelessWidget {
  final bool selected;
  const _RadioDot({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      width: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? const Color(secondaryColor) : Colors.grey.shade400,
          width: 2,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                height: 10,
                width: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(secondaryColor),
                ),
              ),
            )
          : null,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'PoppinsRegular',
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: Color(primaryColor),
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  const _ProfileField({
    required this.controller,
    required this.hint,
    this.prefixIcon,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
        fontFamily: 'PoppinsRegular',
        fontSize: 14,
        color: Color(primaryColor),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: 'PoppinsRegular',
          fontSize: 13,
          color: Colors.grey.shade400,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, size: 18, color: Colors.grey.shade400)
            : null,
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(secondaryColor), width: 1.5),
        ),
      ),
    );
  }
}
