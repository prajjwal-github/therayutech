import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_user/screens/guide_screen.dart';
import 'package:therayu_user/utils/colors.dart';

/// First-open walkthrough: a few full-screen slides that tell the patient where
/// the main features live. Shown once (tracked in secure storage); users can
/// re-read everything anytime via Profile → Support → How to use Therayu.
class FeatureWalkthrough extends StatefulWidget {
  const FeatureWalkthrough({super.key});

  static const _storage = FlutterSecureStorage();
  static const _seenKey = 'feature_walkthrough_v1';

  /// Shows the walkthrough once, after the first frame, if not seen yet.
  static Future<void> showOnce(BuildContext context) async {
    final seen = await _storage.read(key: _seenKey);
    if (seen == 'yes') return;
    if (!context.mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black54,
        pageBuilder: (_, __, ___) => const FeatureWalkthrough(),
      ),
    );
    await _storage.write(key: _seenKey, value: 'yes');
  }

  @override
  State<FeatureWalkthrough> createState() => _FeatureWalkthroughState();
}

class _FeatureWalkthroughState extends State<FeatureWalkthrough> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = <_Slide>[
    _Slide(
      icon: Icons.home_rounded,
      title: 'Your Home',
      body: 'See your next appointment, recovery progress and today\'s '
          'exercises the moment you open the app.',
    ),
    _Slide(
      icon: Icons.search_rounded,
      title: 'Find & book a doctor',
      body: 'Use the Book tab to search doctors, pick a slot (online or '
          'in-person) and pay securely. No slot? Join the waitlist.',
    ),
    _Slide(
      icon: Icons.fitness_center_rounded,
      title: 'Do your exercises',
      body: 'Open Exercise Library for your prescribed exercises and '
          'meditations. Tap "Mark as done" — your doctor sees your progress.',
    ),
    _Slide(
      icon: Icons.person_rounded,
      title: 'Everything in your Profile',
      body: 'Your Profile tab has goals, check-ins, reminders, records, '
          'payments and settings — all in one place.',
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
            // Dots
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
                                builder: (_) => const GuideScreen()),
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
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w700,
              fontSize: 22,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            s.body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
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
