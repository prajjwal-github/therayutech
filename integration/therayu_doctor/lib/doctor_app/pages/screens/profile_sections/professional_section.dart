import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/profile_section_shell.dart';

/// CR1 — Professional details (qualification, speciality, college, experience,
/// PAN). Speciality stays optional here to match CR16.
class ProfessionalSection extends StatefulWidget {
  const ProfessionalSection({super.key});

  @override
  State<ProfessionalSection> createState() => _ProfessionalSectionState();
}

class _ProfessionalSectionState extends State<ProfessionalSection> {
  final _speciality = TextEditingController();
  final _qualification = TextEditingController();
  final _college = TextEditingController();
  final _experience = TextEditingController();

  // Speciality options (same as the registration form) — physio + ayurvedic.
  static const List<String> _specialities = [
    'Orthopaedic Physiotherapist',
    'Neuro Physiotherapist',
    'Sports Physiotherapist',
    'Ortho Manual Therapist',
    'Community Physiotherapist',
    "Women's Health Physiotherapist",
    'Paediatric Physiotherapist',
    'Cardiopulmonary Physiotherapist',
    'Oncology Physiotherapist',
    'Kayachikitsa (General Medicine)',
    'Panchakarma',
    'Kaumarbhritya (Paediatrics)',
    'Prasuti Tantra & Stri Roga (Gynaecology)',
    'Shalya Tantra (Surgery)',
    'Shalakya Tantra (ENT & Ophthalmology)',
    'Swasthavritta (Preventive Medicine)',
  ];

  @override
  void dispose() {
    for (final c in [_speciality, _qualification, _college, _experience]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _buildSpecialityDropdown() {
    final current = _speciality.text.trim();
    final options = <String>[
      ..._specialities,
      // Keep any legacy free-text value selectable so it isn't lost.
      if (current.isNotEmpty && !_specialities.contains(current)) current,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 6, left: 2),
          child: Text('Speciality',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6F7482))),
        ),
        DropdownButtonFormField<String>(
          initialValue: current.isEmpty ? null : current,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: 'Select speciality (optional)',
            hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          items: options
              .map((s) => DropdownMenuItem(
                  value: s,
                  child: Text(s,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontFamily: 'Poppins', fontSize: 13.5))))
              .toList(),
          onChanged: (v) => setState(() => _speciality.text = v ?? ''),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionShell(
      title: 'Professional Details',
      onPrefill: (p) {
        _speciality.text = p.specialisation ?? '';
        _qualification.text = p.qualification ?? '';
        _college.text = p.college ?? '';
        _experience.text = p.experience?.toString() ?? '';
      },
      buildPayload: () => UpdateDoctorProfileData(
        speciality: _speciality.text.trim(),
        qualification: _qualification.text.trim(),
        college: _college.text.trim(),
        experience: _experience.text.trim(),
      ),
      fields: (context) => [
        lableTextFormFieldComponent(
          label: 'Qualification',
          controller: _qualification,
          hint: 'e.g. BPT, MPT',
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        // CR16: speciality is optional. Dropdown to match the registration form.
        _buildSpecialityDropdown(),
        const SizedBox(height: 14),
        lableTextFormFieldComponent(
          label: 'College / University',
          controller: _college,
          hint: 'e.g. KLE University',
          isRequired: false,
        ),
        const SizedBox(height: 14),
        lableTextFormFieldComponent(
          label: 'Years of Experience',
          controller: _experience,
          hint: 'e.g. 5',
          keyboardType: TextInputType.number,
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return null; // optional
            final n = int.tryParse(s);
            if (n == null || n < 0 || n > 70) return 'Enter a valid number';
            return null;
          },
        ),
      ],
    );
  }
}
