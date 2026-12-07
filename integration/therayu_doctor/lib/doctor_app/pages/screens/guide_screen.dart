import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Static "How to use Therayu (Doctor)" guide — collapsible sections that walk
/// a doctor through every part of the app.
class DoctorGuideScreen extends StatelessWidget {
  const DoctorGuideScreen({super.key});

  static const _sections = <_GuideSection>[
    _GuideSection(
      icon: Icons.person_outline,
      title: 'Set up your profile',
      steps: [
        'Complete your profile: qualification, fees, clinics and bank details.',
        'Add a signature under "Signature & Stamp" — it appears on every PDF.',
        'Specialisation is optional.',
      ],
    ),
    _GuideSection(
      icon: Icons.event_note_outlined,
      title: 'Availability & breaks',
      steps: [
        'Set your online and in-person (offline) hours — these create bookable slots.',
        'Toggle online/offline on the dashboard.',
        'Add a Holiday for full days, or a "Time block" for a break within a day.',
        'Blocked times disappear from patients\' booking screens automatically.',
      ],
    ),
    _GuideSection(
      icon: Icons.videocam_outlined,
      title: 'Consultations',
      steps: [
        'Open Upcoming Appointments — filter by date with the calendar.',
        'Start a video call or chat from the appointment.',
        'Mark the appointment complete when finished.',
        "If a patient cancels, you'll see the reason on the card.",
      ],
    ),
    _GuideSection(
      icon: Icons.assignment_outlined,
      title: 'Assess & prescribe',
      steps: [
        'From a patient, run a Clinical / Neuro / Community / Ayurvedic assessment.',
        'Attach clinical photos from the Progress tab.',
        'Prescribe medicines — enter known allergies to get a safety warning.',
        'Save common prescriptions as dose templates for reuse.',
        'Create custom exercises/meditations with the + in the Exercise Library.',
      ],
    ),
    _GuideSection(
      icon: Icons.insights_outlined,
      title: 'Track progress',
      steps: [
        'Progress tab shows pain trend, mobility and adherence %.',
        'Set measurable Goals and record Outcome Scores (Oswestry/NDI/LEFS).',
        'Mark pain on the Pain Map and add SOAP notes (with templates).',
        'See the patient\'s between-visit check-ins and consent status.',
      ],
    ),
    _GuideSection(
      icon: Icons.dashboard_outlined,
      title: 'Run your practice',
      steps: [
        'Caseload dashboard: active patients, weekly load, no-show rate, revenue.',
        '"Needs follow-up" lists patients seen before with nothing booked next.',
        'Waitlist (top-right of Caseload): patients waiting for a slot.',
        'Share reports and prescriptions as signed PDFs.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0A3547),
        title: const Text(
          'How to use Therayu',
          style: TextStyle(
              fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600),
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
                    'Tap any section to learn how that part of the app works.',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: Color(0xFF0A3547)),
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
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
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
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 14.5,
              color: Color(0xFF0A3547),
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
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            e.value,
                            style: const TextStyle(
                                fontFamily: 'Poppins',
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
