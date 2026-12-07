import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/components/appointment_actions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_doctor/doctor_app/blocs/appointments/appointment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/appointments/appointment_events.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/documents_screen.dart';
import 'package:therayu_doctor/services/call_api_service.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/demo_data.dart';
import 'package:therayu_doctor/utils/images.dart';

class AppointmentCard extends StatefulWidget {
  final Appointment appointment;

  const AppointmentCard({super.key, required this.appointment});

  @override
  State<AppointmentCard> createState() => _AppointmentCardState();
}

class _AppointmentCardState extends State<AppointmentCard>
    with TickerProviderStateMixin {
  late AnimationController _sliderAnimationController;
  double _sliderPosition = 0.0;

  @override
  void initState() {
    super.initState();
    _sliderAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _sliderAnimationController.dispose();
    super.dispose();
  }

  void _resetSlider() {
    _sliderAnimationController.reverse();
    setState(() {
      _sliderPosition = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context, rootNavigator: true).pushNamed(
        'patient_profile',
        arguments: widget.appointment.patientId,
      ),
      child: Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 21, top: 16, right: 20, bottom: 16),
        child: Column(
          children: [
            Row(
              children: [
                _buildProfileImage(),
                SizedBox(width: 12),
                _buildAppointmentDetails(),
                _buildActionButtons(),
              ],
            ),
            if (widget.appointment.cancellationReason != null) _cancelReasonBanner(),
            _buildBottomButton(),
          ],
        ),
      ),
      ),
    );
  }

  Widget _cancelReasonBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.event_busy, size: 16, color: Color(0xFFC62828)),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    color: Color(0xFF7A2E2E)),
                children: [
                  const TextSpan(
                      text: 'Cancelled — ',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(text: widget.appointment.cancellationReason),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileImage() {
    final bool isStarted = AppointmentHelper.isAppointmentStarted(
      widget.appointment.appointmentDateTime,
    );
    return Container(
      width: 70.34,
      height: 66,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        image: DecorationImage(
          image: widget.appointment.patientImageUrl.isEmpty
              ? AssetImage(UpcomingAppointmentsScreen.profile)
              : (widget.appointment.patientImageUrl.startsWith('http')
                        ? NetworkImage(widget.appointment.patientImageUrl)
                        : AssetImage(widget.appointment.patientImageUrl))
                    as ImageProvider,
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: -2,
            right: -2,
            child: Container(
              width: 19.88,
              height: 17.16,
              decoration: BoxDecoration(
                gradient: isStarted
                    ? null
                    : LinearGradient(
                        colors: [Color(secondaryColor), Color(0xFF6BBBCD)],
                      ),
                color: isStarted ? const Color(0xFFFFBB39) : null,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFFFFFFF), width: 0.4),
              ),
              child: Center(
                child: AppointmentHelper.getAppointmentModeIcon(
                  widget.appointment.mode,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentDetails() {
    final raw = widget.appointment.rawStatus;
    final badgeColor = switch (raw) {
      'CONFIRMED' => const Color(0xFF1DB954),
      'PENDING' || 'SCHEDULED' || 'RESCHEDULE' => const Color(0xFFF59E0B),
      'COMPLETED' => const Color(0xFF3FA5B1),
      'CANCELLED' || 'REJECTED' => const Color(0xFFE53935),
      'MISSED' => const Color(0xFF9E9E9E),
      _ => const Color(0xFF9E9E9E),
    };
    // Guard against an empty status so `raw[0]` can't throw (which would
    // blank the whole card in a release build).
    final statusLabel = raw.isEmpty
        ? 'Scheduled'
        : raw[0] + raw.substring(1).toLowerCase();

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.appointment.patientName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              fontSize: 18,
              color: Color(primaryColor),
              letterSpacing: -0.32,
            ),
          ),
          SizedBox(height: 2),
          Text(
            AppointmentHelper.formatAppointmentTime(
              widget.appointment.appointmentDateTime,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              fontSize: 16,
              color: Color(0xFF818686),
            ),
          ),
          SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: badgeColor,
                  ),
                ),
              ),
              _modeChip(widget.appointment.mode),
            ],
          ),
        ],
      ),
    );
  }

  /// A readable label so the doctor knows whether the appointment is an
  /// online (video) consultation or an in-person / home visit.
  Widget _modeChip(AppointmentMode mode) {
    final (label, icon, color) = switch (mode) {
      AppointmentMode.online => ('Online', Icons.videocam_rounded, const Color(0xFF3FA5B1)),
      AppointmentMode.inPerson => ('In-person', Icons.person_pin_circle_rounded, const Color(0xFF7E57C2)),
      AppointmentMode.homeVisit => ('Home visit', Icons.home_rounded, const Color(0xFFF59E0B)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final bool isStarted = AppointmentHelper.isAppointmentStarted(
      widget.appointment.appointmentDateTime,
    );

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Color(0xFFA7A7A7), size: 20),
          onSelected: (value) {
            final appt = widget.appointment;
            final bloc = context.read<AppointmentBloc>();
            switch (value) {
              case 'view_patient':
                Navigator.of(context, rootNavigator: true).pushNamed(
                  'patient_profile',
                  arguments: appt.patientId,
                );
              case 'write_prescription':
                Navigator.of(context, rootNavigator: true).pushNamed(
                  'prescription_form',
                  arguments: {'appointmentId': appt.id},
                );
              case 'assign_exercise':
                Navigator.of(context, rootNavigator: true).pushNamed(
                  'assign_exercise',
                  arguments: {'appointmentId': appt.id},
                );
              case 'treatment_plan':
                Navigator.of(context, rootNavigator: true).pushNamed(
                  'treatment_plan',
                  arguments: {
                    'appointmentId': appt.id,
                    'patientId': appt.patientId,
                  },
                );
              case 'add_assessment':
                showAssessmentTypePicker(context, appointmentId: appt.id, patientId: appt.patientId);
              case 'documents':
                Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute(
                    builder: (_) => DocumentsScreen(
                      recipientId: appt.patientId,
                      recipientRole: 'PATIENT',
                      appointmentId: appt.id,
                      title: 'Patient Documents',
                    ),
                  ),
                );
              case 'confirm':
                bloc.add(UpdateAppointmentStatus(
                  appointmentId: appt.id,
                  status: 'CONFIRMED',
                  selectedDate: appt.appointmentDateTime,
                ));
              case 'complete':
                bloc.add(UpdateAppointmentStatus(
                  appointmentId: appt.id,
                  status: 'COMPLETED',
                  selectedDate: appt.appointmentDateTime,
                ));
                // Guided follow-up: assign exercises → prescription → finish.
                runPostCompletionFlow(context, appointmentId: appt.id);
              case 'cancel':
                bloc.add(UpdateAppointmentStatus(
                  appointmentId: appt.id,
                  status: 'CANCELLED',
                  selectedDate: appt.appointmentDateTime,
                ));
              case 'reject':
                bloc.add(UpdateAppointmentStatus(
                  appointmentId: appt.id,
                  status: 'REJECTED',
                  selectedDate: appt.appointmentDateTime,
                ));
            }
          },
          itemBuilder: (context) {
            final raw = widget.appointment.rawStatus;
            return [
              const PopupMenuItem(value: 'view_patient', child: Text('View Patient')),
              if (raw == 'SCHEDULED')
                const PopupMenuItem(value: 'confirm', child: Text('Confirm')),
              if (raw == 'SCHEDULED')
                const PopupMenuItem(
                  value: 'reject',
                  child: Text('Reject', style: TextStyle(color: Color(0xFFE53935))),
                ),
              if (raw == 'SCHEDULED' || raw == 'CONFIRMED')
                const PopupMenuItem(value: 'complete', child: Text('Mark Complete')),
              if (raw != 'COMPLETED' && raw != 'CANCELLED' && raw != 'REJECTED')
                const PopupMenuItem(
                  value: 'cancel',
                  child: Text('Cancel', style: TextStyle(color: Colors.red)),
                ),
              if (raw == 'CONFIRMED' || raw == 'COMPLETED')
                const PopupMenuItem(
                  value: 'write_prescription',
                  child: Text('Write Prescription'),
                ),
              if (raw == 'CONFIRMED' || raw == 'COMPLETED')
                const PopupMenuItem(
                  value: 'assign_exercise',
                  child: Text('Assign Exercises'),
                ),
              // CR10: full treatment plan — Exercise / Meditation / Medicine.
              if (raw == 'CONFIRMED' || raw == 'COMPLETED')
                const PopupMenuItem(
                  value: 'treatment_plan',
                  child: Text('Treatment Plan'),
                ),
              // Assessments can be added/edited for any appointment mode
              // (online, in-person, or home visit).
              const PopupMenuItem(
                value: 'add_assessment',
                child: Text('Add / Edit Assessment'),
              ),
              const PopupMenuItem(
                value: 'documents',
                child: Text('Documents'),
              ),
            ];
          },
        ),
        GestureDetector(
          onTap: () => Navigator.of(context, rootNavigator: true).pushNamed(
            'chat',
            arguments: {
              'appointmentId': widget.appointment.id,
              'patientName': widget.appointment.patientName,
            },
          ),
          child: Container(
            width: 72,
            height: 26,
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: isStarted
                ? BoxDecoration(
                    color: Color(0xFFFFBB39),
                    borderRadius: BorderRadius.circular(20),
                  )
                : BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(secondaryColor), Color(0xFF6BBBCD)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Chat',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: const Color(0xFFFFFFFF),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(width: 6.12),
                SvgPicture.asset(UpcomingAppointmentsScreen.chatIcon),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton() {
    final bool isStarted = AppointmentHelper.isAppointmentStarted(
      widget.appointment.appointmentDateTime,
    );

    if (widget.appointment.status == AppointmentStatus.upcoming) {
      // Video call is only for ONLINE consultations. In-person / home-visit
      // appointments are handled face-to-face — offer assessment, exercises
      // and prescription instead of a call.
      final isOnline = widget.appointment.mode == AppointmentMode.online;
      return Column(
        children: [
          const SizedBox(height: 15),
          isOnline
              ? _buildSlideToCallButton(isStarted)
              : _buildManageVisitButton(),
        ],
      );
    } else if (widget.appointment.status == AppointmentStatus.completed) {
      // A finished visit still needs post-consultation operations
      // (assessment, exercises, prescription, documents). Surface them on a
      // clear button instead of hiding them behind the ⋮ menu only.
      return Column(
        children: [
          const SizedBox(height: 15),
          _buildPostVisitActionsButton(),
        ],
      );
    } else if (widget.appointment.status == AppointmentStatus.missed) {
      return Column(
        children: [
          SizedBox(height: 13),
          GestureDetector(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ask the patient to reschedule through the app'),
              ),
            ),
            child: Container(
              width: double.infinity,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(secondaryColor), Color(0xFF6BBBCD)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  'Reschedule',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: const Color(0xFFFFFFFF),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return SizedBox.shrink();
  }

  /// In-person / home-visit appointments are handled face-to-face — there is
  /// no video call, only Chat. (Assessment, exercises and prescription remain
  /// available from the ⋮ menu.)
  Widget _buildManageVisitButton() {
    return GestureDetector(
      onTap: () => Navigator.of(context, rootNavigator: true).pushNamed(
        'chat',
        arguments: {
          'appointmentId': widget.appointment.id,
          'patientName': widget.appointment.patientName,
        },
      ),
      child: Container(
        width: double.infinity,
        height: 36,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(secondaryColor), Color(0xFF6BBBCD)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, color: Colors.white, size: 14),
            SizedBox(width: 8),
            Text(
              'Chat',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFFFFFFFF),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Prominent action for a COMPLETED visit. Opens a sheet with the same
  /// post-consultation operations the ⋮ menu offers, so they're easy to find.
  Widget _buildPostVisitActionsButton() {
    return GestureDetector(
      onTap: _showPostVisitActions,
      child: Container(
        width: double.infinity,
        height: 36,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(secondaryColor), Color(0xFF6BBBCD)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medical_services_outlined, color: Colors.white, size: 14),
            SizedBox(width: 8),
            Text(
              'Post-visit actions',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFFFFFFFF),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPostVisitActions() {
    final appt = widget.appointment;
    final root = Navigator.of(context, rootNavigator: true);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 6),
            ListTile(
              leading: const Icon(Icons.assignment_outlined, color: Color(0xFF3FA5B1)),
              title: const Text('Add / Edit Assessment',
                  style: TextStyle(fontFamily: 'Poppins')),
              onTap: () {
                Navigator.pop(sheetCtx);
                showAssessmentTypePicker(context, appointmentId: appt.id, patientId: appt.patientId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.fitness_center, color: Color(0xFF3FA5B1)),
              title: const Text('Assign Exercises',
                  style: TextStyle(fontFamily: 'Poppins')),
              onTap: () {
                Navigator.pop(sheetCtx);
                root.pushNamed('assign_exercise',
                    arguments: {'appointmentId': appt.id});
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined, color: Color(0xFF3FA5B1)),
              title: const Text('Write Prescription',
                  style: TextStyle(fontFamily: 'Poppins')),
              onTap: () {
                Navigator.pop(sheetCtx);
                root.pushNamed('prescription_form',
                    arguments: {'appointmentId': appt.id});
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder_outlined, color: Color(0xFF3FA5B1)),
              title: const Text('Documents',
                  style: TextStyle(fontFamily: 'Poppins')),
              onTap: () {
                Navigator.pop(sheetCtx);
                root.push(MaterialPageRoute(
                  builder: (_) => DocumentsScreen(
                    recipientId: appt.patientId,
                    recipientRole: 'PATIENT',
                    appointmentId: appt.id,
                    title: 'Patient Documents',
                  ),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.visibility_outlined, color: Color(0xFF3FA5B1)),
              title: const Text('View Consultation & Records',
                  style: TextStyle(fontFamily: 'Poppins')),
              subtitle: const Text('Assessment, diagnosis & reports (read-only)',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 11)),
              onTap: () {
                Navigator.pop(sheetCtx);
                root.pushNamed('patient_profile', arguments: appt.patientId);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSlideToCallButton(bool isStarted) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _sliderPosition += details.delta.dx;
          _sliderPosition = _sliderPosition.clamp(0.0, 290.0);

          if (_sliderPosition >= 290.0) {
            _performCall();
          }
        });
      },
      onHorizontalDragEnd: (details) {
        if (_sliderPosition < 290.0) {
          _resetSlider();
        }
      },
      child: Container(
        width: double.infinity,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isStarted ? Color(0xFFFFBB39) : Color(secondaryColor),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            // Sliding background
            AnimatedContainer(
              duration: Duration(milliseconds: 200),
              width: _sliderPosition,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isStarted
                      ? [Color(0xFFFFBB39), Color(0xFFFFA726)]
                      : [Color(secondaryColor), Color(0xFF6BBBCD)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            // Slider thumb
            Positioned(
              left: _sliderPosition,
              top: 3,
              bottom: 3,
              child: GestureDetector(
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Slide to start call'),
                    duration: Duration(seconds: 1),
                  ),
                ),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: isStarted
                        ? Color(0xFFFFBB39)
                        : Color(secondaryColor),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.phone,
                    color: const Color(0xFFFFFFFF),
                    size: 14,
                  ),
                ),
              ),
            ),
            // Text label
            if (_sliderPosition < 100.0)
              Center(
                child: Text(
                  'Slide to call',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Color(0xFF999999),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }




  void _performCall() async {
    _resetSlider();

    if (useDemoData) {
      Navigator.of(context, rootNavigator: true).pushNamed('demo_ai_video');
      return;
    }

    // Time lock disabled for testing
    // if (widget.appointment.appointmentDateTime.difference(DateTime.now()).inMinutes > 5) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text("Meeting will open 5 minutes before appointment")),
    //   );
    //   return;
    // }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final result = await CallApiService.startCall(widget.appointment.id);
      if (!mounted) return;
      Navigator.of(context).pop(); // close loading

      Navigator.of(context, rootNavigator: true).pushNamed(
        'live_consultation',
        arguments: {
          'appointmentId': result.appointmentId,
          'meetingId': result.meetingId,
          'wsUrl': result.wsUrl,
          'patientName': widget.appointment.patientName,
          'patientCondition': widget.appointment.complaint.isNotEmpty
              ? widget.appointment.complaint
              : 'Online Consultation',
          'appointmentDateTime': widget.appointment.appointmentDateTime,
        },
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // close loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't start the call. Please try again.")),
      );
    }
  }
}
