import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/components/add_clinic_popup.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';

class AboutPage extends StatelessWidget {
  final String? fullName;
  final int? experience;
  final String? specialization;
  final List<Clinics>? clinics;
  final String? qualification;
  final String? college;
  final String? registrationNumber;
  final String? registrationCouncil;
  final String? registrationYear;
  final String? accountHolder;
  final String? accountNumber;
  final List<String> incompleteItems;
  const AboutPage({
    super.key,
    required this.fullName,
    required this.experience,
    required this.specialization,
    required this.clinics,
    this.qualification,
    this.college,
    this.registrationNumber,
    this.registrationCouncil,
    this.registrationYear,
    this.accountHolder,
    this.accountNumber,
    this.incompleteItems = const [],
  });

  /// What to list in the "complete your profile" card. In addition to the
  /// backend's mandatory `incompleteItems`, surface the optional Registration
  /// and Bank steps ONLY while they're still empty — once saved they drop off
  /// (previously Bank was hardcoded so it always showed "incomplete").
  bool get _bankConfigured =>
      (accountHolder ?? '').trim().isNotEmpty ||
      (accountNumber ?? '').trim().isNotEmpty;

  List<String> get _completionItems {
    final items = <String>[...incompleteItems];
    // Bank is required to go live (patients can't see a bank-less doctor).
    // Add it if the backend didn't already list it, so it never double-shows.
    if (!_bankConfigured &&
        !items.contains('Bank account (to go live)') &&
        !items.contains('Bank account (for payouts)')) {
      items.add('Bank account (to go live)');
    }
    if ((registrationNumber ?? '').trim().isEmpty) {
      items.add('Registration details (optional)');
    }
    return items;
  }

