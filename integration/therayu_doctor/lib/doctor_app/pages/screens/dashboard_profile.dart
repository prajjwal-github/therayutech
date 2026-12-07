import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/responsive.dart';
import 'package:flutter/services.dart';
import 'package:therayu_doctor/doctor_app/components/appointment_actions.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/documents_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/lab_reports_screen.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'package:therayu_doctor/doctor_app/blocs/doctor_dashboard/doctor_dashboard_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_dashboard/doctor_dashboard_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_dashboard/doctor_dashboard_states.dart';
import 'package:therayu_doctor/doctor_app/components/cards/dashboard_availability_card.dart';
import 'package:therayu_doctor/doctor_app/components/banner_slider.dart';
import 'package:therayu_doctor/doctor_app/components/buttons/slide_to_call_button.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/notifications_screen.dart';
import 'package:therayu_doctor/services/call_api_service.dart';
import 'package:therayu_doctor/services/notification_service.dart';
import 'package:therayu_doctor/services/progressive_assessment_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

class DashbordProfileScreen extends StatelessWidget {
  const DashbordProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DoctorDashboardBloc()
            ..add(LoadDoctorDashboard()), // Load initial data
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        // changeing notification color only for this page
        value: SystemUiOverlayStyle(
          statusBarColor: Color(0xFF3FA5B1),
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: Colors.grey.shade100,
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<DoctorDashboardBloc>().add(LoadDoctorDashboard());
              },
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Upper part: header, stats, and Your Availability (near
                    //    the top), then the "Upcoming Appointments" heading.
                    DashboardHeaderBloc(),

                    // 2. The appointments list.
                    DashboardAppointmentsBloc(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Widget for the Upper Part
class DashboardHeaderBloc extends StatelessWidget {
  const DashboardHeaderBloc({super.key});

  @override
  Widget build(BuildContext context) {
    String? doctorName;
    String? profilePicUrl;
    int? patientCount;
    int? todayPatientIncrease;
    int? todayAppointments;
    DateTime? nextAppointmentTime;

    return BlocBuilder<DoctorDashboardBloc, DoctorDashboardState>(
      // Only rebuild when the relevant data changes
      buildWhen: (previous, current) {
        if (current is DoctorDashboardLoaded &&
            previous is DoctorDashboardLoaded) {
          return previous.patientCount != current.patientCount ||
              previous.todayAppointments != current.todayAppointments;
        }
        return true; // Rebuild on initial or error states
      },
      builder: (context, state) {
        if (state is DoctorDashboardError) {
          return _errorWidget(state, context);
        }
        if (state is DoctorDashboardInitial ||
            state is DoctorDashboardLoading) {
          doctorName = patientCount = todayPatientIncrease = todayAppointments =
              nextAppointmentTime = null;
        }
        if (state is DoctorDashboardLoaded) {
          doctorName = state.doctorName;
          profilePicUrl = state.profilePicUrl;
          patientCount = state.patientCount;
          todayPatientIncrease = state.todayPatientIncrease;
          todayAppointments = state.todayAppointments;
          nextAppointmentTime = state.nextAppointmentTime;
        }
        // Build the header and quick actions using state.doctorInfo, state.patientCount, etc.
        return Column(
          children: [
            Center(
              child: Container(
                padding: EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3FA5B1), Color(0xFF6BBBCD)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Top Row: Avatar + Name + Notification
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 21,
                        right: 25,
                        top: 16,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.white24,
                            child: (profilePicUrl != null && profilePicUrl!.isNotEmpty)
                                ? ClipOval(
                                    child: Image.network(
                                      profilePicUrl!,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      // A broken/expired link must not leave a
                                      // grey network-error icon in the header —
                                      // fall back to the placeholder like every
                                      // other profile-photo spot in the app.
                                      errorBuilder: (context, error, stackTrace) =>
                                          Image.asset(
                                        "assets/images/doctor_profile_image.jpg",
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  )
                                : Image.asset(
                                    "assets/images/doctor_profile_image.jpg",
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          const SizedBox(width: 17),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Hello,",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white,
                                  height: 1.35,
                                  letterSpacing: -0.32,
                                ),
                              ),
                              doctorName == null
                                  ? Container(
                                      padding: EdgeInsets.only(top: 10),
                                      child: SizedBox(
                                        height: 10,
                                        width: 50,
                                        child: LinearProgressIndicator(),
                                      ),
                                    )
                                  : Text(
                                      doctorName!,
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                        height: 1.35,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                            ],
                          ),
                          const Spacer(),
                          const _NotificationBell(),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),

                    /// Banner Placeholder
                    Center(child: BannerSlider()),

                    const SizedBox(height: 11),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text(
                        'Quick Actions',
                        style: TextStyle(
                          height: 1.375,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: -0.32,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    /// Quick Action Buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          _buildQuickAction(
                            context: context,
                            icon: Icons.videocam_outlined,
                            label: "Consultation",
                            onTap: () {
                              Navigator.of(context).pushNamed('upcoming_appointments');
                            },
                          ),
                          _buildQuickAction(
                            context: context,
                            icon: Icons.sticky_note_2_outlined,
                            label: "Refer",
                            onTap: () => _referApp(context),
                          ),
                          _buildQuickAction(
                            context: context,
                            icon: Icons.insert_chart_outlined,
                            label: "Reports",
                            onTap: () =>
                                Navigator.of(context).pushNamed('patient_report'),
                          ),
                          _buildQuickAction(
                            context: context,
                            icon: Icons.people,
                            label: "Patients",
                            onTap: () {
                              Navigator.of(context).pushNamed("patient_list");
                            },
                          ),
                          _buildQuickAction(
                            context: context,
                            icon: Icons.dashboard_outlined,
                            label: "Caseload",
                            onTap: () {
                              Navigator.of(context).pushNamed("caseload");
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            /// Stats Cards (Patients & Appointments)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildStatCard(
                    "Patients",
                    patientCount == null ? null : "$patientCount",
                    todayPatientIncrease == null
                        ? null
                        : "+$todayPatientIncrease% Today",
                    CupertinoIcons.person_2_fill,
                    subtitleColor: const Color(0xFF6B7280),
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    "Appointments",
                    todayAppointments == null ? null : "$todayAppointments",
                    nextAppointmentTime == null
                        ? "No appointment"
                        : "Next in ${AppointmentHelper.formatAppointmentTime(nextAppointmentTime!)}",
                    Icons.event_available,
                  ),
                ],
              ),
            ),

            // Profile completion banner — show whenever any mandatory detail
            // is missing (bank, registration/licence, fees, qualification,
            // clinic, or photo), not just the photo. A doctor is only shown to
            // patients once the profile is complete, so nudge them here.
            if (state is DoctorDashboardLoaded && !state.profileComplete)
              _ProfileCompletionBanner(
                incompleteItems: state.incompleteItems,
                onTap: () => Navigator.of(context, rootNavigator: true)
                    .pushNamed('profile_completion'),
              ),

            const SizedBox(height: 16),

            /// Your Availability — a small card on the dashboard only. Tapping it
            /// opens the weekly schedule popup; when nothing is set it shows a
            /// "Set" shortcut to add availability.
            const DashboardAvailabilityCard(),
            const SizedBox(height: 20),

            /// Today's Schedule Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Upcoming Appointments",
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.375,
                      fontWeight: FontWeight.w600,
                      color: Color(0XFF3FA5B1),
                      letterSpacing: -0.32,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushNamed('upcoming_appointments'),
                    child: const Text(
                      "See All",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0XFFB6B6B6),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

// Widget for the Lower Part
class DashboardAppointmentsBloc extends StatelessWidget {
  const DashboardAppointmentsBloc({super.key});

  @override
  Widget build(BuildContext context) {
    List<dynamic>? upcomingAppointments;
    return BlocBuilder<DoctorDashboardBloc, DoctorDashboardState>(
      buildWhen: (previous, current) {
        if (current is DoctorDashboardLoaded &&
            previous is DoctorDashboardLoaded) {
          return previous.upcomingAppointments != current.upcomingAppointments;
        }
        return true; // Rebuild on initial or error states
      },
      builder: (context, state) {
        if (state is DoctorDashboardError) {
          return _errorWidget(state, context);
        }
        if (state is DoctorDashboardInitial ||
            state is DoctorDashboardLoading) {
          upcomingAppointments = null;
        }
        if (state is DoctorDashboardLoaded) {
          // Drop appointments whose time has clearly passed (start + 1h grace)
          // so the homepage shows only genuinely upcoming ones.
          upcomingAppointments = state.upcomingAppointments
              .where((a) =>
                  a.status == AppointmentStatus.upcoming &&
                  a.appointmentDateTime
                      .add(const Duration(hours: 1))
                      .isAfter(DateTime.now()))
              .toList();
        }

        return Column(
          children: [
            if (upcomingAppointments == null) ...[
              Center(child: CircularProgressIndicator()),
            ] else ...[
              if (upcomingAppointments!.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      "No upcoming appointments",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    ...upcomingAppointments!
                        .take(5)
                        .map(
                          (appointment) => Padding(
                            padding: const EdgeInsets.only(bottom: 19),
                            child: _buildScheduleCard(
                              context: context,
                              appointment: appointment,
                            ),
                          ),
                        ),
                  ],
                ),

              const SizedBox(height: 19),
            ],
          ],
        );
      },
    );
  }
}

Widget _errorWidget(DoctorDashboardError state, BuildContext context) {
  // Sized off the viewport rather than the screen: this sits inside a scroll
  // view whose height is already the screen minus the app bar and the bottom
  // nav, so pinning it to the full screen height pushed Retry below the fold.
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: context.viewportHeight * 0.6),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(Icons.wifi_off_rounded, size: 60, color: Colors.grey),
        const SizedBox(height: 16),
        const Text(
          "Couldn't load dashboard. Please try again.",
          style: TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            context.read<DoctorDashboardBloc>().add(LoadDoctorDashboard());
          },
          child: const Text('Retry'),
        ),
      ],
    ),
  );
}

void _referApp(BuildContext context) async {
  const appLink = 'https://play.google.com/store/apps/details?id=com.therayu.user';
  const message = 'Join me on Therayu - the easiest way to book physio, yoga & Ayurveda consultations!\n$appLink';
  final uri = Uri(
    scheme: 'sms',
    path: '',
    queryParameters: {'body': message},
  );
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else {
    // Fallback: copy to clipboard
    await Clipboard.setData(const ClipboardData(text: message));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('App link copied to clipboard!')),
      );
    }
  }
}

