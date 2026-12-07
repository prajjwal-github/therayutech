import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/utils/colors.dart';

/// Curated do's & don'ts for common physiotherapy conditions.
/// Static, reviewed guidance — general education, not personal medical advice.
class _Condition {
  final String name;
  final String overview;
  final List<String> dos;
  final List<String> donts;
  final List<String> seekHelp;
  const _Condition({
    required this.name,
    required this.overview,
    required this.dos,
    required this.donts,
    required this.seekHelp,
  });
}

const List<_Condition> _conditions = [
  _Condition(
    name: 'Low Back Pain',
    overview:
        'Pain in the lower back, often from muscle strain or poor posture. '
        'Most cases improve with gentle movement and time.',
    dos: [
      'Keep moving with gentle walks and prescribed exercises',
      'Maintain good posture when sitting and lifting',
      'Use a firm, supportive mattress',
      'Apply heat to relax tight muscles',
    ],
    donts: [
      "Don't stay in bed for long periods",
      "Don't lift heavy objects by bending your back",
      "Don't sit for hours without breaks",
    ],
    seekHelp: [
      'Numbness or weakness in the legs',
      'Loss of bladder or bowel control',
      'Pain after a fall or injury',
    ],
  ),
  _Condition(
    name: 'Neck Pain',
    overview:
        'Stiffness or pain in the neck, commonly from screen use and posture. '
        'Gentle range-of-motion exercises usually help.',
    dos: [
      'Take regular breaks from screens',
      'Keep your screen at eye level',
      'Do gentle neck stretches as advised',
      'Sleep with a supportive pillow',
    ],
    donts: [
      "Don't cradle the phone between ear and shoulder",
      "Don't make sudden jerky neck movements",
      "Don't stay in one position too long",
    ],
    seekHelp: [
      'Pain radiating down the arm with numbness',
      'Severe headache with neck stiffness',
      'Weakness or clumsiness in the hands',
    ],
  ),
  _Condition(
    name: 'Knee Pain / Osteoarthritis',
    overview:
        'Joint pain and stiffness, often worse with activity. Strengthening '
        'the muscles around the knee reduces load on the joint.',
    dos: [
      'Strengthen thigh (quadriceps) muscles as prescribed',
      'Maintain a healthy weight',
      'Choose low-impact activity like cycling or swimming',
      'Use supportive footwear',
    ],
    donts: [
      "Don't do deep squats or high-impact jumping without advice",
      "Don't ignore swelling",
      "Don't stay completely inactive",
    ],
    seekHelp: [
      'Knee gives way or locks',
      'Severe swelling, redness or warmth',
      'Unable to bear weight',
    ],
  ),
  _Condition(
    name: 'Frozen Shoulder',
    overview:
        'Gradual stiffness and pain limiting shoulder movement. Recovery is '
        'slow but steady with regular gentle mobility work.',
    dos: [
      'Do prescribed pendulum and stretching exercises daily',
      'Apply heat before exercising',
      'Keep the shoulder gently active within comfort',
    ],
    donts: [
      "Don't force movement into sharp pain",
      "Don't keep the arm completely still for long",
      "Don't lift heavy loads with the affected arm",
    ],
    seekHelp: [
      'Sudden loss of movement after injury',
      'Severe unrelenting night pain',
    ],
  ),
  _Condition(
    name: 'Post-Stroke Rehabilitation',
    overview:
        'Recovery of movement and function after a stroke. Consistent, '
        'supervised practice drives the best recovery.',
    dos: [
      'Follow your therapist\'s exercise plan every day',
      'Practise safe transfers and walking with support',
      'Ask a family member to assist when needed',
    ],
    donts: [
      "Don't exercise alone if you're unsteady",
      "Don't skip rest — fatigue slows recovery",
      "Don't push into dizziness",
    ],
    seekHelp: [
      'Sudden new weakness, drooping face or slurred speech',
      'Severe headache or confusion',
      'A fall causing injury',
    ],
  ),
  _Condition(
    name: 'Sciatica',
    overview:
        'Pain radiating from the lower back down the leg along the sciatic '
        'nerve. Nerve-gliding and core exercises often help.',
    dos: [
      'Keep gently active',
      'Do nerve-mobility exercises as prescribed',
      'Use heat or cold for comfort',
    ],
    donts: [
      "Don't sit for long stretches",
      "Don't do heavy lifting or twisting",
      "Don't rest completely in bed",
    ],
    seekHelp: [
      'Numbness around the groin or inner thighs',
      'Loss of bladder or bowel control',
      'Progressive leg weakness',
    ],
  ),
];

