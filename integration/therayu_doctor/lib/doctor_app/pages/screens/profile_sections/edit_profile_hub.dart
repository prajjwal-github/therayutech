
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/bank_section.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/clinics_section.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/personal_section.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/professional_section.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/registration_section.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/login_method_screen.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Take or choose a photo and upload it as the doctor's profile picture.
Future<void> _changeDoctorPhoto(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined,
                color: Color(secondaryColor)),
            title: const Text('Take photo',
                style: TextStyle(fontFamily: 'Poppins')),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined,
                color: Color(secondaryColor)),
            title: const Text('Choose from gallery',
                style: TextStyle(fontFamily: 'Poppins')),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (source == null || !context.mounted) return;
  final picked = await ImagePicker().pickImage(source: source, imageQuality: 70);
  if (picked == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(const SnackBar(content: Text('Uploading photo…')));
  try {
    final ok = await DoctorServices().updateProfilePic(picked);
    messenger.showSnackBar(SnackBar(
        content: Text(ok
            ? 'Profile photo updated.'
            : 'Could not update photo. Please try again.')));
  } catch (_) {
    messenger.showSnackBar(const SnackBar(
        content: Text('Could not update photo. Please try again.')));
  }
}

/// CR1 — Edit Profile hub. Every part of the doctor profile is editable from
/// here, split into focused sections. Each section saves independently (the
/// API omits null fields, so one section never overwrites another).
///
/// Mobile number is intentionally NOT editable: it is the login identity.
class EditProfileHub extends StatelessWidget {
  const EditProfileHub({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text('Edit Profile',
            style: TextStyle(
                color: Color(primaryColor),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          // Profile photo — pick + upload directly.
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: const Icon(Icons.camera_alt_outlined,
                  color: Color(0xFF35A5B1)),
              title: const Text('Profile Photo',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Color(primaryColor))),
              subtitle: const Text('Tap to change your profile picture',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: Color(0xFF939393))),
              trailing:
                  const Icon(Icons.chevron_right, color: Color(0xFF939393)),
              onTap: () => _changeDoctorPhoto(context),
            ),
          ),
          _row(
            context,
            icon: Icons.person_outline,
            title: 'Personal Details',
            subtitle: 'Name, date of birth, gender, languages, about',
            page: const PersonalSection(),
          ),
          _row(
            context,
            icon: Icons.school_outlined,
            title: 'Professional Details',
            subtitle: 'Qualification, speciality, college, experience, PAN',
            page: const ProfessionalSection(),
          ),
          _row(
            context,
            icon: Icons.verified_outlined,
            title: 'Registration Details',
            subtitle: 'Council registration number, council, year',
            page: const RegistrationSection(),
          ),
          _row(
            context,
            icon: Icons.account_balance_outlined,
            title: 'Bank Details',
            subtitle: 'Account holder, account number, IFSC',
            page: const BankSection(),
          ),
          _row(
            context,
            icon: Icons.local_hospital_outlined,
            title: 'Clinics',
            subtitle: 'Add or update your practice locations',
            page: const ClinicsSection(),
          ),
          _row(
            context,
            icon: Icons.lock_outline,
            title: 'Login Method',
            subtitle: 'Choose mobile or email OTP to sign in',
            page: const LoginMethodScreen(),
          ),
          const SizedBox(height: 8),
          // Mobile number — shown for context, deliberately not editable.
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: Color(0xFF939393), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Mobile Number',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              color: Color(0xFF6F7482))),
                      SizedBox(height: 2),
                      Text(
                        'Used to sign in — contact support to change it.',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: Color(0xFF939393)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? page,
    String? routeName,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Icon(icon, color: const Color(0xFF35A5B1)),
        title: Text(title,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: Color(primaryColor))),
        subtitle: Text(subtitle,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: Color(0xFF939393))),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF939393)),
        onTap: () {
          if (page != null) {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
          } else if (routeName != null) {
            Navigator.of(context).pushNamed(routeName);
          }
        },
      ),
    );
  }
}
