import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:url_launcher/url_launcher.dart';

class CallSummary extends StatefulWidget {
  final int callDurationSeconds;
  final String patientName;
  final DateTime appointmentDateTime;
  final int? appointmentId;

  const CallSummary({
    super.key,
    required this.callDurationSeconds,
    required this.patientName,
    required this.appointmentDateTime,
    this.appointmentId,
  });

  @override
  State<CallSummary> createState() => _CallSummaryState();
}

class _CallSummaryState extends State<CallSummary> {
  final _treatmentPlanCtrl = TextEditingController();

  @override
  void dispose() {
    _treatmentPlanCtrl.dispose();
    super.dispose();
  }

  int get callDurationSeconds => widget.callDurationSeconds;
  String get patientName => widget.patientName;
  DateTime get appointmentDateTime => widget.appointmentDateTime;

  String _formatSummaryDuration(int seconds) {
    if (seconds < 60) {
      return '$seconds sec${seconds == 1 ? '' : 's'}';
    }
    final minutes = seconds ~/ 60;
    final hours = minutes ~/ 60;
    final remMinutes = minutes % 60;

    if(hours > 0){
      final hr = '$hours hr${hours > 1 ? 's' : ''}';
      return remMinutes == 0
          ? hr
          : '$hr $remMinutes min${remMinutes > 1 ? 's' : ''}';
    }
    return '$remMinutes min${remMinutes > 1 ? 's' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final durationLabel = _formatSummaryDuration(callDurationSeconds);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color(0xfb3FA5B1),
        title: const Text(
          'Call Ended',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Text(
                      'Call Summary',
                      style: TextStyle(
                        color: Color(0xfb0A3547),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.lightGreen.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.lightGreen.shade50),
                      ),
                      child: Center(
                        child: Text(
                          "Completed",
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: "Poppins",
                            color: Color(0xfb0AB41E),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundImage: AssetImage(
                        'assets/images/patient_profile_picture.jpg',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patientName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              fontFamily: "Poppins",
                              color: Color(0xff0A3547),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            DateFormat('MMM d, yyyy    • hh:mm a').format(appointmentDateTime),
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xfb939393),
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Divider(thickness: 1),
              Padding(
                padding: const EdgeInsets.only(left: 24.0, right: 24, top: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text(
                      "Duration: $durationLabel",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xfb939393),
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.videocam_outlined,
                      size: 16,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      "Video Consultation",
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xfb939393),
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Consultation Notes",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Poppins",
                        color: Color(0xfb939393),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Symptoms",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "• Knee Pain",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xfb8B919E),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const Text(
                      "• Stiffness",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xfb8B919E),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Treatment Plan
                    const Text(
                      "Treatment Plan",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _treatmentPlanCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: "Enter Treatment Plan",
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Poppins',
                          color: Color(0xfb939393),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xfb3FA5B1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xfb939393),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    TipsCard(
                      assetPath: "assets/icons/dumbbell_filled.svg",
                      title: "Exercise Program",
                      subtitle: "Daily stretching and strengthening exercises",
                    ),
                    SizedBox(height: 8),
                    TipsCard(
                      assetPath: "assets/icons/pain_management_outlined.svg",
                      title: "Pain Management",
                      subtitle: "Ice Therapy for 15 minutes, 3 times daily",
                    ),
                    SizedBox(height: 36),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _shareNote(context),
                            icon: SvgPicture.asset(
                              'assets/icons/share_filled.svg',
                              colorFilter: const ColorFilter.mode(Color(0xFF35A5B1), BlendMode.srcIn),
                            ),
                            label: const Text(
                              "Share Note",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF35A5B1),
                                fontFamily: "Poppins",
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: const BorderSide(color: Color(0xFF35A5B1)),
                              foregroundColor: const Color(0xFF35A5B1),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _suggestLab(context),
                            icon: SvgPicture.asset(
                              'assets/icons/find_lab.svg',
                              height: 18,
                              width: 18,
                              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                            ),
                            label: const Text(
                              "Suggest Lab",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                fontFamily: "Poppins",
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: const Color(0xFF35A5B1),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (widget.appointmentId != null) ...[
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('What would you like to do?',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Color(0xFF0A3547))),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _actionBtn(
                              icon: Icons.assignment_outlined,
                              label: 'Add / Edit\nAssessment',
                              filled: false,
                              onTap: () => Navigator.of(context, rootNavigator: true)
                                  .pushNamed('add_assessment', arguments: {
                                'appointmentId': widget.appointmentId,
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _actionBtn(
                              icon: Icons.videocam_outlined,
                              label: 'Call\nAgain',
                              filled: false,
                              onTap: () => Navigator.of(context).maybePop(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: _actionBtn(
                          icon: Icons.check_circle_outline,
                          label: 'Mark appointment complete',
                          filled: true,
                          onTap: _markComplete,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context, rootNavigator: true)
                            .pushNamedAndRemoveUntil('home', (_) => false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A3547),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          widget.appointmentId != null
                              ? 'Keep as is — Back to Home'
                              : 'Back to Home',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required bool filled,
    required VoidCallback onTap,
  }) {
    final teal = const Color(0xfb3FA5B1);
    return filled
        ? ElevatedButton.icon(
            onPressed: onTap,
            icon: Icon(icon, size: 18),
            label: Text(label,
                style: const TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          )
        : OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: teal,
              side: BorderSide(color: teal),
              padding: const EdgeInsets.symmetric(vertical: 11),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18),
                const SizedBox(height: 4),
                Text(label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.2)),
              ],
            ),
          );
  }

  Future<void> _markComplete() async {
    final id = widget.appointmentId;
    if (id == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context, rootNavigator: true);
    try {
      await DoctorServices().updateAppointmentStatus(id, 'COMPLETED');
      messenger.showSnackBar(
        const SnackBar(content: Text('Appointment marked complete.')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't update. Try again.")),
      );
      return;
    }
    nav.pushNamedAndRemoveUntil('home', (_) => false);
  }

  Future<void> _shareNote(BuildContext context) async {
    final date = DateFormat('MMM d, yyyy').format(appointmentDateTime);
    final duration = _formatSummaryDuration(callDurationSeconds);
    final text =
        'Call Summary - Therayu\n\nPatient: $patientName\nDate: $date\nDuration: $duration\n\nSent via Therayu Doctor App';
    final encodedText = Uri.encodeComponent(text);

    // Try WhatsApp first
    final waUri = Uri.parse('whatsapp://send?text=$encodedText');
    if (await canLaunchUrl(waUri)) {
      await launchUrl(waUri);
      return;
    }
    // Fall back to email
    final subject = Uri.encodeComponent('Call Summary – $patientName ($date)');
    final emailUri = Uri.parse('mailto:?subject=$subject&body=$encodedText');
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
      return;
    }
    // Fall back to SMS
    final smsUri = Uri(scheme: 'sms', path: '', queryParameters: {'body': text});
    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No messaging app found to share the note')),
      );
    }
  }

  void _suggestLab(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Suggest Lab', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        content: const Text(
          'Ask the patient to visit a nearby certified diagnostic lab for the recommended tests. '
          'Lab integration will be available in a future update.',
          style: TextStyle(fontFamily: 'Poppins'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class TipsCard extends StatelessWidget {
  final String assetPath;
  final String title;
  final String subtitle;
  const TipsCard({
    super.key,
    required this.assetPath,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromARGB(238, 217, 249, 246),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: SvgPicture.asset(assetPath, height: 20, width: 20),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            fontFamily: "Poppins",
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'Poppins',
            color: Color(0xfb939393),
          ),
        ),
      ),
    );
  }
}
