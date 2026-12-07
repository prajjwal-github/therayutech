import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/guide_screen.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// First-open walkthrough for doctors — a few slides on where things are.
/// Shown once; the full guide stays available under My Profile.
class DoctorFeatureWalkthrough extends StatefulWidget {
  const DoctorFeatureWalkthrough({super.key});

  static const _storage = FlutterSecureStorage();
  static const _seenKey = 'doctor_walkthrough_v1';

  static Future<void> showOnce(BuildContext context) async {
    final seen = await _storage.read(key: _seenKey);
    if (seen == 'yes') return;
    if (!context.mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black54,
        pageBuilder: (_, a, b) => const DoctorFeatureWalkthrough(),
      ),
    );
    await _storage.write(key: _seenKey, value: 'yes');
  }

  @override
  State<DoctorFeatureWalkthrough> createState() =>
      _DoctorFeatureWalkthroughState();
}

class _DoctorFeatureWalkthroughState extends State<DoctorFeatureWalkthrough> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = <_Slide>[
    _Slide(
      icon: Icons.event_available_rounded,
      title: 'Set your availability',
      body: 'Add your online and in-person hours to create bookable slots. '
          'Add holidays or block a break within a day.',
    ),
    _Slide(
      icon: Icons.groups_rounded,
      title: 'See your patients',
      body: 'Open a patient for assessments, treatment plan, prescriptions '
          'and the Progress tab (goals, scores, pain map, SOAP notes).',
    ),
    _Slide(
      icon: Icons.medication_rounded,
      title: 'Prescribe safely',
      body: 'Enter known allergies for a safety warning, and save common '
          'prescriptions as dose templates to reuse.',
    ),
    _Slide(
      icon: Icons.dashboard_rounded,
      title: 'Run your practice',
      body: 'The Caseload dashboard shows active patients, no-show rate, '
          'revenue, follow-ups and your waitlist.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _finish,
                child: const Text('Skip',
                    style: TextStyle(color: Color(0xFF8A8A8A))),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _slideView(_slides[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _page == i ? 22 : 8,
                  decoration: BoxDecoration(
                    color: _page == i
                        ? const Color(secondaryColor)
                        : const Color(0xFFD5DEE0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Row(
                children: [
                  if (isLast)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          _finish();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const DoctorGuideScreen()),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(secondaryColor)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Full guide',
                            style: TextStyle(color: Color(secondaryColor))),
                      ),
                    ),
                  if (isLast) const SizedBox(width: 12),
                  Expanded(
                    flex: isLast ? 1 : 2,
                    child: FilledButton(
                      onPressed: () {
                        if (isLast) {
                          _finish();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          );
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(secondaryColor),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(isLast ? 'Get started' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slideView(_Slide s) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 130,
            width: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(secondaryColor).withValues(alpha: 0.12),
            ),
            child: Icon(s.icon, size: 62, color: const Color(secondaryColor)),
          ),
          const SizedBox(height: 32),
          Text(
            s.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              fontSize: 22,
              color: Color(0xFF0A3547),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            s.body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14.5,
              height: 1.55,
              color: Color(0xFF5A5A5A),
            ),
          ),
        ],
      ),
    );
  }
}

class _Slide {
  final IconData icon;
  final String title;
  final String body;
  const _Slide({required this.icon, required this.title, required this.body});
}
