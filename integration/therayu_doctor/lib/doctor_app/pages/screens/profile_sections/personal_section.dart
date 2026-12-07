import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/profile_section_shell.dart';

/// CR1 — Personal details section. Mobile number is deliberately absent: it is
/// the login identity and must stay immutable.
class PersonalSection extends StatefulWidget {
  const PersonalSection({super.key});

  @override
  State<PersonalSection> createState() => _PersonalSectionState();
}

class _PersonalSectionState extends State<PersonalSection> {
  final _first = TextEditingController();
  final _middle = TextEditingController();
  final _last = TextEditingController();
  final _about = TextEditingController();
  DateTime? _dob;
  String? _gender;

  static const _genders = ['Male', 'Female', 'Other'];

  /// A field label with a red "*" marking it as mandatory.
  Widget _requiredLabel(String text) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFF6F7482)),
        children: const [
          TextSpan(text: ' *', style: TextStyle(color: Color(0xFFC62828))),
        ],
      ),
    );
  }

  /// Backend stores gender as free text ("MALE", "M", "male"…). Map it to one
  /// of the dropdown options so the saved value actually shows on open.
  static String? _normalizeGender(String? g) {
    if (g == null) return null;
    switch (g.trim().toUpperCase()) {
      case 'M':
      case 'MALE':
        return 'Male';
      case 'F':
      case 'FEMALE':
        return 'Female';
      case 'O':
      case 'OTHER':
        return 'Other';
      default:
        return _genders.contains(g) ? g : null;
    }
  }

  @override
  void dispose() {
    for (final c in [_first, _middle, _last, _about]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 30),
      firstDate: DateTime(1940),
      lastDate: now,
    );
    if (picked != null) setState(() => _dob = picked);
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionShell(
      title: 'Personal Details',
      onPrefill: (p) {
        _first.text = p.firstName ?? '';
        _middle.text = p.middleName ?? '';
        _last.text = p.lastName ?? '';
        _about.text = p.about ?? '';
        _dob = p.dob;
        _gender = _normalizeGender(p.gender);
      },
      buildPayload: () => UpdateDoctorProfileData(
        firstName: _first.text.trim(),
        middleName: _middle.text.trim(),
        lastName: _last.text.trim(),
        about: _about.text.trim(),
        dob: _dob,
        gender: _gender,
      ),
      fields: (context) => [
        lableTextFormFieldComponent(
          label: 'First Name',
          controller: _first,
          hint: 'e.g. Amol',
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        lableTextFormFieldComponent(
          label: 'Middle Name',
          controller: _middle,
          hint: 'Optional',
          isRequired: false,
        ),
        const SizedBox(height: 14),
        lableTextFormFieldComponent(
          label: 'Last Name',
          controller: _last,
          hint: 'e.g. Patil',
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        // Date of birth
        _requiredLabel('Date of Birth'),
        const SizedBox(height: 6),
        InkWell(
          onTap: _pickDob,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0x1AA9A9A9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _dob == null
                      ? 'Select date'
                      : '${_dob!.day.toString().padLeft(2, '0')}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.year}',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      color: _dob == null
                          ? const Color(0xFF939393)
                          : const Color(0xFF0A3547)),
                ),
                const Icon(Icons.calendar_today_outlined,
                    size: 18, color: Color(0xFF35A5B1)),
              ],
            ),
          ),
        ),
        // Warn if DOB missing (it's mandatory).
        if (_dob == null)
          const Padding(
            padding: EdgeInsets.only(top: 6, left: 2),
            child: Text('Required',
                style: TextStyle(color: Color(0xFFC62828), fontSize: 12)),
          ),
        const SizedBox(height: 14),
        // Gender
        _requiredLabel('Gender'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          validator: (v) =>
              (v == null || v.isEmpty) ? 'Gender is required' : null,
          // Keyed by the value so the field re-inits when onPrefill sets the
          // saved gender after the first build (FormField reads initialValue
          // only once otherwise, leaving it blank).
          key: ValueKey('gender_$_gender'),
          initialValue: _gender,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0x1AA9A9A9),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none),
          ),
          hint: const Text('Select gender'),
          items: _genders
              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
              .toList(),
          onChanged: (v) => setState(() => _gender = v),
        ),
        const SizedBox(height: 14),
        lableTextFormFieldComponent(
          label: 'About',
          controller: _about,
          hint: 'Short introduction shown to patients',
          isRequired: false,
          maxLines: 4,
        ),
      ],
    );
  }
}
