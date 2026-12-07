
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/components/custom_clipper.dart';

Future<void> _shareProfile(
    BuildContext context, String name, String specialisation, int? drId) async {
  const storeLink =
      'https://play.google.com/store/apps/details?id=com.therayu.user';
  // The doctor's unique link — opens THIS doctor in the Therayu app (deep link)
  // or the web page if the app isn't installed. Without it, recipients could
  // only download the app, not find this specific doctor.
  final profileLink =
      drId != null ? 'https://therayu.com/dr/$drId' : storeLink;
  final specPart = specialisation.trim().isEmpty ? '' : ' ($specialisation)';
  final msg =
      'Consult Dr. $name$specPart on Therayu – India\'s trusted health platform.\n\n'
      'View profile & book: $profileLink\n'
      'Get the app: $storeLink';

  // Native share sheet (WhatsApp, SMS, email, etc. — user's choice).
  await SharePlus.instance.share(
    ShareParams(text: msg, subject: 'Dr. $name on Therayu'),
  );
}

/// Pick a new profile photo, upload it, and reload the profile so it shows.
Future<void> _changePhoto(BuildContext context) async {
  final picked = await ImagePicker()
      .pickImage(source: ImageSource.gallery, imageQuality: 70);
  if (picked == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final bloc = context.read<PhysioProfileBloc>();
  messenger.showSnackBar(
      const SnackBar(content: Text('Uploading photo…')));
  try {
    final ok = await DoctorServices().updateProfilePic(picked);
    if (ok) {
      bloc.add(LoadPhysioProfile());
      messenger.showSnackBar(
          const SnackBar(content: Text('Profile photo updated.')));
    } else {
      messenger.showSnackBar(const SnackBar(
          content: Text('Could not update photo. Please try again.')));
    }
  } catch (_) {
    messenger.showSnackBar(const SnackBar(
        content: Text('Could not update photo. Please try again.')));
  }
}

class ExpandedProfileCard extends StatelessWidget {
  final String name, specialisation, email, profilePicUrl;
  final String? city;
  final int? drId;
  const ExpandedProfileCard({
    super.key,
    required this.name,
    required this.specialisation,
    required this.city,
    required this.email,
    required this.profilePicUrl,
    this.drId,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Stack(
        children: [
          ClipPath(
            clipper: SemiCircleClipper(),
            child: Container(
              alignment: Alignment.topCenter,
              padding: EdgeInsets.only(top: 20),
              height: 189,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7AC4D4), Color(0XFF52AFBD)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'Edit profile',
                    // Reload the profile on return so edits (experience, etc.)
                    // show immediately instead of the stale cached values.
                    onPressed: () async {
                      // Push on the ROOT navigator — the profile lives inside a
                      // bottom-nav tab navigator that doesn't know the
                      // 'edit_profile' route, so a plain pushNamed silently
                      // failed (the pencil "did nothing"). Reload on return so
                      // edits show immediately.
                      await Navigator.of(context, rootNavigator: true)
                          .pushNamed('edit_profile');
                      if (context.mounted) {
                        context
                            .read<PhysioProfileBloc>()
                            .add(LoadPhysioProfile());
                      }
                    },
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    onPressed: () =>
                        _shareProfile(context, name, specialisation, drId),
                    icon: const Icon(Icons.share),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        "settings",
                      );
                    },
                    icon: Icon(Icons.menu),
                  ),
                ],
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 60),
              Stack(
                children: [
                  Container(
                    width: 144,
                    height: 144,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0XFF3FA5B1),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: profilePicUrl.isEmpty
                        ? Image.asset(
                            'assets/images/dr_profile_image2.png',
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            // The backend now always resolves this to a
                            // publicly-reachable URL (resolveUrl() swaps out
                            // the internal storage host server-side), so no
                            // client-side host rewriting is needed here.
                            profilePicUrl,
                            errorBuilder: (context, error, stackTrace) {
                              debugPrint("Error while fetching image : $error");
                              return Image.asset(
                                'assets/images/dr_profile_image2.png',
                                fit: BoxFit.cover,
                              );
                            },
                          ),
                  ),
                  // Tap to change the profile photo.
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: GestureDetector(
                      onTap: () => _changePhoto(context),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF0A3547),
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                name,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  specialisation,
                  style: TextStyle(
                    color: Color(0XFF3FA5B1),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              city == null || city!.isEmpty
                  ? Row()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on, color: Color(0XFF3FA5B1)),
                        SizedBox(width: 4),
                        Text(
                          city!,
                          style: TextStyle(
                            color: Color(0XFF3FA5B1),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
              Text(
                email,
                style: TextStyle(
                  color: Color(0XFF3FA5B1),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
