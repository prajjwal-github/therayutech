import 'package:flutter/material.dart';
import 'package:therayu_user/utils/responsive.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_user/auth/auth_apis.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/services/token_manager.dart';
import 'package:therayu_user/utils/colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  static const _teal = Color(0xFF239CAE);
  static const _navy = Color(0xFF0A3547);
  static const _grey = Color(0xFF909090);

  // Image assets are fixed; the copy is localized per-locale in build().
  static const _pageImages = [
    'assets/images/onboarding_user_1.png',
    'assets/images/onboarding_user_2.png',
    'assets/images/onboarding_user_3.png',
  ];

  /// Localized page copy for [index], paired with its fixed image asset.
  _OnboardingData _pageData(AppLocalizations t, int index) {
    switch (index) {
      case 0:
        return _OnboardingData(
          imagePath: _pageImages[0],
          title: t.onboard1Title,
          lead: t.onboard1Lead,
          subtitle: t.onboard1Body,
        );
      case 1:
        return _OnboardingData(
          imagePath: _pageImages[1],
          title: t.onboard2Title,
          lead: t.onboard2Lead,
          subtitle: t.onboard2Body,
        );
      default:
        return _OnboardingData(
          imagePath: _pageImages[2],
          title: t.onboard3Title,
          lead: t.onboard3Lead,
          subtitle: t.onboard3Body,
        );
    }
  }

  void _next() {
    if (_currentPage < _pageImages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _proceed();
    }
  }

  void _skip() => _proceed();

  /// After onboarding, go to Home if already signed in, otherwise Login — so
  /// showing onboarding to a logged-in user (once/day) doesn't dead-end at login.
  /// Refresh a stale token first: the onboarding branch bypasses the splash's
  /// validate/refresh, so without this home can load with an expired token and
  /// fail with "could not load data" on the day's first launch.
  Future<void> _proceed() async {
    await TokenManager.instance.refreshIfNeeded();
    final token =
        await const FlutterSecureStorage().read(key: 'accessToken');
    if (token != null && token.isNotEmpty) {
      // Re-sync userId from the token before entering home. The onboarding
      // branch skips the splash's resync, so a leftover userId from a previous
      // session on this device would otherwise fetch another user's data
      // (notifications, home, etc.). requestUserId overwrites it from the JWT.
      await AuthApis().requestUserId(accessToken: token);
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(
        context, (token != null && token.isNotEmpty) ? 'home' : 'login');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Pages
            PageView.builder(
              controller: _controller,
              itemCount: _pageImages.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (_, i) => _OnboardingPage(data: _pageData(t, i)),
            ),

            // Skip button
            if (_currentPage < _pageImages.length - 1)
              Positioned(
                top: 12,
                right: 20,
                child: GestureDetector(
                  onTap: _skip,
                  child: Text(
                    t.onboardSkip,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: _grey,
                    ),
                  ),
                ),
              ),

            // Bottom controls
            Positioned(
              bottom: 32,
              left: 32,
              right: 32,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Dot indicators
                  Row(
                    children: List.generate(_pageImages.length, (i) {
                      final isActive = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 10,
                        width: isActive ? 28 : 10,
                        decoration: BoxDecoration(
                          color: isActive ? _teal : const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      );
                    }),
                  ),

                  // Next / Get Started button
                  GestureDetector(
                    onTap: _next,
                    child: Container(
                      height: 56,
                      width: 56,
                      decoration: const BoxDecoration(
                        color: Color(secondaryColor),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _currentPage == _pageImages.length - 1
                            ? Icons.check
                            : Icons.arrow_forward,
                        color: Colors.white,
                        size: 26,
                      ),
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
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;
  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    final h = context.viewportHeight;
    // The bottom controls are a 56-px button pinned at bottom: 32, so the page
    // has to keep at least that much clear. A flat 15% of the viewport did not
    // on a short one, and the artwork ran underneath the button.
    final double bottomInset = (h * 0.15).clamp(104.0, double.infinity);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, h * 0.06, 24, bottomInset),
      child: Column(
        children: [
          // Image card — soft teal→gold header echoing the brand template.
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x1A46C2CC), Color(0x14EDB13F)],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              padding: const EdgeInsets.all(12),
              child: Image.asset(
                data.imagePath,
                fit: BoxFit.contain,
              ),
            ),
          ),

          SizedBox(height: context.spacing(28)),

          // Text block. Scrollable so a long translation, a large browser font
          // setting or a short viewport shrinks the reading area instead of
          // overflowing the page.
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    data.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      color: _OnboardingScreenState._teal,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    data.lead,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: _OnboardingScreenState._navy,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    data.subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w400,
                      fontSize: 13.5,
                      color: _OnboardingScreenState._grey,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingData {
  final String imagePath;
  final String title;
  final String lead;
  final String subtitle;
  const _OnboardingData({
    required this.imagePath,
    required this.title,
    required this.lead,
    required this.subtitle,
  });
}
