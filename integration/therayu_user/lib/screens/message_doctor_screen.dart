import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/schedule_model.dart';
import 'package:therayu_user/screens/chat_screen.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// Between-visit messaging entry point. Chat is appointment-scoped, so this
/// resolves the patient's most recent appointment and opens its thread —
/// letting the patient message their doctor without an active call.
class MessageDoctorScreen extends StatefulWidget {
  const MessageDoctorScreen({super.key});

  @override
  State<MessageDoctorScreen> createState() => _MessageDoctorScreenState();
}

class _MessageDoctorScreenState extends State<MessageDoctorScreen> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _resolveAndOpen();
  }

  Future<void> _resolveAndOpen() async {
    try {
      final raw = await AppointmentService().getSchedule();
      final schedules =
          raw.map((e) => ScheduleModel.fromJson(e)).toList();
      final withId =
          schedules.where((s) => s.appointmentId != null).toList();
      if (withId.isEmpty) {
        setState(() {
          _loading = false;
          _error = AppLocalizations.of(context).msgNeedAppointment;
        });
        return;
      }
      // Most recent by scheduled time.
      withId.sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
      final latest = withId.first;
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            appointmentId: latest.appointmentId!,
            doctorName: latest.providerName,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context).msgOpenError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: Text(
          AppLocalizations.of(context).rowMessageDoctor,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
      ),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator(color: Color(secondaryColor))
            : Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.chat_bubble_outline_rounded,
                        size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      _error ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontFamily: 'PoppinsRegular', color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _loading = true;
                          _error = null;
                        });
                        _resolveAndOpen();
                      },
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(secondaryColor)),
                      child: Text(AppLocalizations.of(context).actionRetry),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
