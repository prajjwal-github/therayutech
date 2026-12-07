import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/utils/colors.dart';

class LabResultPreferencesScreen extends StatefulWidget {
  const LabResultPreferencesScreen({super.key});

  @override
  State<LabResultPreferencesScreen> createState() =>
      _LabResultPreferencesScreenState();
}

class _LabResultPreferencesScreenState
    extends State<LabResultPreferencesScreen> {
  bool _notifyOnReady = true;
  bool _autoShareDoctor = false;
  bool _testReminders = true;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text(
          t.rowLabPrefs,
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
          // ── Notifications ──────────────────────────────────────
          _SectionLabel(t.secNotifications),
          _ToggleCard(
            icon: Icons.notifications_outlined,
            iconColor: const Color(activeColor),
            title: t.labResultReady,
            subtitle: t.labResultReadySub,
            value: _notifyOnReady,
            onChanged: (v) => setState(() => _notifyOnReady = v),
          ),
          const SizedBox(height: 10),
          _ToggleCard(
            icon: Icons.alarm_outlined,
            iconColor: Colors.orange,
            title: t.labTestReminders,
            subtitle: t.labTestRemindersSub,
            value: _testReminders,
            onChanged: (v) => setState(() => _testReminders = v),
          ),
          const SizedBox(height: 20),

          // ── Sharing ────────────────────────────────────────────
          _SectionLabel(t.labReportSharing),
          _ToggleCard(
            icon: Icons.share_outlined,
            iconColor: const Color(secondaryColor),
            title: t.labAutoShare,
            subtitle: t.labAutoShareSub,
            value: _autoShareDoctor,
            onChanged: (v) => setState(() => _autoShareDoctor = v),
          ),
          const SizedBox(height: 20),

          // ── History & Records ──────────────────────────────────
          _SectionLabel(t.labRecords),
          _NavCard(
            icon: Icons.folder_open_outlined,
            iconColor: Colors.purple.shade400,
            title: t.labReportHistory,
            subtitle: t.labReportHistorySub,
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t.comingSoon))),
          ),
          const SizedBox(height: 10),
          _NavCard(
            icon: Icons.local_hospital_outlined,
            iconColor: Colors.teal.shade400,
            title: t.labPreferredLabs,
            subtitle: t.labPreferredLabsSub,
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t.comingSoon))),
            trailing: _chip('HealthFirst Diagnostics'),
          ),
          const SizedBox(height: 10),
          _NavCard(
            icon: Icons.category_outlined,
            iconColor: Colors.blue.shade400,
            title: t.labTestCategories,
            subtitle: t.labTestCategoriesSub,
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t.comingSoon))),
          ),
          const SizedBox(height: 24),

          // ── Summary ────────────────────────────────────────────
          _LabSummaryCard(),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(secondaryColor).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'PoppinsRegular',
          fontWeight: FontWeight.w600,
          fontSize: 11,
          color: Color(secondaryColor),
        ),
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

// ── Nav Card (chevron) ────────────────────────────────────────────────────────

class _NavCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const _NavCard({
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

// ── Lab Summary Card ──────────────────────────────────────────────────────────

class _LabSummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade400, const Color(secondaryColor)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.labActivity,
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
              _StatItem(label: t.labTestsBooked, value: '4'),
              _StatItem(label: t.labReportsReady, value: '3'),
              _StatItem(label: t.labPending, value: '1'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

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
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}
