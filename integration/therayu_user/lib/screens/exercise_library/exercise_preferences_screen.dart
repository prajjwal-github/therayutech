import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/screens/exercise_library/exercise_library_screen.dart';
import 'package:therayu_user/utils/colors.dart';

class ExercisePreferencesScreen extends StatelessWidget {
  const ExercisePreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text(
          t.rowExercisePrefs,
          style: const TextStyle(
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
          // Progress Tracking
          _PreferenceCard(
            icon: Icons.trending_up_rounded,
            iconColor: const Color(activeColor),
            title: t.progressTracking,
            subtitle: t.prefProgressSub,
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t.comingSoon))),
            trailing: _progressBadge('72%'),
          ),
          const SizedBox(height: 12),

          // Prescribed Exercises
          _PreferenceCard(
            icon: Icons.assignment_outlined,
            iconColor: const Color(secondaryColor),
            title: t.prefPrescribed,
            subtitle: t.prefPrescribedSub,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const ExerciseLibraryScreen()),
            ),
          ),
          const SizedBox(height: 12),

          // Workout Goals
          _PreferenceCard(
            icon: Icons.flag_outlined,
            iconColor: Colors.orange,
            title: t.prefWorkoutGoals,
            subtitle: t.prefWorkoutGoalsSub,
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t.comingSoon))),
          ),
          const SizedBox(height: 12),

          // Intensity
          _PreferenceCard(
            icon: Icons.speed_rounded,
            iconColor: Colors.red.shade400,
            title: t.prefIntensity,
            subtitle: t.prefIntensitySub,
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t.comingSoon))),
            trailing: _intensityChip(t.mobModerate),
          ),
          const SizedBox(height: 12),

          // Doctor's Notes
          _PreferenceCard(
            icon: Icons.sticky_note_2_outlined,
            iconColor: const Color(primaryColor),
            title: t.doctorNotesTitle,
            subtitle: t.prefDoctorNotesSub,
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t.comingSoon))),
          ),
          const SizedBox(height: 24),

          // Current week summary
          _WeeklySummaryCard(),
        ],
      ),
    );
  }

  Widget _progressBadge(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(activeColor).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontFamily: 'PoppinsRegular',
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: Color(activeColor),
        ),
      ),
    );
  }

  Widget _intensityChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'PoppinsRegular',
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: Colors.orange.shade700,
        ),
      ),
    );
  }
}

// ── Preference Card ───────────────────────────────────────────────────────────

class _PreferenceCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const _PreferenceCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ] else
              Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 22),
          ],
        ),
      ),
    );
  }
}

// ── Weekly Summary Card ───────────────────────────────────────────────────────

class _WeeklySummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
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
          Text(
            t.thisWeek,
            style: const TextStyle(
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
              _SummaryItem(label: t.summarySessions, value: '5'),
              _SummaryItem(label: t.summaryMinutes, value: '120'),
              _SummaryItem(label: t.summaryStreak, value: '3d'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}