  void _editExperience(BuildContext context) {
    final ctrl = TextEditingController(text: experience?.toString() ?? '');
    final nav = Navigator.of(context, rootNavigator: true);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Experience'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Years of experience',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => nav.pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final years = ctrl.text.trim();
              if (years.isNotEmpty) {
                context.read<PhysioProfileBloc>().add(
                  UpdateProfile(UpdateDoctorProfileData(experience: years)),
                );
              }
              nav.pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editEducation(BuildContext context) {
    final qualCtrl = TextEditingController(text: qualification ?? '');
    final collegeCtrl = TextEditingController(text: college ?? '');
    final nav = Navigator.of(context, rootNavigator: true);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Education'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qualCtrl,
              decoration: const InputDecoration(
                labelText: 'Qualification',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: collegeCtrl,
              decoration: const InputDecoration(
                labelText: 'College / University',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => nav.pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<PhysioProfileBloc>().add(
                UpdateProfile(
                  UpdateDoctorProfileData(
                    qualification: qualCtrl.text.trim(),
                    college: collegeCtrl.text.trim(),
                  ),
                ),
              );
              nav.pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // Registration councils by discipline — same options as the registration
  // step, so editing from the profile offers the same dropdown (not free text).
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

  bool get _isAyurvedicProfile {
    final p = '${qualification ?? ''} ${specialization ?? ''}'.toLowerCase();
    return p.contains('bams') || p.contains('ayurved');
  }

  void _editLicenses(BuildContext context) {
    final regNumCtrl = TextEditingController(text: registrationNumber ?? '');
    final regYearCtrl = TextEditingController(text: registrationYear ?? '');
    final nav = Navigator.of(context, rootNavigator: true);

    final base = _isAyurvedicProfile ? _ayurvedicCouncils : _physioCouncils;
    // Keep any already-saved council selectable even if it's not in the list.
    final options = <String>{
      ...base,
      if ((registrationCouncil ?? '').trim().isNotEmpty)
        registrationCouncil!.trim(),
    }.toList();
    String? selectedCouncil = (registrationCouncil ?? '').trim().isEmpty
        ? null
        : registrationCouncil!.trim();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Licenses & Certifications'),
        content: StatefulBuilder(
          builder: (context, setLocal) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: regNumCtrl,
                decoration: const InputDecoration(
                  labelText: 'Registration Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              // Registration Council — dropdown (same as the registration step).
              DropdownButtonFormField<String>(
                initialValue: selectedCouncil,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Registration Council',
                  border: OutlineInputBorder(),
                ),
                items: options
                    .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) => setLocal(() => selectedCouncil = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: regYearCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Registration Year',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => nav.pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<PhysioProfileBloc>().add(
                UpdateProfile(
                  UpdateDoctorProfileData(
                    registrationNumber: regNumCtrl.text.trim(),
                    registrationCouncil: selectedCouncil ?? '',
                    registrationYear: regYearCtrl.text.trim(),
                  ),
                ),
              );
              nav.pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          spacing: 10,
          children: [
            // Profile-completeness prompt — what the doctor still needs to set
            // up before they're bookable (e.g. Schedule, Consultation fees).
            if (_completionItems.isNotEmpty)
              Container(
                width: double.maxFinite,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFCA28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.info_outline,
                            color: Color(0xFFF57F17), size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Complete your profile to start receiving bookings',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Color(0xFF5D4037)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._completionItems.map((item) => Padding(
                          padding: const EdgeInsets.only(left: 28, bottom: 2),
                          child: Row(
                            children: [
                              const Icon(Icons.radio_button_unchecked,
                                  size: 13, color: Color(0xFF795548)),
                              const SizedBox(width: 6),
                              Text(item,
                                  style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12,
                                      color: Color(0xFF795548))),
                            ],
                          ),
                        )),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => Navigator.of(context, rootNavigator: true)
                            .pushNamed('profile_completion'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          foregroundColor: const Color(0xFF35A5B1),
                        ),
                        child: const Text('Complete now →',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            // about
            Container(
              width: double.maxFinite,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0X0a35471a).withValues(alpha: 0.1),
                    offset: const Offset(-3, 0),
                    blurRadius: 18.7,
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: const Color(0x130A3547).withValues(alpha: 0.075),
                    offset: const Offset(3, 2),
                    blurRadius: 18.2,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Text(
                  // Experience is filled in automatically from the saved profile;
                  // the "N years" clause is omitted entirely when it isn't set
                  // yet so the bio never reads "null years".
                  'Dr. $fullName is a compassionate and experienced '
                  '${(specialization == null || specialization!.isEmpty) ? 'specialist' : specialization}'
                  '${(experience != null && experience! > 0) ? ' with $experience years of experience' : ''}. '
                  'Known for accurate diagnosis and patient-first care. Dedicated '
                  'to delivering expert, empathetic, and personalized treatment.',
                ),
              ),
            ),

            CardContainer(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustHeadingText(heading: 'Experience'),
                      InkWell(
                        onTap: () => _editExperience(context),
                        child: const Icon(Icons.edit),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.work_outline,
                          size: 18,
                          color: Color(0xFF3FA5B1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        experience != null
                            ? '$experience year${experience! == 1 ? '' : 's'} of clinical experience'
                            : 'Experience not specified',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF0A3547),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // clinics
            Container(
              width: double.maxFinite,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF0A3547).withValues(alpha: 0.1),
                    offset: const Offset(-3, 0),
                    blurRadius: 18.7,
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: const Color(0x130A3547).withValues(alpha: 0.075),
                    offset: const Offset(3, 2),
                    blurRadius: 18.2,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: clinics == null
                  ? DottedBorder(
                      color: Color(0XFFFFBB39),
                      strokeWidth: 1,
                      dashPattern: [8, 8],
                      borderType: BorderType.RRect,
                      radius: Radius.circular(12),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Clinics',
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.1,
                                    color: Color(0XFF0A3547),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const AddClinicPopup()),
                                  ),
                                  child: const Icon(Icons.add),
                                ),
                              ],
                            ),
                            cust3nameContainer(
                              headingTest: 'Name',
                              subHeading1: 'Time',
                              subHeading2: 'Location',
                              icon: Icons.domain,
                            ),
                          ],
                        ),
                      ),
                    )
                  : Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Clinics',
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.1,
                                  color: Color(0XFF0A3547),
                                ),
                              ),
                              InkWell(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const AddClinicPopup()),
                                ),
                                child: const Icon(Icons.add),
                              ),
                            ],
                          ),
                          ...clinics!.map((clinic) {
                            return cust3nameContainer(
                              headingTest: clinic.name ?? '',
                              subHeading1:
                                  (clinic.from != null && clinic.to != null)
                                  ? "${clinic.from} - ${clinic.to}"
                                  : "",
                              subHeading2: clinic.location ?? '',
                              icon: Icons.domain,
                            );
                          }),
                        ],
                      ),
                    ),
            ),

            // education
            CardContainer(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 10),
                      CustHeadingText(heading: 'Education'),
                      Spacer(),
                      InkWell(
                        onTap: () => _editEducation(context),
                        child: const Icon(Icons.edit),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  cust3nameContainer(
                    headingTest: college ?? '—',
                    subHeading1: qualification ?? '—',
                    subHeading2: '',
                    icon: Icons.landscape,
                  ),
                ],
              ),
            ),

            // licenses
            CardContainer(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 10),
                      CustHeadingText(heading: 'Licenses & certifications'),
                      Spacer(),
                      InkWell(
                        onTap: () => _editLicenses(context),
                        child: const Icon(Icons.edit),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Builder(
                    builder: (_) {
                      final hasReg =
                          (registrationCouncil?.trim().isNotEmpty ?? false) ||
                          (registrationNumber?.trim().isNotEmpty ?? false) ||
                          (registrationYear?.trim().isNotEmpty ?? false);
                      final council =
                          (registrationCouncil?.trim().isNotEmpty ?? false)
                              ? registrationCouncil!.trim()
                              : 'Registration Council';
                      final regParts = <String>[
                        if (registrationNumber?.trim().isNotEmpty ?? false)
                          'Reg. No. ${registrationNumber!.trim()}',
                        if (registrationYear?.trim().isNotEmpty ?? false)
                          'Year ${registrationYear!.trim()}',
                      ];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(width: 20),
                          Container(
                            width: 30,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.verified_user_outlined),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hasReg ? council : 'Certifications',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.3,
                                    letterSpacing: -0.32,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0XFF0A3547),
                                  ),
                                ),
                                Text(
                                  hasReg
                                      ? (regParts.isNotEmpty
                                          ? regParts.join('  •  ')
                                          : 'Registered practitioner')
                                      : 'Tap edit to add registration details',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.4,
                                    letterSpacing: -0.32,
                                    color: Color(0XFF939393),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget cust3nameContainer({headingTest, subHeading1, subHeading2, icon}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: 10),
        Container(
          width: 30,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                headingTest,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.3,
                  letterSpacing: -0.32,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                subHeading1,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.41,
                  letterSpacing: -0.32,
                  color: Color(0XFF939393),
                ),
              ),
              Text(
                subHeading2,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.41,
                  letterSpacing: -0.32,
                  color: Color(0XFF939393),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class CardContainer extends StatelessWidget {
  const CardContainer({
    super.key,
    required this.child,
    this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    required this.color,
  });

  final Widget child;
  final double? height;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Color(0X0a35471a).withValues(alpha: 0.1),
            offset: const Offset(-3, 0),
            blurRadius: 18.7,
            spreadRadius: 0,
          ),
          BoxShadow(
            color: const Color(0x130A3547).withValues(alpha: 0.075),
            offset: const Offset(3, 2),
            blurRadius: 18.2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class CustHeadingText extends StatelessWidget {
  const CustHeadingText({super.key, required this.heading});
  final String heading;

  @override
  Widget build(BuildContext context) {
    return Text(
      heading,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Color(0xFF0A3547),
      ),
    );
  }
}

class CustOrgContainer extends StatelessWidget {
  const CustOrgContainer({
    super.key,
    required this.headingText,
    required this.icon,
  });

  final String headingText;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 17),
      width: 195,
      height: 80,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon),
          ),
          SizedBox(width: 11),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                headingText,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.41,
                  letterSpacing: -0.32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Job title - Part time',
                style: TextStyle(
                  color: Color(0XFF3FA5B1),
                  fontSize: 12,
                  height: 1.41,
                  letterSpacing: -0.32,
                ),
              ),
              Text(
                'May 2023- Present',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.41,
                  letterSpacing: -0.32,
                ),
              ),
              Text('Location', style: TextStyle(fontSize: 13, height: 1.3)),
            ],
          ),
        ],
      ),
    );
  }
}
