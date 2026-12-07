import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/models/schedule_model.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/services/call_service.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/enums.dart';

class TreatmentTab extends StatefulWidget {
  const TreatmentTab({super.key});

  @override
  State<TreatmentTab> createState() => _TreatmentTabState();
}

class _TreatmentTabState extends State<TreatmentTab> {
  final _service = AppointmentService();
  List<ScheduleModel> _appointments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final raw = await _service.getSchedule();
      final models = raw.map((e) => ScheduleModel.fromJson(e)).toList();
      // Keep only doctor appointments, sorted by time
      final doctor = models
          .where((s) => s.category == AppointmentCategory.doctor)
          .toList()
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      if (mounted) setState(() { _appointments = doctor; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _cancel(ScheduleModel appt) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: const Text('Are you sure you want to cancel this appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
            child: const Text('Yes, Cancel', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || appt.appointmentId == null) return;
    try {
      await _service.cancelAppointment(appt.appointmentId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Appointment cancelled')),
        );
        _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't cancel the appointment. Please try again.")),
        );
      }
    }
  }

  Future<void> _join(ScheduleModel appt) async {
    final id = appt.appointmentId;
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Call has not been started by the doctor yet')),
      );
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    try {
      final callInfo = await CallService.getCallInfo(id);
      navigator.pushNamed('video_call', arguments: {
        'meetingId': callInfo.meetingId,
        'wsUrl': callInfo.wsUrl,
        'doctorName': appt.providerName,
      });
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Call has not been started by the doctor yet')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text("Couldn't load appointments. Please try again.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.medical_services_outlined, size: 56, color: Color(0xFFD0D0D0)),
            const SizedBox(height: 16),
            const Text(
              'No appointments yet',
              style: TextStyle(
                fontFamily: 'PoppinsRegular', fontSize: 15,
                fontWeight: FontWeight.w500, color: Color(0xFF9B9B9B),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Your doctor appointments will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'PoppinsRegular', fontSize: 12,
                color: Color(0xFFB0B0B0), height: 1.5,
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _appointments.length,
        itemBuilder: (_, i) => _AppointmentCard(
          appointment: _appointments[i],
          onJoin: () => _join(_appointments[i]),
          onReschedule: () => Navigator.of(context, rootNavigator: true)
              .pushNamed('book_appointment'),
          onCancel: () => _cancel(_appointments[i]),
        ),
      ),
    );
  }
}

// ─── Appointment Card ────────────────────────────────────────────────────────

class _AppointmentCard extends StatelessWidget {
  final ScheduleModel appointment;
  final VoidCallback onJoin;
  final VoidCallback onReschedule;
  final VoidCallback onCancel;

  const _AppointmentCard({
    required this.appointment,
    required this.onJoin,
    required this.onReschedule,
    required this.onCancel,
  });

  String get _timeLabel {
    final dt = appointment.scheduledAt;
    final date = DateFormat('EEE, MMM d').format(dt);
    final time = DateFormat('h:mm a').format(dt);
    return '$date • $time';
  }

  String get _statusLabel {
    switch (appointment.status) {
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.rejected:
        return 'Rejected';
      case AppointmentStatus.reschedule:
        return 'Reschedule';
      default:
        return 'Confirmed';
    }
  }

  Color get _statusColor {
    switch (appointment.status) {
      case AppointmentStatus.cancelled:
      case AppointmentStatus.rejected:
        return const Color(0xFFE53935);
      case AppointmentStatus.reschedule:
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF1DB954);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCancelled = appointment.status == AppointmentStatus.cancelled ||
        appointment.status == AppointmentStatus.rejected;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(activeColor).withValues(alpha: 0.15),
                  child: const Icon(Icons.person, color: Color(activeColor)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dr. ${appointment.providerName}',
                        style: const TextStyle(
                          fontFamily: 'PoppinsRegular', fontSize: 15,
                          fontWeight: FontWeight.w600, color: Color(primaryColor),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        appointment.title,
                        style: const TextStyle(
                          fontFamily: 'PoppinsRegular', fontSize: 12,
                          color: Color(0xFF9B9B9B),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel,
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular', fontSize: 11,
                      fontWeight: FontWeight.w600, color: _statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF0F0F0)),

          // Time + mode
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF9B9B9B)),
                const SizedBox(width: 4),
                Text(_timeLabel,
                    style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 12, color: Color(0xFF9B9B9B))),
                const Spacer(),
                const Icon(Icons.videocam_rounded, size: 14, color: Color(activeColor)),
                const SizedBox(width: 4),
                const Text('Video Consultation',
                    style: TextStyle(fontFamily: 'PoppinsRegular', fontSize: 12,
                        fontWeight: FontWeight.w500, color: Color(activeColor))),
              ],
            ),
          ),

          if (!isCancelled) ...[
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: _ActionButton(label: 'Join', isPrimary: true, onTap: onJoin),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ActionButton(label: 'Reschedule', isPrimary: false, onTap: onReschedule),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ActionButton(
                      label: 'Cancel', isPrimary: false, isDestructive: true, onTap: onCancel),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final bool isPrimary;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.isPrimary,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color textColor;
    final Border? border;

    if (isPrimary) {
      bg = const Color(activeColor);
      textColor = Colors.white;
      border = null;
    } else if (isDestructive) {
      bg = const Color(0xFFFFEEEE);
      textColor = const Color(0xFFE53935);
      border = Border.all(color: const Color(0xFFE53935).withValues(alpha: 0.4));
    } else {
      bg = const Color(0xFFF5F5F5);
      textColor = const Color(primaryColor);
      border = null;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8), border: border),
        child: Text(label,
            style: TextStyle(fontFamily: 'PoppinsRegular', fontSize: 13,
                fontWeight: FontWeight.w600, color: textColor)),
      ),
    );
  }
}
