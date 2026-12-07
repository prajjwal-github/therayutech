import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_user/utils/colors.dart';

class ConsentScreen extends StatefulWidget {
  final Widget child;
  const ConsentScreen({super.key, required this.child});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  static const _storage = FlutterSecureStorage();
  static const _key = 'dpdpa_consent_v1';

  bool _loading = true;
  bool _needsConsent = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final v = await _storage.read(key: _key);
    if (mounted) setState(() { _loading = false; _needsConsent = v == null; });
  }

  Future<void> _accept() async {
    await _storage.write(key: _key, value: 'accepted');
    if (mounted) setState(() => _needsConsent = false);
  }

  void _decline() => _showDeclineSheet();

  void _showDeclineSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Without consent, you cannot use Therayu.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () { Navigator.pop(context); _accept(); },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(secondaryColor),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Accept & Continue'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!_needsConsent) return widget.child;
    return _ConsentPage(onAccept: _accept, onDecline: _decline);
  }
}

class _ConsentPage extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  const _ConsentPage({required this.onAccept, required this.onDecline});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(secondaryColor).withAlpha(26),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shield_outlined,
                    color: Color(secondaryColor), size: 28),
              ),
              const SizedBox(height: 20),
              const Text(
                'Your Privacy Matters',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(primaryColor),
                  fontFamily: 'PoppinsRegular',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'In compliance with India\'s Digital Personal Data Protection Act 2023 (DPDPA), '
                'we need your consent before collecting and processing your personal data.',
                style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
              ),
              const SizedBox(height: 24),
              _ConsentPoint(
                icon: Icons.person_outline,
                title: 'Personal Information',
                body: 'Name, date of birth, gender, and contact details for your health profile.',
              ),
              _ConsentPoint(
                icon: Icons.medical_services_outlined,
                title: 'Health Data',
                body: 'Appointments, prescriptions, assessments, and progress logs.',
              ),
              _ConsentPoint(
                icon: Icons.lock_outline,
                title: 'Data Security',
                body: 'Your data is encrypted and never sold to third parties.',
              ),
              _ConsentPoint(
                icon: Icons.delete_outline,
                title: 'Right to Erasure',
                body: 'You can request deletion of your data at any time via Settings.',
              ),
              const Spacer(),
              FilledButton(
                onPressed: onAccept,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(secondaryColor),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text(
                  'I Agree & Continue',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'PoppinsRegular'),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: onDecline,
                  child: const Text(
                    'Decline',
                    style: TextStyle(
                        color: Colors.grey,
                        fontFamily: 'PoppinsRegular',
                        fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentPoint extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _ConsentPoint({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(secondaryColor).withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(secondaryColor), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(primaryColor),
                        fontFamily: 'PoppinsRegular')),
                const SizedBox(height: 2),
                Text(body,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
