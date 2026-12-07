import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';
import 'package:therayu_doctor/utils/util_texts.dart';

import '../pages/screens/onboarding_page.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      final page = _pageController.page?.round() ?? 0;
      if (page != _currentPage) {
        setState(() => _currentPage = page);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _proceed();
    }
  }

  /// After onboarding, go to Home if already signed in, else role selection —
  /// so showing onboarding to a signed-in doctor (once/day) doesn't dead-end.
  Future<void> _proceed() async {
    final token =
        await const FlutterSecureStorage().read(key: 'accessToken');
    if (!mounted) return;
    Navigator.pushReplacementNamed(
        context, (token != null && token.isNotEmpty) ? 'home' : 'role_selector');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          PageView(
            controller: _pageController,
            children: [
              OnboardingPage(
                image: OnboardingImages.onboarding1,
                title: OnboardingTexts.onBoardingTitle1,
                lead: OnboardingTexts.onBoardingLead1,
                subTitle: OnboardingTexts.onBoardingSubtitle1,
              ),
              OnboardingPage(
                image: OnboardingImages.onboarding2,
                title: OnboardingTexts.onBoardingTitle2,
                lead: OnboardingTexts.onBoardingLead2,
                subTitle: OnboardingTexts.onBoardingSubtitle2,
              ),
              OnboardingPage(
                image: OnboardingImages.onboarding3,
                title: OnboardingTexts.onBoardingTitle3,
                lead: OnboardingTexts.onBoardingLead3,
                subTitle: OnboardingTexts.onBoardingSubtitle3,
              ),
            ],
          ),

          // Bottom controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: 3,
                    effect: WormEffect(
                      activeDotColor: Color(primaryColor),
                      dotColor: Color(0xFFD9D9D9),
                      dotHeight: 10,
                      dotWidth: 10,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _handleNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(secondaryColor),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: Color(secondaryColor).withAlpha(100),
                    ),
                    child: Text(
                      _currentPage < 2 ? 'Next' : 'Get Started',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () =>
                        Navigator.pushReplacementNamed(context, 'role_selector'),
                    child: Text.rich(
                      TextSpan(
                        text: 'Already have an account? ',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: Color(0xFF939393),
                        ),
                        children: [
                          TextSpan(
                            text: 'Sign In',
                            style: TextStyle(
                              color: Color(primaryColor),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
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