/// Quick Actions Widget
Widget _buildQuickAction({
  required BuildContext context,
  required IconData icon,
  required String label,
  required VoidCallback? onTap,
}) {
  return Expanded(
    child: InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(46),
            ),
            child: Icon(icon, size: 22, color: const Color(0XFF3FA5B1)),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: Colors.white,
              letterSpacing: -0.2,
              height: 1.2,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Stat Card Widget
Widget _buildStatCard(
  String title,
  String? value,
  String? subtitle,
  IconData icon, {
  Color subtitleColor = const Color(0XFF3FA5B1),
}) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0XFFE9E9E9),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Color(0XFFFFBB39), size: 26),
              SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.32,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (value == null) ...[
            Container(
              padding: EdgeInsets.only(bottom: 20),
              child: SizedBox(
                width: 100,
                height: 10,
                child: LinearProgressIndicator(),
              ),
            ),
          ] else ...[
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Color(0XFF0A3547),
              ),
            ),
          ],
          Text(
            subtitle ?? "",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.32,
              color: subtitleColor,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Online vs In-person / Home tag shown on each appointment.
Widget _dashboardModeTag(AppointmentMode mode) {
  final (label, icon, color) = switch (mode) {
    AppointmentMode.online =>
      ('Online', Icons.videocam_rounded, const Color(0xFF3FA5B1)),
    AppointmentMode.inPerson =>
      ('In-person', Icons.person_pin_circle_rounded, const Color(0xFF7E57C2)),
    AppointmentMode.homeVisit =>
      ('Home visit', Icons.home_rounded, const Color(0xFFF59E0B)),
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
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    ),
  );
}

