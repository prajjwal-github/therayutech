import 'package:flutter/material.dart';

import 'package:therayu_doctor/utils/responsive.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.image,
    required this.title,
    required this.subTitle,
  });

  final String image, title, subTitle;

  @override
  Widget build(BuildContext context) {
    // Hero + copy used to add up to more than a mobile browser's viewport, so
    // the subtitle was clipped. The hero tracks the viewport now, and the page
    // scrolls if it still doesn't fit.
    final double heroHeight =
        (context.viewportHeight * 0.45).clamp(220.0, 393.0);
    return ViewportScrollView(
      intrinsic: true,
      child: Column(
        children: [
          // Direct Image Display without ClipPath
          Container(
            height: heroHeight,
            width: double.maxFinite,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF239CAE),
                  Color(0xFF46C2CC),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(0),
                bottomRight: Radius.circular(0),
              ),
            ),
            child: Stack(
              children: [
                // Main yoga image
                Positioned.fill(
                  child: Image.asset(
                    image,
                    fit: BoxFit.cover,
                    width: double.maxFinite,
                  ),
                ),
                // Yellow accent overlay (bottom right corner)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFEDB13F),
                          Color(0xFFF8CF5F),
                        ],
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(300),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        
          SizedBox(height: context.spacing(80, shortFactor: 0.4)),
        
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 38),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 22,
                color: Color(0xFF46C2CC),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        
          SizedBox(height: 16),
        
          // Subtitle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 38),
            child: Text(
              subTitle,
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF6B6B6B),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        
          // Clearance for the bottom controls.
          SizedBox(height: context.spacing(96, shortFactor: 0.75)),
          Spacer(),
        ],
      ),
    );
  }
}