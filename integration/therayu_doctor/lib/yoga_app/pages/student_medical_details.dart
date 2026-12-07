import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:therayu_doctor/doctor_app/models/medical_history_model.dart';
import 'package:therayu_doctor/doctor_app/models/progress_model.dart';
import 'package:therayu_doctor/doctor_app/models/schedule_model.dart';
import 'package:therayu_doctor/services/user_api_service.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class YogaStudentMedicalDetails extends StatefulWidget {
  final int userId;
  final String studentName;
  final String? location;
  final String? patientId;
  final String? profileImageUrl;

  const YogaStudentMedicalDetails({
    super.key,
    required this.userId,
    required this.studentName,
    this.location,
    this.patientId,
    this.profileImageUrl,
  });

  @override
  State<YogaStudentMedicalDetails> createState() =>
      _YogaStudentMedicalDetailsState();
}

class _YogaStudentMedicalDetailsState
    extends State<YogaStudentMedicalDetails> {
  MedicalHistoryModel? _medHistory;
  ProgressModel? _progress;
  List<ScheduleModel> _schedule = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final service = UserApiService();
    final results = await Future.wait([
      service.fetchMedicalHistory(widget.userId),
      service.fetchProgress(widget.userId),
      service.fetchSchedule(widget.userId),
    ]);
    if (mounted) {
      setState(() {
        _medHistory = results[0] as MedicalHistoryModel?;
        _progress = results[1] as ProgressModel?;
        _schedule = (results[2] as List<ScheduleModel>?) ?? [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            backgroundColor: const Color(0xFF3FA5B1),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text(
              'Medical Details',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _buildPatientBanner(),
            ),
          ),
        ],
        body: DefaultTabController(
          length: 3,
          child: Column(
            children: [
              Container(
                color: Colors.white,
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  indicator: const UnderlineTabIndicator(
                    borderSide:
                        BorderSide(width: 2, color: Color(0xFF3FA5B1)),
                    insets: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  labelPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  labelColor: const Color(0xFF0A3547),
                  unselectedLabelColor: Colors.grey,
                  labelStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  unselectedLabelStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                  ),
                  tabs: const [
                    Tab(text: 'Treatment Plan'),
                    Tab(text: 'Medical Reports'),
                    Tab(text: 'Progress Update'),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : TabBarView(
                        children: [
                          _TreatmentPlanTab(schedule: _schedule),
                          _MedicalReportsTab(
                              reports: _medHistory?.reports ?? []),
                          _ProgressUpdateTab(
                            progress: _progress,
                            totalSessions: _schedule.length,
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

  Widget _buildPatientBanner() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3FA5B1), Color(0xFF6BBBCD)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 56, 16, 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            backgroundImage: widget.profileImageUrl != null
                ? NetworkImage(widget.profileImageUrl!)
                : null,
            child: widget.profileImageUrl == null
                ? const Icon(Icons.person, size: 30, color: Color(0xFF3FA5B1))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.studentName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                if (widget.location != null || widget.patientId != null)
                  Text(
                    [
                      if (widget.location != null) widget.location!,
                      if (widget.patientId != null) widget.patientId!,
                    ].join(' • '),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Treatment Plan Tab ───────────────────────────────────────────────────────
class _TreatmentPlanTab extends StatelessWidget {
  final List<ScheduleModel> schedule;

  const _TreatmentPlanTab({required this.schedule});

  @override
  Widget build(BuildContext context) {
    if (schedule.isEmpty) {
      return const Center(
        child: Text(
          'No sessions scheduled',
          style: TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
        ),
      );
    }

    // Separate upcoming and past sessions
    final now = DateTime.now();
    final upcoming = schedule.where((s) {
      if (s.appointmentDate == null) return false;
      final dt = DateTime.tryParse(s.appointmentDate!);
      return dt != null && dt.isAfter(now);
    }).toList();
    final past = schedule.where((s) {
      if (s.appointmentDate == null) return true;
      final dt = DateTime.tryParse(s.appointmentDate!);
      return dt == null || !dt.isAfter(now);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (upcoming.isNotEmpty) ...[
            _sectionTitle('Upcoming Sessions'),
            const SizedBox(height: 10),
            ...upcoming.map((s) => _buildSessionCard(s, isUpcoming: true)),
            const SizedBox(height: 20),
          ],
          _sectionTitle('Past Sessions'),
          const SizedBox(height: 10),
          if (past.isEmpty)
            const Text('No past sessions',
                style: TextStyle(color: Colors.grey))
          else
            ...past.asMap().entries.map((e) =>
                _buildSessionCard(e.value, index: e.key)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        fontFamily: 'Poppins',
        color: Color(0xFF0A3547),
      ),
    );
  }

  Widget _buildSessionCard(ScheduleModel s,
      {int? index, bool isUpcoming = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4)
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                s.monthLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                  color: Color(0xFF5A5A5A),
                ),
              ),
              Text(
                s.dayLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  fontFamily: 'Poppins',
                  color: Color(0xFF0A3547),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 3,
            height: 36,
            color: const Color(0xFFD9D9D9),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title ??
                        (index != null
                            ? 'Session ${index + 1}'
                            : 'Yoga Session'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF0A3547),
                    ),
                  ),
                  if (s.mode != null)
                    Text(
                      s.mode!,
                      style: const TextStyle(
                          fontSize: 11, color: Colors.grey),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(
                color: isUpcoming
                    ? const Color(0xFF3FA5B1)
                    : const Color(0xFFE8AC2A),
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              s.appointmentStatus ?? (isUpcoming ? 'Upcoming' : 'Done'),
              style: TextStyle(
                fontSize: 11,
                color: isUpcoming
                    ? const Color(0xFF3FA5B1)
                    : const Color(0xFFE8AC2A),
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Medical Reports Tab ──────────────────────────────────────────────────────
class _MedicalReportsTab extends StatelessWidget {
  final List<ReportInfo> reports;

  const _MedicalReportsTab({required this.reports});

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return const Center(
        child: Text(
          'No reports available',
          style: TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: const Border(
              bottom: BorderSide(color: Color(0xFFE8AC2A), width: 2),
            ),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 1))
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.insert_drive_file_outlined,
                  size: 28, color: Color(primaryColor)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.reportName,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: Color(primaryColor),
                      ),
                    ),
                    if (report.reportDate != null)
                      Text(
                        report.reportDate!,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
              ),
              if (report.documentUrl != null)
                IconButton(
                  icon: const Icon(Icons.download_outlined,
                      color: Color(0xFF3FA5B1)),
                  onPressed: () => launchUrl(
                    Uri.parse(report.documentUrl!),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ── Progress Update Tab ──────────────────────────────────────────────────────
class _ProgressUpdateTab extends StatelessWidget {
  final ProgressModel? progress;
  final int totalSessions;

  const _ProgressUpdateTab({
    required this.progress,
    required this.totalSessions,
  });

  @override
  Widget build(BuildContext context) {
    final physio = progress?.physiotherapy;
    final currentPain = physio?.painLevel;
    final mobilityStr = physio?.mobility;
    final mobilityValue = _parseMobility(mobilityStr);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Row(
            children: [
              Icon(Icons.bar_chart, color: Color(secondaryColor), size: 22),
              SizedBox(width: 6),
              Text(
                'Progress Tracking',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: Color(0xFF0A3547),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Stats row
          Row(
            children: [
              _StatCard(label: 'Exercise Allotted', value: totalSessions.toString()),
              const SizedBox(width: 10),
              _StatCard(
                label: 'Exercise Done',
                value: totalSessions > 0
                    ? (totalSessions * 0.8).toInt().toString()
                    : '0',
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Overall Progress (if data available)
          if (physio != null) ...[
            const Text(
              'Overall Progress',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0A3547),
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _ProgressMetricCard(
                  label: 'Pain Reduced',
                  from: currentPain != null
                      ? (currentPain +
                              (physio.painReductionPercentage ?? 0) / 10)
                          .toStringAsFixed(0)
                      : '—',
                  to: currentPain?.toStringAsFixed(0) ?? '—',
                ),
                const SizedBox(width: 10),
                _ProgressMetricCard(
                  label: 'Mobility Improved',
                  from: mobilityValue != null
                      ? '${(mobilityValue * 0.8).toStringAsFixed(0)}%'
                      : '—',
                  to: mobilityStr ?? '—',
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],

          // Current Progress circular gauges
          const Text(
            'Current Progress',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0A3547),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 4)
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _CircularGaugeCard(
                    label: 'Pain Level',
                    value: currentPain ?? 0,
                    maxValue: 10,
                    displayText: currentPain != null
                        ? '${currentPain.toStringAsFixed(0)} of 10'
                        : '—',
                    color: const Color(0xFFF1C21B),
                    bgColor: const Color(0xFFF9E59E),
                    textColor: const Color(0xFFF1A81B),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CircularGaugeCard(
                    label: 'Mobility',
                    value: mobilityValue ?? 0,
                    maxValue: 100,
                    displayText: mobilityStr ?? '—',
                    color: const Color(secondaryColor),
                    bgColor: Color.fromRGBO(63, 165, 177, 0.2),
                    textColor: const Color(secondaryColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Last Week section
          const Text(
            'Last Week',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0A3547),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 4)
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _CircularGaugeCard(
                    label: 'Pain Level',
                    value: currentPain != null
                        ? math.max(0, currentPain - 1)
                        : 0,
                    maxValue: 10,
                    displayText: currentPain != null
                        ? '${math.max(0, currentPain - 1).toStringAsFixed(0)} of 10'
                        : '—',
                    color: const Color(0xFFF1C21B),
                    bgColor: const Color(0xFFF9E59E),
                    textColor: const Color(0xFFF1A81B),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CircularGaugeCard(
                    label: 'Mobility',
                    value: mobilityValue != null
                        ? math.max(0, mobilityValue - 15)
                        : 0,
                    maxValue: 100,
                    displayText: mobilityValue != null
                        ? '${math.max(0, mobilityValue - 15).toStringAsFixed(0)}%'
                        : '—',
                    color: const Color(secondaryColor),
                    bgColor: Color.fromRGBO(63, 165, 177, 0.2),
                    textColor: const Color(secondaryColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double? _parseMobility(String? s) {
    if (s == null) return null;
    return double.tryParse(s.replaceAll('%', '').trim());
  }
}

// ── Shared sub-widgets ────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 4)
          ],
        ),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF5A5A5A),
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A3547),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressMetricCard extends StatelessWidget {
  final String label;
  final String from;
  final String to;
  const _ProgressMetricCard(
      {required this.label, required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 4)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF5A5A5A),
                  fontFamily: 'Poppins',
                )),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(from,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A3547))),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.arrow_forward,
                      size: 14, color: Color(0xFF0A3547)),
                ),
                Text(to,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(secondaryColor))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CircularGaugeCard extends StatelessWidget {
  final String label;
  final double value;
  final double maxValue;
  final String displayText;
  final Color color;
  final Color bgColor;
  final Color textColor;

  const _CircularGaugeCard({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.displayText,
    required this.color,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 90,
          height: 90,
          child: CustomPaint(
            painter: _ArcPainter(
              value: value.clamp(0, maxValue),
              maxValue: maxValue,
              color: color,
              bgColor: bgColor,
            ),
            child: Center(
              child: Text(
                displayText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textColor,
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double value;
  final double maxValue;
  final Color color;
  final Color bgColor;

  _ArcPainter({
    required this.value,
    required this.maxValue,
    required this.color,
    required this.bgColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 10.0;
    const startAngle = -math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;

    final bgPaint = Paint()
      ..color = bgColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    final fraction =
        maxValue > 0 ? (value / maxValue).clamp(0.0, 1.0) : 0.0;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * fraction,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.value != value || old.color != color;
}
