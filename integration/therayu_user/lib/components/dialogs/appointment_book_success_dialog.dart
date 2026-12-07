import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/utils/colors.dart';

class SuccessDialogContent extends StatelessWidget {
  final Animation<double> animation;

  const SuccessDialogContent({super.key, required this.animation});


  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(0),
        padding: const EdgeInsets.all(32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(60),
            topRight: Radius.circular(60),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            const Text(
              'Appointment Booked\nSuccessfully!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                fontWeight: FontWeight.w700,
                fontSize: 18,
                letterSpacing: -0.32,
              ),
            ),
            const SizedBox(height: 24),

            // Animated Icon with Background SVG and Checkmark SVG
            AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Transform.scale(
                  scale: animation.value,
                  child: Transform.rotate(
                    angle: (1 - animation.value) * 3.14,
                    child: Opacity(
                      opacity: animation.value,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Glow effect
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(activeColor).withAlpha(60),
                                  blurRadius: 40,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                          ),
                          // Background Star SVG
                          SvgPicture.asset(
                            'assets/icons/success_star_background_icon.svg',
                            width: 100,
                            height: 100,
                          ),
                          // Checkmark SVG (animated separately with delay)
                          AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) {
                              final checkDelay =
                                  (animation.value - 0.6).clamp(0.0, 1.0) / 0.4;
                              return Transform.scale(
                                scale: checkDelay,
                                child: Opacity(
                                  opacity: checkDelay,
                                  child: SvgPicture.asset(
                                    'assets/icons/check_icon.svg',
                                    height: 40,
                                    width: 40,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Message
            AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                final messageDelay =
                    (animation.value - 0.3).clamp(0.0, 1.0) / 0.7;
                return Transform.translate(
                  offset: Offset(0, 20 * (1 - messageDelay)),
                  child: Opacity(
                    opacity: messageDelay,
                    child: const Text(
                      "We'll remind you before your scheduled\nsession.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        color: Color(0xFF939393),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.32,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            // Done Button
            AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                final buttonDelay =
                    (animation.value - 0.4).clamp(0.0, 1.0) / 0.6;
                return Transform.translate(
                  offset: Offset(0, 20 * (1 - buttonDelay)),
                  child: Opacity(
                    opacity: buttonDelay,
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context, rootNavigator: true)
                              .pushNamedAndRemoveUntil('home', (_) => false);
                        },
                        style: FilledButton.styleFrom(
                          foregroundColor: const Color(0xFFFFFFFF),
                          backgroundColor: const Color(secondaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          minimumSize: const Size(0, 48),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            fontFamily: "PoppinsRegular",
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
