import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/pages/screens/notifications_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/documents_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/guide_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/signature_settings_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/subscription_screen.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  final _storage = const FlutterSecureStorage();
  String _name = '';
  String _email = '';
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _loadIdentity();
  }

  Future<void> _loadIdentity() async {
    final name = await _storage.read(key: 'fullName') ??
        await _storage.read(key: 'doctorName') ??
        'Doctor';
    final email =
        await _storage.read(key: 'email') ?? await _storage.read(key: 'doctorEmail') ?? '';
    if (mounted) setState(() { _name = name; _email = email; });
    // Pull the live profile photo (a presigned URL) so this page shows the
    // doctor's actual picture instead of the hardcoded placeholder asset.
    try {
      final profile = await DoctorServices().getDoctorProfile();
      if (mounted && (profile.profilePic ?? '').isNotEmpty) {
        setState(() {
          _photoUrl = profile.profilePic;
          if (_name.isEmpty || _name == 'Doctor') {
            _name = profile.fullName ?? _name;
          }
          if (_email.isEmpty) _email = profile.email ?? _email;
        });
      }
    } catch (_) {
      // Best-effort; keep the placeholder if the profile can't be fetched.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: const Color(0xFFE6F0F2),
                  backgroundImage: (_photoUrl != null && _photoUrl!.isNotEmpty)
                      ? NetworkImage(_photoUrl!) as ImageProvider
                      : const AssetImage(
                          'assets/images/doctor_profile_image.jpg'),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name.isEmpty ? 'Doctor' : _name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _email,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),

            _buildMenuItem(
              icon: Icons.person_outline,
              title: "My Profile",
              onTap: () => Navigator.of(context, rootNavigator: true)
                  .pushNamed('doctor_profile'),
            ),
            _buildMenuItem(
              icon: Icons.edit_outlined,
              title: "Edit Profile",
              onTap: () => Navigator.of(context, rootNavigator: true)
                  .pushNamed('edit_profile'),
            ),
            _buildMenuItem(
              icon: Icons.workspace_premium_outlined,
              title: "Subscription",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
              ),
            ),
            _buildMenuItem(
              icon: Icons.notifications_none,
              title: "Notifications",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const DoctorNotificationsScreen()),
              ),
            ),
            _buildMenuItem(
              icon: Icons.folder_shared_outlined,
              title: "Documents",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DocumentsScreen()),
              ),
            ),
            _buildMenuItem(
              icon: Icons.draw_outlined,
              title: "Signature & Stamp",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const SignatureSettingsScreen()),
              ),
            ),
            _buildMenuItem(
              icon: Icons.menu_book_outlined,
              title: "How to use Therayu",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DoctorGuideScreen()),
              ),
            ),
            _buildMenuItem(
              icon: Icons.info_outline,
              title: "About App",
              onTap: () => _showAboutDialog(context),
            ),
            _buildMenuItem(
              icon: Icons.phone_in_talk_outlined,
              title: "Help Center",
              onTap: () async {
                final uri = Uri(scheme: 'mailto', path: 'support@therayu.com',
                    query: 'subject=Doctor App Support');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Contact us at support@therayu.com')),
                    );
                  }
                }
              },
            ),
            _buildMenuItem(
              icon: Icons.star_border,
              title: "Rate Us",
              onTap: () async {
                // Replace with actual Play Store / App Store ID when published
                const url = 'https://play.google.com/store/apps/details?id=com.therayu.doctor';
                final uri = Uri.parse(url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Could not open store')),
                    );
                  }
                }
              },
            ),
            const Spacer(),
            _buildMenuItem(
              icon: Icons.logout,
              title: "Log Out",
              onTap: () async {
                final nav = Navigator.of(context, rootNavigator: true);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Log Out'),
                    content: const Text('Are you sure you want to log out?'),
                    actions: [
                      TextButton(
                        onPressed: () => nav.pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => nav.pop(true),
                        child: const Text('Log Out',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;

                // Invalidate refresh token on the backend (best-effort)
                final String? doctorId = await _storage.read(key: 'doctorId');
                if (doctorId != null) {
                  try {
                    await http
                        .delete(Uri.parse(
                            '$adminServerIP/admin/auth/logout/$doctorId'))
                        .timeout(const Duration(seconds: 10));
                  } catch (e) {
                    debugPrint('Server logout call failed (proceeding anyway): $e');
                  }
                }

                await _storage.deleteAll();
                if (context.mounted) {
                  Navigator.of(context, rootNavigator: true)
                      .pushNamedAndRemoveUntil(
                          'onboarding', (Route<dynamic> route) => false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    // Custom dialog instead of showAboutDialog so it doesn't include Flutter's
    // built-in "VIEW LICENSES" button (open-source licenses page).
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Therayu Doctor'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version 1.0.0'),
            SizedBox(height: 8),
            Text('© 2025 Therayu Medtech'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0XFFF1F1F1),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(icon, color: Colors.black87, size: 20),
            ),
            const SizedBox(width: 16),
            Text(title, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
