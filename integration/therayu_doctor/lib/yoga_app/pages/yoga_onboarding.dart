import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'yoga_onborading_page.dart';

class YogaOnboarding extends StatefulWidget {
  const YogaOnboarding({super.key});

  @override
  State<YogaOnboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<YogaOnboarding> {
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
      Navigator.pushReplacementNamed(context, 'role_selector');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        alignment: Alignment.center,
        children: [
          PageView(
            controller: _pageController,
            children: [
              OnboardingPage(
                image: 'assets/images/yoga/onboarding/yoga-onboarding-1.png',
                title: 'Flexible Scheduling & Management',
                subTitle:
                    '"Stay in control, always."\nSet up class timings, reschedule with ease, and keep your calendar organized.',
              ),
              OnboardingPage(
                image: 'assets/images/yoga/onboarding/yoga-onboarding-2.png',
                title: 'Track Growth Effortlessly',
                subTitle:
                    '"Know your students. Grow your impact."\nMonitor enrollments, engagement, earnings, and reviews—all in one place.',
              ),
              OnboardingPage(
                image: 'assets/images/yoga/onboarding/yoga-onboarding-3.png',
                title: 'Welcome to Your Teaching Studio',
                subTitle:
                    '"Share your passion. Inspire a healthier world."\nCreate and share yoga classes online or in person. Build your brand and grow your teaching journey with ease.',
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
                      activeDotColor: const Color(0xFF46C2CC),
                      dotColor: const Color(0xFFD9D9D9),
                      dotHeight: 10,
                      dotWidth: 10,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _handleNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF46C2CC),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: const Color(0xFF46C2CC).withAlpha(100),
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
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: Color(0xFF939393),
                        ),
                        children: [
                          TextSpan(
                            text: 'Sign In',
                            style: const TextStyle(
                              color: Color(0xFF46C2CC),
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
