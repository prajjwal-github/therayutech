import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class ConsultationPreferencesScreen extends StatefulWidget {
  const ConsultationPreferencesScreen({super.key});

  @override
  State<ConsultationPreferencesScreen> createState() =>
      _ConsultationPreferencesScreenState();
}

class _ConsultationPreferencesScreenState
    extends State<ConsultationPreferencesScreen> {
  String _preferredMode = 'Video';
  String _preferredTiming = 'Morning';
  String _preferredLanguage = 'English';
  bool _autoBookFollowUp = false;
  bool _doctorReminders = true;

  static const _modes = ['Video', 'In-Person', 'Both'];
  static const _timings = ['Morning', 'Afternoon', 'Evening'];
  static const _languages = ['English', 'Hindi', 'Marathi', 'Tamil'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: const Text(
          'Consultation Preferences',
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Mode ───────────────────────────────────────────────
          _SectionLabel('PREFERRED MODE'),
          _SegmentCard(
            icon: Icons.videocam_outlined,
            iconColor: const Color(secondaryColor),
            title: 'Consultation Mode',
            subtitle: 'How you prefer to meet your doctor',
            options: _modes,
            selected: _preferredMode,
            onSelected: (v) => setState(() => _preferredMode = v),
          ),
          const SizedBox(height: 20),

          // ── Timing ─────────────────────────────────────────────
          _SectionLabel('PREFERRED TIMING'),
          _SegmentCard(
            icon: Icons.access_time_rounded,
            iconColor: Colors.orange,
            title: 'Time of Day',
            subtitle: 'When you prefer to schedule appointments',
            options: _timings,
            selected: _preferredTiming,
            onSelected: (v) => setState(() => _preferredTiming = v),
          ),
          const SizedBox(height: 20),

          // ── Language ───────────────────────────────────────────
          _SectionLabel('LANGUAGE'),
          _DropdownCard(
            icon: Icons.language_outlined,
            iconColor: Colors.purple.shade400,
            title: 'Consultation Language',
            subtitle: 'Language for your doctor sessions',
            options: _languages,
            selected: _preferredLanguage,
            onSelected: (v) {
              if (v != null) setState(() => _preferredLanguage = v);
            },
          ),
          const SizedBox(height: 20),

          // ── Notifications ──────────────────────────────────────
          _SectionLabel('NOTIFICATIONS'),
          _ToggleCard(
            icon: Icons.notifications_outlined,
            iconColor: const Color(activeColor),
            title: 'Doctor Reminders',
            subtitle: 'Remind me before upcoming consultations',
            value: _doctorReminders,
            onChanged: (v) => setState(() => _doctorReminders = v),
          ),
          const SizedBox(height: 10),
          _ToggleCard(
            icon: Icons.event_repeat_outlined,
            iconColor: const Color(secondaryColor),
            title: 'Auto-Book Follow-up',
            subtitle: "Automatically schedule follow-ups as recommended",
            value: _autoBookFollowUp,
            onChanged: (v) => setState(() => _autoBookFollowUp = v),
          ),
          const SizedBox(height: 24),

          // ── Summary card ───────────────────────────────────────
          _ConsultationSummaryCard(
            mode: _preferredMode,
            timing: _preferredTiming,
            language: _preferredLanguage,
          ),
        ],
      ),
    );
  }
}

// ── Section Label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'PoppinsRegular',
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: Colors.grey.shade500,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── Segment Card (chip group) ─────────────────────────────────────────────────

class _SegmentCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const _SegmentCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 8,
            color: Colors.black.withValues(alpha: 0.05),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: options.map((option) {
              final isSelected = option == selected;
              return GestureDetector(
                onTap: () => onSelected(option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(secondaryColor)
                        : const Color(secondaryColor).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? const Color(secondaryColor)
                          : const Color(secondaryColor).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    option,
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : const Color(secondaryColor),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Dropdown Card ─────────────────────────────────────────────────────────────

class _DropdownCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final List<String> options;
  final String selected;
  final ValueChanged<String?> onSelected;

  const _DropdownCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 8,
            color: Colors.black.withValues(alpha: 0.05),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(primaryColor),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: selected,
            underline: const SizedBox.shrink(),
            icon: Icon(Icons.expand_more, color: Colors.grey.shade500),
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(primaryColor),
            ),
            items: options
                .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                .toList(),
            onChanged: onSelected,
          ),
        ],
      ),
    );
  }
}

// ── Toggle Card ───────────────────────────────────────────────────────────────

class _ToggleCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 8,
            color: Colors.black.withValues(alpha: 0.05),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(primaryColor),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(activeColor),
          ),
        ],
      ),
    );
  }
}

// ── Consultation Summary Card ─────────────────────────────────────────────────

class _ConsultationSummaryCard extends StatelessWidget {
  final String mode;
  final String timing;
  final String language;

  const _ConsultationSummaryCard({
    required this.mode,
    required this.timing,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(secondaryColor), Color(activeColor)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Preferences',
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _PrefItem(label: 'Mode', value: mode),
              _PrefItem(label: 'Timing', value: timing),
              _PrefItem(label: 'Language', value: language),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrefItem extends StatelessWidget {
  final String label;
  final String value;
  const _PrefItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}
