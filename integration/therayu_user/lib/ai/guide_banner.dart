import 'package:flutter/material.dart';

import 'guide_phrases.dart';

/// Large instruction banner over the patient's call screen while the voice
/// guide is on: the same words the guide speaks, in the app language, with an
/// arrow or icon for the direction. Amber while the patient is out of position,
/// green once they are in.
class GuideBanner extends StatelessWidget {
  const GuideBanner({super.key, required this.phrase, required this.language});

  final GuidePhrase phrase;
  final String language;

  @override
  Widget build(BuildContext context) {
    final ready = phrase.isReady;
    final color = ready ? const Color(0xFF2E9E6B) : const Color(0xFFC98A12);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Container(
        key: ValueKey<GuidePhrase>(phrase),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black45, blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Icon(phrase.icon, color: Colors.white, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                phrase.text(language),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
