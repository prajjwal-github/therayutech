import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/blocs/schedule/schedule_bloc.dart';
import 'package:therayu_user/blocs/schedule/schedule_event.dart';
import 'package:therayu_user/components/dialogs/cancel_appointment_dialog.dart';
import 'package:therayu_user/components/dialogs/reschedule_appointment_dialog.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/schedule_model.dart';
import 'package:therayu_user/screens/appointment_details_screen.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/enums.dart';

class ScheduleCard extends StatelessWidget {
  final ScheduleModel schedule;

  /// History/read-only mode: suppresses active actions (Join Call / Reschedule).
  final bool readOnly;

  const ScheduleCard({super.key, required this.schedule, this.readOnly = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            offset: Offset(3, 4),
            blurRadius: 18,
            spreadRadius: 0,
            color: const Color(primaryColor).withAlpha(25),
          ),
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 4,
            spreadRadius: 0,
            color: const Color(0xFF000000).withAlpha(64),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 18),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: Text(
                          schedule.title,
                          maxLines: 2,
                          overflow: TextOverflow.fade,
                          style: const TextStyle(
                            fontFamily: "PoppinsRegular",
                            color: Color(primaryColor),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.32,
                          ),
                        ),
                      ),
                      Text(
                        schedule.providerName,
                        style: const TextStyle(
                          fontFamily: "PoppinsRegular",
                          color: Color(0xFF5A5A5A),
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.32,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                height: 24,
                width: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _getAppointmentStatusColor(
                    schedule.status,
                  ).withAlpha(25),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  schedule.status.localized(t),
                  style: TextStyle(
                    color: _getAppointmentStatusColor(schedule.status),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.32,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/bottom_nav_bar_icons/calendar_outlined.svg',
                      height: 16,
                      width: 16,
                      colorFilter: ColorFilter.mode(
                        const Color(secondaryColor),
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('dd MMMM').format(schedule.scheduledAt),
                      style: const TextStyle(
                        color: Color(0xFF818686),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1.91, color: Color(0xFFD9D9D9)),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/clock_outlined_icon.svg',
                      height: 16,
                      width: 16,
                      colorFilter: ColorFilter.mode(
                        const Color(secondaryColor),
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('hh:mm a').format(schedule.scheduledAt),
                      style: const TextStyle(
                        color: Color(0xFF818686),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1.91, color: Color(0xFFD9D9D9)),
                Row(
                  children: [
                    SvgPicture.asset(
                      _getAppointModeIconString(schedule.mode),
                      height: 16,
                      width: 16,
                      colorFilter: ColorFilter.mode(
                        const Color(secondaryColor),
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      schedule.mode.localized(t),
                      style: const TextStyle(
                        color: Color(0xFF818686),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openChat(context),
              icon: const Icon(Icons.chat_bubble_outline, size: 16),
              label: Text(
                AppLocalizations.of(context).chatWithDoctor,
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(secondaryColor),
                side: const BorderSide(color: Color(secondaryColor)),
                minimumSize: const Size(0, 30),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildActionRow(context),
        ],
      ),
    );
  }

  bool get _isPast => schedule.scheduledAt.isBefore(DateTime.now());

  Widget _buildActionRow(BuildContext context) {
    final t = AppLocalizations.of(context);
    final bool visitDone = schedule.status == AppointmentStatus.completed ||
        (_isPast && schedule.status == AppointmentStatus.confirmed);
    if (visitDone && schedule.category == AppointmentCategory.doctor) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _viewDetails(context),
              icon: const Icon(Icons.description_outlined, size: 16),
              label: Text(
                t.viewConsultationDetails,
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular', fontSize: 12, fontWeight: FontWeight.w400),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(primaryColor),
                side: const BorderSide(color: Color(0xFFD9D9D9)),
                minimumSize: const Size(0, 30),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => _showRatingSheet(context),
              icon: const Icon(Icons.star_outline, size: 14),
              label: Text(
                t.actionRate,
                style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 12, fontWeight: FontWeight.w400),
              ),
              style: FilledButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: const Color(0xFFF9A825),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: FilledButton(
              onPressed: () => _openChat(context),
              style: FilledButton.styleFrom(
                foregroundColor: const Color(secondaryColor),
                backgroundColor: const Color(secondaryColor).withAlpha(25),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(t.actionChat,
                style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 12, fontWeight: FontWeight.w400)),
            ),
          ),
        ],
          ),
        ],
      );
    }

    if (schedule.status == AppointmentStatus.cancelled ||
        schedule.status == AppointmentStatus.rejected) {
      return const SizedBox.shrink();
    }

    // History/read-only: no active booking actions.
    if (readOnly) return const SizedBox.shrink();

    // Video call only for online consultations. In-person / home / lab
    // visits are face-to-face — show only Reschedule, no call.
    final isOnline = schedule.mode.isOnline;
    return Row(
      children: [
        if (isOnline) ...[
          Expanded(
            child: FilledButton(
              onPressed: () => _joinCall(context),
              style: FilledButton.styleFrom(
                foregroundColor: const Color(0xFFFFFFFF),
                backgroundColor: const Color(secondaryColor),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(t.joinCall,
                style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 12, fontWeight: FontWeight.w400)),
            ),
          ),
          const SizedBox(width: 16),
        ],
        Expanded(
          child: FilledButton(
            onPressed: () => showRescheduleAppointmentDialog(context),
            style: FilledButton.styleFrom(
              foregroundColor: const Color(secondaryColor),
              backgroundColor: const Color(secondaryColor).withAlpha(25),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(t.actionReschedule,
              style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 12, fontWeight: FontWeight.w400)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FilledButton(
            onPressed: () => showCancelAppointmentDialog(context),
            style: FilledButton.styleFrom(
              foregroundColor: const Color(0xFFD32F2F),
              backgroundColor: const Color(0xFFD32F2F).withAlpha(25),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(t.actionCancel,
              style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 12, fontWeight: FontWeight.w400)),
          ),
        ),
      ],
    );
  }

  void _showRatingSheet(BuildContext context) {
    final t = AppLocalizations.of(context);
    double rating = 0;
    final commentCtrl = TextEditingController();
    final appointmentId = schedule.appointmentId;
    if (appointmentId == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24, right: 24, top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.rateAppointmentTitle,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                        color: Color(0xFF0A3547), fontFamily: 'PoppinsRegular')),
                  const SizedBox(height: 4),
                  Text(t.rateSessionQuestion(schedule.providerName),
                    style: const TextStyle(fontSize: 13, color: Colors.grey, fontFamily: 'PoppinsRegular')),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      return GestureDetector(
                        onTap: () => setSheetState(() => rating = (i + 1).toDouble()),
                        child: Icon(
                          i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 40,
                          color: const Color(0xFFF9A825),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: commentCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: t.commentOptional,
                      hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: rating == 0 ? null : () async {
                        Navigator.of(ctx).pop();
                        try {
                          await AppointmentService().submitReview(
                            appointmentId: appointmentId,
                            rating: rating,
                            comment: commentCtrl.text.trim(),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(t.reviewSubmitted),
                                  backgroundColor: const Color(0xFF0AB41E)),
                            );
                          }
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(t.reviewFailed),
                                  backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(secondaryColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(t.submitReview,
                        style: const TextStyle(fontFamily: 'PoppinsRegular', fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void showCancelAppointmentDialog(BuildContext context) {
    final appointmentId = schedule.appointmentId;
    if (appointmentId == null) return;

    final bloc = context.read<ScheduleBloc>();
    final dateStr = DateFormat('d MMM').format(schedule.scheduledAt);
    final timeStr = DateFormat('hh:mm a').format(schedule.scheduledAt);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => CancelAppointmentDialog(
        doctorName: schedule.providerName,
        appointmentDate: dateStr,
        appointmentTime: timeStr,
      ),
    ).then((result) {
      if (result != null && result['cancelled'] == true) {
        bloc.add(CancelSchedule(
          appointmentId: appointmentId,
          reason: result['reason'] as String?,
        ));
      }
    });
  }

  void showRescheduleAppointmentDialog(BuildContext context) {
    final appointmentId = schedule.appointmentId;
    if (appointmentId == null) return;

    final bloc = context.read<ScheduleBloc>();
    final dateStr = DateFormat('d MMM').format(schedule.scheduledAt);
    final timeStr = DateFormat('hh:mm a').format(schedule.scheduledAt);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => RescheduleAppointmentDialog(
        doctorName: schedule.providerName,
        appointmentDate: dateStr,
        appointmentTime: timeStr,
      ),
    ).then((result) {
      if (result != null && result['rescheduled'] == true) {
        bloc.add(RescheduleSchedule(appointmentId: appointmentId));
      }
    });
  }

  void _viewDetails(BuildContext context) {
    final t = AppLocalizations.of(context);
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => AppointmentDetailsScreen(
          doctorName: schedule.providerName,
          scheduledAt: schedule.scheduledAt,
          mode: schedule.mode.localized(t),
          status: schedule.status.localized(t),
        ),
      ),
    );
  }

  void _openChat(BuildContext context) {
    final appointmentId = schedule.appointmentId;
    if (appointmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).chatUnavailable)),
      );
      return;
    }
    Navigator.of(context, rootNavigator: true).pushNamed(
      'chat',
      arguments: {
        'appointmentId': appointmentId,
        'doctorName': schedule.providerName,
      },
    );
  }

  void _joinCall(BuildContext context) {
    final meetingId = schedule.meetingId;
    if (meetingId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).callNotStarted)),
      );
      return;
    }
    Navigator.of(context, rootNavigator: true).pushNamed(
      'video_call',
      arguments: {
        'meetingId': meetingId,
        'wsUrl': AppConstant.signalWsUrl,
        'doctorName': schedule.providerName,
        'appointmentId': schedule.appointmentId,
      },
    );
  }

  String _getAppointModeIconString(AppointmentMode mode) {
    switch (mode) {
      case AppointmentMode.homeConsult:
        return 'assets/icons/home_check_outlined_icon.svg';
      case AppointmentMode.labVisit:
        return 'assets/icons/home_check_outlined_icon.svg';
      case AppointmentMode.videoConsult:
        return 'assets/icons/video_calling_outlined_icon.svg';
      case AppointmentMode.onlineGroup:
        return 'assets/icons/video_calling_outlined_icon.svg';
    }
  }

  Color _getAppointmentStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return const Color(0xFFF59E0B);
      case AppointmentStatus.scheduled:
        return const Color(0xFFF59E0B);
      case AppointmentStatus.confirmed:
        return const Color(0xFF0AB41E);
      case AppointmentStatus.completed:
        return const Color(0xFF3FA5B1);
      case AppointmentStatus.reschedule:
        return const Color(0xFFF9A825);
      case AppointmentStatus.cancelled:
        return const Color(0xFFD32F2F);
      case AppointmentStatus.rejected:
        return const Color(0xFFE53935);
      case AppointmentStatus.missed:
        return const Color(0xFF9E9E9E);
    }
  }
}
