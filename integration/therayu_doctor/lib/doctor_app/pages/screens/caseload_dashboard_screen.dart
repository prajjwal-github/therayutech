import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_waitlist_screen.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Caseload overview for the doctor: active patients, weekly load, completion
/// vs no-show, and who to follow up. Aggregated client-side from the
/// appointments the doctor already has.
class CaseloadDashboardScreen extends StatefulWidget {
  const CaseloadDashboardScreen({super.key});

  @override
  State<CaseloadDashboardScreen> createState() =>
      _CaseloadDashboardScreenState();
}

class _CaseloadDashboardScreenState extends State<CaseloadDashboardScreen> {
  late Future<List<Appointment>> _future;
  double? _monthRevenue;

  @override
  void initState() {
    super.initState();
    _future = DoctorServices().fetchAllAppointments();
    _loadRevenue();
  }

  Future<void> _loadRevenue() async {
    try {
      final raw =
          await const FlutterSecureStorage().read(key: 'doctorId') ?? '0';
      final drId = int.tryParse(raw) ?? 0;
      if (drId == 0) return;
      final e = await DoctorServices()
          .getDoctorEarnings(doctorId: drId, period: 'MONTHLY');
      final total = e.earningGraph.data
          .fold<double>(0, (sum, d) => sum + d.amount);
      if (mounted) setState(() => _monthRevenue = total);
    } catch (_) {
      // leave revenue tile as a dash on failure
    }
  }

  Future<void> _refresh() async {
    setState(() => _future = DoctorServices().fetchAllAppointments());
    _loadRevenue();
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0A3547),
        title: const Text(
          'Caseload',
          style: TextStyle(
              fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.hourglass_empty),
            tooltip: 'Waitlist',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const DoctorWaitlistScreen(),
            )),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(secondaryColor),
        onRefresh: _refresh,
        child: FutureBuilder<List<Appointment>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: const [
                SizedBox(height: 160),
                Center(
                  child: Text("Couldn't load caseload.\nPull down to retry.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Poppins', color: Color(0xFF5A5A5A))),
                ),
              ]);
            }
            final all = snap.data ?? [];
            return _buildContent(all);
          },
        ),
      ),
    );
  }

  Widget _buildContent(List<Appointment> all) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));

    final completed =
        all.where((a) => a.status == AppointmentStatus.completed).toList();
    final missed =
        all.where((a) => a.status == AppointmentStatus.missed).toList();
    final cancelled =
        all.where((a) => a.rawStatus.toUpperCase() == 'CANCELLED').toList();
    final upcoming =
        all.where((a) => a.status == AppointmentStatus.upcoming).toList();

    final thisWeek = all.where((a) =>
        a.appointmentDateTime.isAfter(weekStart) &&
        a.appointmentDateTime.isBefore(weekEnd));

    final activePatients =
        upcoming.map((a) => a.patientId).toSet().length;

    final finished = completed.length + missed.length;
    final noShowRate = finished > 0
        ? ((missed.length / finished) * 100).round()
        : 0;

    // Patients with a completed visit but nothing upcoming → need follow-up.
    final upcomingIds = upcoming.map((a) => a.patientId).toSet();
    final followUp = <int, Appointment>{};
    for (final a in completed) {
      if (!upcomingIds.contains(a.patientId)) {
        final existing = followUp[a.patientId];
        if (existing == null ||
            a.appointmentDateTime.isAfter(existing.appointmentDateTime)) {
          followUp[a.patientId] = a;
        }
      }
    }
    final followUpList = followUp.values.toList()
      ..sort((a, b) =>
          b.appointmentDateTime.compareTo(a.appointmentDateTime));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _stat('Active patients', '$activePatients',
                const Color(secondaryColor)),
            const SizedBox(width: 10),
            _stat('Sessions this week', '${thisWeek.length}',
                const Color(0xFF4A90D9)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _stat('Completed', '${completed.length}', const Color(0xFF2E7D32)),
            const SizedBox(width: 10),
            _stat('No-show rate', '$noShowRate%',
                noShowRate >= 25 ? const Color(0xFFC62828) : const Color(0xFFF9A825)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _stat('Upcoming', '${upcoming.length}', const Color(0xFF7B1FA2)),
            const SizedBox(width: 10),
            _stat('Cancelled', '${cancelled.length}', const Color(0xFF8A8A8A)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _stat(
              'Revenue (month)',
              _monthRevenue == null
                  ? '—'
                  : '₹${_monthRevenue!.toStringAsFixed(0)}',
              const Color(0xFF2E7D32),
            ),
            const SizedBox(width: 10),
            _stat('Follow-ups due', '${followUp.length}',
                const Color(0xFFE8842B)),
          ],
        ),
        const SizedBox(height: 22),
        const Text('Needs follow-up',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Color(0xFF0A3547))),
        const SizedBox(height: 4),
        const Text('Seen before, nothing booked next.',
            style: TextStyle(
                fontFamily: 'Poppins', fontSize: 12, color: Color(0xFF8A8A8A))),
        const SizedBox(height: 10),
        if (followUpList.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text('Everyone active has a next session booked 🎉',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: Color(0xFF5A5A5A))),
            ),
          )
        else
          ...followUpList.take(15).map(_followUpTile),
      ],
    );
  }

  Widget _followUpTile(Appointment a) {
    final days = DateTime.now().difference(a.appointmentDateTime).inDays;
    return InkWell(
      onTap: () => Navigator.of(context, rootNavigator: true)
          .pushNamed('patient_profile', arguments: a.patientId),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFEAF6F7),
              backgroundImage: a.patientImageUrl.startsWith('http')
                  ? NetworkImage(a.patientImageUrl)
                  : null,
              child: a.patientImageUrl.startsWith('http')
                  ? null
                  : const Icon(Icons.person, color: Color(secondaryColor)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.patientName,
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(0xFF0A3547))),
                  const SizedBox(height: 2),
                  Text(
                    days <= 0 ? 'Last seen today' : 'Last seen $days day${days == 1 ? '' : 's'} ago',
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Color(0xFF8A8A8A)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF8A8A8A)),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                    color: color)),
            const SizedBox(height: 4),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFF5A5A5A))),
          ],
        ),
      ),
    );
  }
}
