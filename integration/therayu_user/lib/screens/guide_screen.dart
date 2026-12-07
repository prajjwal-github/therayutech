import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

/// A simple, static "How to use Therayu" guide — collapsible sections that
/// explain every feature step by step, so patients know what each setting does.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  static const _sections = <_GuideSection>[
    _GuideSection(
      icon: Icons.rocket_launch_outlined,
      title: 'Getting started',
      steps: [
        'Log in with your phone number and the OTP we send you.',
        'Complete your profile — name, age, gender and any medical history.',
        'Your Home screen shows your next appointment, progress and exercises.',
      ],
    ),
    _GuideSection(
      icon: Icons.event_available_outlined,
      title: 'Booking an appointment',
      steps: [
        'Search or browse doctors, then open a doctor to see details.',
        'Pick a date and an available slot (Online or In-person).',
        'Pay securely to confirm.',
        "If a slot is full, tap 'Join waitlist' — we'll notify you when one opens.",
        'After booking you can choose to repeat it weekly (you pay per visit).',
      ],
    ),
    _GuideSection(
      icon: Icons.fitness_center_outlined,
      title: 'Exercises & meditation',
      steps: [
        'Open Exercises & Meditation from the home screen.',
        'My Exercises: what your doctor prescribed — tap "Start guided session" for a timer.',
        'My Meditations: breathing and relaxation your doctor assigned.',
        'Tap "Mark as done" when finished — your doctor sees your progress.',
        'Always follow your doctor\'s instructions for each exercise.',
      ],
    ),
    _GuideSection(
      icon: Icons.notifications_active_outlined,
      title: 'Reminders',
      steps: [
        'Pill Reminder: add your medicines and set a daily time.',
        'Exercise reminder: set automatically once your doctor assigns exercises.',
        'Appointment reminders arrive 15 and 5 minutes before your visit.',
        'A follow-up nudge reminds you to book your next session.',
        'Turn any of these on/off under Notifications in your profile.',
      ],
    ),
    _GuideSection(
      icon: Icons.chat_bubble_outline_rounded,
      title: 'Staying in touch with your doctor',
      steps: [
        'Message My Doctor: chat between visits.',
        'Weekly Check-in: report your pain and symptoms.',
        'My Goals: see the recovery targets your doctor set.',
        'After an exercise you can tell your doctor how it felt.',
      ],
    ),
    _GuideSection(
      icon: Icons.folder_shared_outlined,
      title: 'Your records',
      steps: [
        'My Assessments: view your physiotherapy / Ayurveda reports.',
        'Progress Photos: add photos over time to track improvement.',
        'Payment History: tap any transaction to see or copy the receipt.',
        'Treatment Consent: review and sign your consent form.',
      ],
    ),
    _GuideSection(
      icon: Icons.settings_outlined,
      title: 'Settings',
      steps: [
        'Everything is on your Profile page — tap a section to expand it.',
        'Notifications: choose which reminders you receive.',
        'Language: pick your preferred language.',
        'Account: About, Privacy Policy, Terms and Log Out.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text(
          'How to use Therayu',
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(secondaryColor).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Color(secondaryColor)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'New here? Tap any section below to learn how it works.',
                    style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 13,
                        color: Color(primaryColor)),
                  ),
                ),
              ],
            ),
          ),
          ..._sections.map((s) => _GuideCard(section: s)),
        ],
      ),
    );
  }
}

class _GuideSection {
  final IconData icon;
  final String title;
  final List<String> steps;
  const _GuideSection(
      {required this.icon, required this.title, required this.steps});
}

class _GuideCard extends StatelessWidget {
  final _GuideSection section;
  const _GuideCard({required this.section});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          leading: Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: const Color(secondaryColor).withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(section.icon,
                size: 19, color: const Color(secondaryColor)),
          ),
          title: Text(
            section.title,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w600,
              fontSize: 14.5,
              color: Color(primaryColor),
            ),
          ),
          children: section.steps
              .asMap()
              .entries
              .map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 20,
                          width: 20,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Color(secondaryColor),
                            shape: BoxShape.circle,
                          ),
                          child: Text('${e.key + 1}',
                              style: const TextStyle(
                                  fontFamily: 'PoppinsRegular',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            e.value,
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 13,
                              height: 1.45,
                              color: Color(0xFF3A3A3A)),
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }
}
