import 'package:flutter/material.dart';
import 'package:therayu_user/components/cards/schedule_card.dart';
import 'package:therayu_user/components/loading_state/loading_reviews_state.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/schedule_model.dart';
import 'package:therayu_user/screens/physio_ayurveda_screen.dart';
import 'package:therayu_user/utils/colors.dart';

class AllScheduleScreen extends StatelessWidget {
  final List<ScheduleModel>? schedules;
  final bool isLoading;

  /// Read-only mode (e.g. History tab) hides action buttons and the
  /// "Find Doctors" CTA.
  final bool readOnly;
  // Null → fall back to the localized default in build().
  final String? emptyTitle;
  final String? emptySubtitle;

  const AllScheduleScreen({
    super.key,
    required this.schedules,
    this.isLoading = true,
    this.readOnly = false,
    this.emptyTitle,
    this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (isLoading) {
      return LoadingReviewsState();
    }
    if (schedules == null || schedules!.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(secondaryColor).withAlpha(26),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.calendar_today_outlined,
                    color: Color(secondaryColor), size: 38),
              ),
              const SizedBox(height: 20),
              Text(
                emptyTitle ?? t.scheduleNoAppointments,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(primaryColor),
                  fontFamily: 'PoppinsRegular',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                emptySubtitle ?? t.scheduleNoAppointmentsBody,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontFamily: 'PoppinsRegular',
                ),
              ),
              if (!readOnly) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(
                              builder: (_) => const PhysioAyurvedaScreen())),
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: Text(t.findDoctors),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(secondaryColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: schedules!.length,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      itemBuilder: (context, index) {
        final schedule = schedules![index];
        return ScheduleCard(schedule: schedule, readOnly: readOnly);
      },
    );
  }
}
