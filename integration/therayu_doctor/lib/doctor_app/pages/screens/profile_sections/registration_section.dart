import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/profile_section_shell.dart';

/// CR1 — Council registration / certification details.
class RegistrationSection extends StatefulWidget {
  const RegistrationSection({super.key});

  @override
  State<RegistrationSection> createState() => _RegistrationSectionState();
}

class _RegistrationSectionState extends State<RegistrationSection> {
  final _number = TextEditingController();
  final _council = TextEditingController();
  final _year = TextEditingController();

  // Council options (same as the registration form) — physio + ayurvedic.
  static const List<String> _councils = [
    'Indian Association of Physiotherapists',
    'State Physiotherapy Council',
    'Central Council of Indian Medicine (CCIM)',
    'National Commission for Indian System of Medicine (NCISM)',
    'Maharashtra Council of Indian Medicine',
    'Board of Ayurvedic & Unani Systems of Medicine',
    'State Council of Indian Medicine',
  ];

  @override
  void dispose() {
    for (final c in [_number, _council, _year]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _buildCouncilDropdown() {
    final current = _council.text.trim();
    final options = <String>[
      ..._councils,
      if (current.isNotEmpty && !_councils.contains(current)) current,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 6, left: 2),
          child: Text('Registration Council',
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
            hintText: 'Select council (optional)',
            hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
          onChanged: (v) => setState(() => _council.text = v ?? ''),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionShell(
      title: 'Registration Details',
      onPrefill: (p) {
        _number.text = p.registrationNumber ?? '';
        _council.text = p.registrationCouncil ?? '';
        _year.text = p.registrationYear ?? '';
      },
      buildPayload: () => UpdateDoctorProfileData(
        registrationNumber: _number.text.trim(),
        registrationCouncil: _council.text.trim(),
        registrationYear: _year.text.trim(),
      ),
      fields: (context) => [
        lableTextFormFieldComponent(
          label: 'Registration Number',
          controller: _number,
          hint: 'e.g. MH/PT/12345',
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        _buildCouncilDropdown(),
        const SizedBox(height: 14),
        lableTextFormFieldComponent(
          label: 'Registration Year',
          controller: _year,
          hint: 'e.g. 2018',
          keyboardType: TextInputType.number,
          maxLength: 4,
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return null; // optional
            final n = int.tryParse(s);
            final thisYear = DateTime.now().year;
            if (n == null || n < 1950 || n > thisYear) {
              return 'Enter a year between 1950 and $thisYear';
            }
            return null;
          },
        ),
      ],
    );
  }
}
