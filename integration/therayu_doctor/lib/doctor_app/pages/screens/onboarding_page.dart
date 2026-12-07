import 'package:flutter/material.dart';

import 'package:therayu_doctor/utils/responsive.dart';

import '../../components/custom_clipper.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.image,
    required this.title,
    required this.subTitle,
    this.lead,
  });

  final String image, title, subTitle;

  /// Optional bold navy sub-headline shown between the title and the body.
  final String? lead;

  @override
  Widget build(BuildContext context) {
    // The hero used to be a hard 393 px, which together with the copy and the
    // 120-px gap left for the bottom controls came to more than a mobile
    // browser's viewport -- so the subtitle was clipped. It now tracks the
    // viewport, and ViewportScrollView lets the page scroll if it still
    // doesn't fit (landscape phones, very short windows).
    final double heroHeight =
        (context.viewportHeight * 0.45).clamp(220.0, 393.0);
    return ViewportScrollView(
      intrinsic: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            children: [
              ClipPath(
                clipper: Clipper1(),
                child: Container(
                  height: heroHeight,
                  width: double.maxFinite,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: FractionalOffset.centerRight,
                      colors: [Color(0XFF239CAE), Color(0XFF46C2CC)],
                    ),
                  ),
                ),
              ),
              ClipPath(
                clipper: Clipper1(),
                child: Image(
                  height: heroHeight,
                  image: AssetImage(image),
                  fit: BoxFit.contain,
                ),
              ),
              ClipPath(
                clipper: Clipper2(),
                child: Container(
                  height: heroHeight,
                  width: double.maxFinite,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0XFFEDB13F),
                        Color(0XFFF8CF5F),
                        Color(0XFFEEB240),
                      ],
                      // stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.spacing(64, shortFactor: 0.4)),
          Padding(
            padding: const EdgeInsets.only(left: 38, right: 38),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                color: Color(0XFF239CAE),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          if (lead != null && lead!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 38, right: 38),
              child: Text(
                lead!,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0XFF0A3547),
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(left: 38, right: 38),
            child: Text(
              subTitle,
              style: TextStyle(
                fontSize: 13.5,
                color: Color(0XFF909090),
                fontWeight: FontWeight.w500,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Clearance for the bottom controls stack (indicator + button + link).
          SizedBox(height: context.spacing(120, shortFactor: 0.75)),
          Spacer(),
        ],
      ),
    );
  }
}