/// Schedule Card Widget
/// Actions for an upcoming appointment, shown when the doctor taps a card on
/// the home dashboard: chat with the patient or open their profile.
void _showAppointmentActions(BuildContext context, Appointment appointment) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    // Let the sheet grow past the default ~50% and scroll if the action list
    // is taller than the screen, so it never RenderFlex-overflows on the bottom.
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.85,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Icon(Icons.event_note_outlined, color: Color(0xFF3FA5B1)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    appointment.patientName,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Color(0xFF0A3547),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline, color: Color(0xFF3FA5B1)),
            title: const Text('Chat with patient'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context, rootNavigator: true).pushNamed(
                'chat',
                arguments: {
                  'appointmentId': appointment.id,
                  'patientName': appointment.patientName,
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined, color: Color(0xFF3FA5B1)),
            title: const Text('Documents'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => DocumentsScreen(
                    recipientId: appointment.patientId,
                    recipientRole: 'PATIENT',
                    appointmentId: appointment.id,
                    title: 'Patient Documents',
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.biotech_outlined, color: Color(0xFF3FA5B1)),
            title: const Text('Lab reports'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => DoctorLabReportsScreen(
                    patientId: appointment.patientId,
                    patientName: appointment.patientName,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_outline, color: Color(0xFF3FA5B1)),
            title: const Text('View patient profile'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushNamed(
                'patient_profile',
                arguments: appointment.patientId,
              );
            },
          ),
          // Same clinical actions as the schedule list, for online + in-person.
          ListTile(
            leading: const Icon(Icons.assignment_outlined, color: Color(0xFF3FA5B1)),
            title: const Text('Add / Edit assessment'),
            onTap: () {
              Navigator.pop(ctx);
              showAssessmentTypePicker(context,
                  appointmentId: appointment.id, patientId: appointment.patientId);
            },
          ),
          // CR10: Exercise / Meditation / Medicine.
          ListTile(
            leading: const Icon(Icons.healing_outlined, color: Color(0xFF3FA5B1)),
            title: const Text('Treatment plan'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context, rootNavigator: true).pushNamed(
                'treatment_plan',
                arguments: {
                  'appointmentId': appointment.id,
                  'patientId': appointment.patientId,
                },
              );
            },
          ),
          // CR14: Progressive assessment — only meaningful on a return visit.
          ListTile(
            leading: const Icon(Icons.trending_up, color: Color(0xFF3FA5B1)),
            title: const Text('Progressive assessment'),
            onTap: () async {
              Navigator.pop(ctx);
              final messenger = ScaffoldMessenger.of(context);
              final nav = Navigator.of(context, rootNavigator: true);
              final eligible = await ProgressiveAssessmentService()
                  .isEligible(appointment.id);
              if (eligible) {
                nav.pushNamed('progressive_assessment',
                    arguments: {'appointmentId': appointment.id});
              } else {
                messenger.showSnackBar(const SnackBar(
                  content: Text(
                      'Progressive assessment is available from the patient\'s 2nd visit.'),
                ));
              }
            },
          ),
          if (appointment.rawStatus == 'SCHEDULED' ||
              appointment.rawStatus == 'CONFIRMED')
            ListTile(
              leading: const Icon(Icons.check_circle_outline, color: Color(0xFF0AB41E)),
              title: const Text('Mark complete'),
              onTap: () {
                Navigator.pop(ctx);
                _updateAppointmentStatus(context, appointment.id, 'COMPLETED');
              },
            ),
          if (appointment.rawStatus != 'COMPLETED' &&
              appointment.rawStatus != 'CANCELLED' &&
              appointment.rawStatus != 'REJECTED')
            ListTile(
              leading: const Icon(Icons.cancel_outlined, color: Colors.red),
              title: const Text('Cancel appointment',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(ctx);
                _updateAppointmentStatus(context, appointment.id, 'CANCELLED');
              },
            ),
          const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

Future<void> _updateAppointmentStatus(
    BuildContext context, int appointmentId, String status) async {
  final messenger = ScaffoldMessenger.of(context);
  final bloc = context.read<DoctorDashboardBloc>();
  try {
    await DoctorServices().updateAppointmentStatus(appointmentId, status);
    bloc.add(LoadDoctorDashboard()); // refresh the schedule
    if (status == 'COMPLETED') {
      // Guided follow-up: assign exercises → prescription → finish.
      if (!context.mounted) return;
      await runPostCompletionFlow(context, appointmentId: appointmentId);
      return;
    }
    messenger.showSnackBar(const SnackBar(
      content: Text('Appointment cancelled'),
    ));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Could not update: $e')));
  }
}

Widget _buildScheduleCard({
  required BuildContext context,
  required Appointment appointment,
}) {
  return Padding(
    padding: const EdgeInsets.only(left: 18, right: 18),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _showAppointmentActions(context, appointment),
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      offset: Offset(0, 2),
                      blurRadius: 4,
                      spreadRadius: 0,
                      color: const Color(0xFF000000).withAlpha(35),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: appointment.patientImageUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image(
                                image: NetworkImage(
                                  appointment.patientImageUrl,
                                ),
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(Icons.person, size: 20),
                    ),
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 13,
                        decoration: BoxDecoration(
                          gradient:
                              AppointmentHelper.isAppointmentStarted(
                                appointment.appointmentDateTime,
                              )
                              ? null
                              : const LinearGradient(
                                  colors: [
                                    Color(secondaryColor),
                                    Color(0xFF6BBBCD),
                                  ],
                                ),
                          color:
                              AppointmentHelper.isAppointmentStarted(
                                appointment.appointmentDateTime,
                              )
                              ? const Color(0xFFFFBB39)
                              : null,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFFFFFFFF),
                            width: 0.4,
                          ),
                        ),
                        child: Center(
                          child: AppointmentHelper.getAppointmentModeIcon(
                            appointment.mode,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appointment.patientName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                      color: Color(0xFF0A3547),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppointmentHelper.formatAppointmentTime(
                      appointment.appointmentDateTime,
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _dashboardModeTag(appointment.mode),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color:
                      appointment.appointmentDateTime
                              .difference(DateTime.now())
                              .inMinutes >
                          5
                      ? const Color(0xFF0AB41E).withAlpha(25)
                      : const Color(0xFFFFBB39).withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  AppointmentHelper.getTimeRemaining(
                    appointment.appointmentDateTime,
                  ),
                  style: TextStyle(
                    color:
                        appointment.appointmentDateTime
                                .difference(DateTime.now())
                                .inMinutes >
                            5
                        ? const Color(0xFF0AB41E)
                        : const Color(0xFFFFBB39),
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    height: 1.7,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
          if (appointment.mode == AppointmentMode.online)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: SlideToCallButton(
                text: 'Swipe to start call',
                height: 38,
                onConfirm: () async {
                  final now = DateTime.now();
                  final allowedTime = appointment.appointmentDateTime
                      .subtract(const Duration(minutes: 5));
                  if (now.isBefore(allowedTime)) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(const SnackBar(
                        content: Text("Meeting will open 5 minutes before"),
                      ));
                    return false;
                  }
                  try {
                    final result = await CallApiService.startCall(appointment.id);
                    if (!context.mounted) return false;
                    // Same native WebRTC screen on every platform —
                    // flutter_webrtc supports web, and the legacy iframe
                    // meeting page was blocked in browsers (HTTP-only origin).
                    Navigator.of(context, rootNavigator: true).pushNamed(
                      'live_consultation',
                      arguments: {
                        'appointmentId': result.appointmentId,
                        'meetingId': result.meetingId,
                        'wsUrl': result.wsUrl,
                        'patientName': appointment.patientName,
                        'patientCondition': appointment.complaint.isNotEmpty
                            ? appointment.complaint
                            : 'Online Consultation',
                        'appointmentDateTime': appointment.appointmentDateTime,
                      },
                    );
                    return true;
                  } catch (e) {
                    if (!context.mounted) return false;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Couldn't start the call. Please try again.")),
                    );
                    return false;
                  }
                },
                appointmentTime: appointment.appointmentDateTime,
              ),
            ),
        ],
      ),
    ),
    ),
  );
}

