import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// CR / Figma: the progress-tracking block shown at the bottom of the
/// Ayurvedic and Neurological assessments — "what activity causes the most
/// pain", overall mobility, weekly progress and functional activity.
///
/// These are the same signals the standalone Progressive Assessment captures,
/// so on submit the host screen persists them through the progressive-
/// assessment endpoint (keyed by appointment). Read the values with
/// [ProgressTrackingSectionState.collect] via a [GlobalKey].
class ProgressTrackingSection extends StatefulWidget {
  const ProgressTrackingSection({super.key});

  @override
  State<ProgressTrackingSection> createState() =>
      ProgressTrackingSectionState();
}

class ProgressTrackingSectionState extends State<ProgressTrackingSection> {
  final _painActivity = TextEditingController();
  final _weeklyFocus = TextEditingController();
  double _mobility = 0;
  final Set<String> _improvements = {};
  final Set<String> _functional = {};

  static const _improvementOptions = [
    'Less Pain', 'Better Mobility', 'Better Balance', 'Better Posture',
    'Better Lumbar Control', 'Reduced Stiffness', 'Improved Walking', 'Other',
  ];
  static const _functionalOptions = [
    'Sit to Stand', 'Walking', 'Climbing Stairs', 'Standing for 20 minutes',
    'Need assistance to do Movements / Self care / Exercises',
  ];

  @override
  void dispose() {
    _painActivity.dispose();
    _weeklyFocus.dispose();
    super.dispose();
  }

  /// Values for the progressive-assessment payload. Returns null if the doctor
  /// left the whole block blank (nothing to save).
  Map<String, dynamic>? collect() {
    final empty = _painActivity.text.trim().isEmpty &&
        _weeklyFocus.text.trim().isEmpty &&
        _mobility == 0 &&
        _improvements.isEmpty &&
        _functional.isEmpty;
    if (empty) return null;
    return {
      'painActivity': _painActivity.text.trim(),
      'mobilityToday': _mobility.round(),
      'weeklyFocus': _weeklyFocus.text.trim(),
      'improvements': _improvements.toList(),
      'functionalActivities': _functional.toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('What activity causes the most pain?'),
        _field(_painActivity, 'Enter the details...'),
        const SizedBox(height: 16),

        _title('Mobility'),
        _label('rate your overall mobility today?'),
        Slider(
          value: _mobility,
          min: 0,
          max: 10,
          divisions: 10,
          activeColor: const Color(0xFFEDB13F),
          label: '${_mobility.round()}',
          onChanged: (v) => setState(() => _mobility = v),
        ),
        const SizedBox(height: 8),

        _title('Weekly Progress'),
        _label('What was your main focus this week?'),
        _field(_weeklyFocus, 'Enter the details...'),
        const SizedBox(height: 12),
        _label('What improvement have you noticed this week?'),
        ..._improvementOptions.map((o) => _check(o, _improvements)),
        const SizedBox(height: 16),

        _title('Functional Activity Assessment'),
        ..._functionalOptions.map((o) => _check(o, _functional)),
      ],
    );
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6, top: 4),
        child: Text(t,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: Color(primaryColor))),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 4, top: 4),
        child: Text(t,
            style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 13, color: Color(0xFF0A3547))),
      );

  Widget _field(TextEditingController c, String hint) => TextField(
        controller: c,
        minLines: 1,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0x1AA9A9A9),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none),
        ),
      );

  Widget _check(String label, Set<String> set) {
    final checked = set.contains(label);
    return InkWell(
      onTap: () => setState(() {
        checked ? set.remove(label) : set.add(label);
      }),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(checked ? Icons.check_box : Icons.check_box_outline_blank,
                size: 20,
                color: checked
                    ? const Color(0xFF35A5B1)
                    : const Color(0xFF939393)),
            const SizedBox(width: 8),
            Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 13))),
          ],
        ),
      ),
    );
  }
}