class ConditionEducationScreen extends StatefulWidget {
  const ConditionEducationScreen({super.key});

  @override
  State<ConditionEducationScreen> createState() =>
      _ConditionEducationScreenState();
}

class _ConditionEducationScreenState extends State<ConditionEducationScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final filtered = _query.isEmpty
        ? _conditions
        : _conditions
            .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: Text(
          t.rowUnderstandCondition,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: t.searchCondition,
                hintStyle: TextStyle(
                    fontSize: 13, color: Colors.grey.shade400),
                prefixIcon:
                    const Icon(Icons.search, color: Color(secondaryColor)),
                filled: true,
                fillColor: const Color(0xFFF5F7F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Red-flag / urgent-care warning (always visible).
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDECEC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF5B7B7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.emergency_outlined,
                              color: Color(0xFFC62828), size: 20),
                          const SizedBox(width: 8),
                          Text(t.seekUrgentCare,
                              style: const TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: Color(0xFFC62828),
                              )),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const _RedFlagLine('Chest pain, breathlessness or fainting'),
                      const _RedFlagLine('Sudden severe weakness, numbness or slurred speech'),
                      const _RedFlagLine('Loss of bladder or bowel control'),
                      const _RedFlagLine('Severe pain after a fall or injury'),
                      const _RedFlagLine('High fever with a hot, swollen joint'),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFD8A8)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: Color(0xFFE8842B), size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t.conditionDisclaimer,
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 12,
                            height: 1.45,
                            color: Color(0xFF8A5A16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ...filtered.map((c) => _ConditionCard(c)),
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(t.noMatchingCondition,
                          style: const TextStyle(color: Colors.grey)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RedFlagLine extends StatelessWidget {
  final String text;
  const _RedFlagLine(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ',
              style: TextStyle(fontSize: 13, color: Color(0xFF7A2E2E))),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 12.5,
                height: 1.4,
                color: Color(0xFF7A2E2E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConditionCard extends StatelessWidget {
  final _Condition c;
  const _ConditionCard(this.c);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
              color: Color(0x120A3547), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(
            c.name,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: Color(primaryColor),
            ),
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                c.overview,
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 13,
                  height: 1.5,
                  color: Color(0xFF5A5A5A),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _bullets(AppLocalizations.of(context).condDo, c.dos,
                const Color(0xFF2E7D32), Icons.check_circle_outline),
            const SizedBox(height: 12),
            _bullets(AppLocalizations.of(context).condDont, c.donts,
                const Color(0xFFC62828), Icons.cancel_outlined),
            const SizedBox(height: 12),
            _bullets(AppLocalizations.of(context).condSeekHelp, c.seekHelp,
                const Color(0xFFE8842B), Icons.warning_amber_rounded),
          ],
        ),
      ),
    );
  }

  Widget _bullets(
      String heading, List<String> items, Color color, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              heading,
              style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...items.map(
          (t) => Padding(
            padding: const EdgeInsets.only(left: 24, bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('•  ',
                    style: TextStyle(fontSize: 13, color: Color(0xFF5A5A5A))),
                Expanded(
                  child: Text(
                    t,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 13,
                      height: 1.4,
                      color: Color(0xFF3A3A3A),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