class _NotificationBell extends StatefulWidget {
  const _NotificationBell();

  @override
  State<_NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<_NotificationBell> {
  final _service = NotificationService();
  int _unreadCount = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _poll();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    try {
      final list = await _service.fetchNotifications();
      if (mounted) {
        setState(() => _unreadCount = list.where((n) => !n.isRead).length);
      }
    } catch (e) {
      debugPrint('Notification poll failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const DoctorNotificationsScreen()),
        );
        _poll();
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none, size: 30, color: Colors.white),
          if (_unreadCount > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints:
                    const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  _unreadCount > 9 ? '9+' : '$_unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileCompletionBanner extends StatelessWidget {
  final VoidCallback onTap;
  final List<String> incompleteItems;
  const _ProfileCompletionBanner({
    required this.onTap,
    this.incompleteItems = const [],
  });

  @override
  Widget build(BuildContext context) {
    // Spell out exactly what's still pending so the doctor knows what to fix —
    // and why it matters (they aren't shown to patients until it's complete).
    final pending = incompleteItems.isEmpty
        ? 'Some details are still pending.'
        : 'Pending: ${incompleteItems.join(', ')}.';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFFCA28), width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFECB3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.assignment_late_outlined,
                    color: Color(0xFFF57F17), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Complete your profile',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(0xFF5D4037),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Patients can't find you until it's complete. $pending",
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        height: 1.35,
                        color: Color(0xFF795548),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: Color(0xFFF57F17)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
