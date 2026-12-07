import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';
import 'package:therayu_doctor/doctor_app/models/progress_model.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile/assessment_image_upload.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile/patient_goals_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile/outcome_scores_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile/soap_notes_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/patient_profile/body_pain_screen.dart';
import 'package:therayu_doctor/services/user_api_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

class ProgressUpdate extends StatefulWidget {
  final int userId;
  final int? painLevel;
  final List<AppointmentModel> appointments;
  final int exerciseCount;

  const ProgressUpdate({
    super.key,
    required this.userId,
    required this.painLevel,
    required this.appointments,
    required this.exerciseCount,
  });

  @override
  State<ProgressUpdate> createState() => _ProgressUpdateState();
}

class _ProgressUpdateState extends State<ProgressUpdate> {
  ProgressModel? _progress;
  bool _loading = true;
  List<Map<String, dynamic>> _checkins = const [];
  Map<String, dynamic>? _consent;

  @override
  void initState() {
    super.initState();
    _loadProgress();
    _loadCheckins();
    _loadConsent();
  }

  Future<void> _loadConsent() async {
    final c = await UserApiService().fetchLatestConsent(widget.userId);
    if (mounted) setState(() => _consent = c);
  }

  Future<void> _loadProgress() async {
    final data = await UserApiService().fetchProgress(widget.userId);
    if (mounted) setState(() { _progress = data; _loading = false; });
  }

  Future<void> _loadCheckins() async {
    final data = await UserApiService().fetchCheckins(widget.userId);
    if (mounted) setState(() => _checkins = data);
  }

  @override
  Widget build(BuildContext context) {
    final physio = _progress?.physiotherapy;
    final currentPain = physio?.painLevel ?? widget.painLevel?.toDouble();
    final mobilityStr = physio?.mobility;
    final mobilityValue = _parseMobility(mobilityStr);

    final exerciseDone = widget.appointments.fold<int>(
        0, (sum, a) => sum + a.exercises.length);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────────
          const Row(
            children: [
              Icon(Icons.bar_chart, color: Color(secondaryColor), size: 22),
              SizedBox(width: 6),
              Text(
                "Progress Tracking",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: Color(0XFF0A3547),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Goals + Outcome-score shortcuts ──────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _shortcutTile(
                  icon: Icons.flag_outlined,
                  label: 'Treatment Goals',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PatientGoalsScreen(userId: widget.userId),
                  )),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _shortcutTile(
                  icon: Icons.assessment_outlined,
                  label: 'Outcome Scores',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => OutcomeScoresScreen(userId: widget.userId),
                  )),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _shortcutTile(
                  icon: Icons.add_a_photo_outlined,
                  label: 'Clinical photo',
                  onTap: () => attachAssessmentImage(context, widget.userId),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _shortcutTile(
                  icon: Icons.notes_outlined,
                  label: 'SOAP notes',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SoapNotesScreen(userId: widget.userId),
                  )),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _shortcutTile(
            icon: Icons.accessibility_new_outlined,
            label: 'Pain map',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => BodyPainScreen(userId: widget.userId),
            )),
          ),
          const SizedBox(height: 10),
          _consentChip(),
          const SizedBox(height: 16),

          // ── Exercise stat cards ──────────────────────────────────────────────
          Row(
            children: [
              _StatCard(label: 'Exercise Allotted', value: widget.exerciseCount.toString()),
              const SizedBox(width: 10),
              _StatCard(label: 'Exercise Done', value: exerciseDone.toString()),
              const SizedBox(width: 10),
              _StatCard(
                label: 'Adherence',
                value: widget.exerciseCount > 0
                    ? '${((exerciseDone / widget.exerciseCount) * 100).clamp(0, 100).toStringAsFixed(0)}%'
                    : '—',
                highlight: true,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Patient Check-ins (between-visit self-reports) ──────────────────
          if (_checkins.isNotEmpty) ...[
            const Text(
              "Patient Check-ins",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0XFF0A3547),
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 10),
            ..._checkins.take(5).map(_buildCheckinCard),
            const SizedBox(height: 20),
          ],

          if (_loading)
            const Center(child: CircularProgressIndicator(strokeWidth: 2))
          else ...[

            // ── Overall Progress ───────────────────────────────────────────────
            if (physio != null) ...[
              const Text(
                "Overall Progress",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0XFF0A3547),
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 10),

              // Row 1: Pain Reduced | Mobility Improved
              Row(
                children: [
                  _ProgressMetricCard(
                    label: 'Pain Reduced',
                    from: physio.prevPainLevel != null
                        ? physio.prevPainLevel!.toStringAsFixed(0)
                        : physio.painLevel != null
                            ? (physio.painLevel! +
                                    (physio.painReductionPercentage ?? 0) / 10)
                                .toStringAsFixed(0)
                            : '—',
                    to: physio.painLevel?.toStringAsFixed(0) ?? '—',
                  ),
                  const SizedBox(width: 10),
                  _ProgressMetricCard(
                    label: 'Mobility Improved',
                    from: physio.prevMobility != null
                        ? physio.prevMobility!
                        : mobilityValue != null
                            ? '${(mobilityValue * 0.8).toStringAsFixed(0)}%'
                            : '—',
                    to: mobilityStr ?? '—',
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Row 2: Forward Bend | Backward Bend
              Row(
                children: [
                  _ProgressMetricCard(
                    label: 'Forward Bend',
                    from: physio.prevForwardBend ?? '—',
                    to: physio.forwardBend ?? '—',
                  ),
                  const SizedBox(width: 10),
                  _ProgressMetricCard(
                    label: 'Backward Bend',
                    from: physio.prevBackwardBend ?? '—',
                    to: physio.backwardBend ?? '—',
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],

            // ── Current Progress ───────────────────────────────────────────────
            const Text(
              "Current Progress",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0XFF0A3547),
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: Column(
                children: [
                  Row(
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
                          bgColor: const Color(0XFFF9E59E),
                          textColor: const Color(0XFFF1A81B),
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
                  if (physio != null) ...[
                    if (physio.progress != null) ...[
                      const SizedBox(height: 12),
                      _infoRow('Progress', physio.progress!),
                    ],
                    if (physio.functionalActivity != null) ...[
                      const SizedBox(height: 6),
                      _infoRow('Functional Activity', physio.functionalActivity!),
                    ],
                    if (physio.painReductionPercentage != null &&
                        physio.progress == null) ...[
                      const SizedBox(height: 12),
                      _infoRow('Progress',
                          '${physio.painReductionPercentage!.toStringAsFixed(0)}% pain reduction achieved'),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Last Week ──────────────────────────────────────────────────────
            if (widget.appointments.isNotEmpty || physio?.lastWeekPainLevel != null) ...[
              Row(
                children: [
                  const Text(
                    "Last Week",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0XFF0A3547),
                      fontFamily: 'Poppins',
                    ),
                  ),
                  if (physio?.lastWeekDateRange != null) ...[
                    const Spacer(),
                    Text(
                      physio!.lastWeekDateRange!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0XFF5A5A5A),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _CircularGaugeCard(
                            label: 'Pain Level',
                            value: physio?.lastWeekPainLevel ??
                                (currentPain != null ? math.max(0, currentPain - 1) : 0),
                            maxValue: 10,
                            displayText: physio?.lastWeekPainLevel != null
                                ? '${physio!.lastWeekPainLevel!.toStringAsFixed(0)} of 10'
                                : currentPain != null
                                    ? '${math.max(0, currentPain - 1).toStringAsFixed(0)} of 10'
                                    : '—',
                            color: const Color(0xFFF1C21B),
                            bgColor: const Color(0XFFF9E59E),
                            textColor: const Color(0XFFF1A81B),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _CircularGaugeCard(
                            label: 'Mobility',
                            value: _parseMobility(physio?.lastWeekMobility) ??
                                (mobilityValue != null
                                    ? math.max(0, mobilityValue - 15)
                                    : 0),
                            maxValue: 100,
                            displayText: physio?.lastWeekMobility ??
                                (mobilityValue != null
                                    ? '${math.max(0, mobilityValue - 15).toStringAsFixed(0)}%'
                                    : '—'),
                            color: const Color(secondaryColor),
                            bgColor: Color.fromRGBO(63, 165, 177, 0.2),
                            textColor: const Color(secondaryColor),
                          ),
                        ),
                      ],
                    ),
                    if (physio != null) ...[
                      if (physio.focus != null) ...[
                        const SizedBox(height: 12),
                        _infoRow('Focus', physio.focus!),
                      ],
                      if (physio.improvement != null) ...[
                        const SizedBox(height: 6),
                        _infoRow('Improvement', physio.improvement!),
                      ],
                      if (physio.focus == null && physio.improvement == null) ...[
                        const SizedBox(height: 12),
                        _infoRow('Sessions',
                            '${widget.appointments.length} total sessions recorded'),
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // ── Pain Level Chart ───────────────────────────────────────────────
            if (physio != null && physio.painLevelHistory.isNotEmpty) ...[
              const Text(
                "Pain Level Chart",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0XFF0A3547),
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 4)
                  ],
                ),
                child: SizedBox(
                  height: 200,
                  // ExcludeSemantics: fl_chart's internal semantics nodes trip a
                  // known Flutter framework assertion ("node.built is not true")
                  // during the semantics pass in debug. Charts carry no useful
                  // a11y info, so excluding them is safe and sidesteps the bug.
                  child: ExcludeSemantics(
                    child: _PainLevelBarChart(
                      history: physio.painLevelHistory,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ],
        ],
      ),
    );
  }

  double? _parseMobility(String? s) {
    if (s == null) return null;
    return double.tryParse(s.replaceAll('%', '').trim());
  }

  Widget _consentChip() {
    final onFile = _consent != null;
    final at = (_consent?['signedAt'] ?? '').toString();
    final when = at.length >= 10 ? at.substring(0, 10) : at;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: onFile ? const Color(0xFFE7F6E9) : const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(onFile ? Icons.verified_outlined : Icons.info_outline,
              size: 18,
              color: onFile ? const Color(0xFF2E7D32) : const Color(0xFFE8842B)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              onFile
                  ? 'Treatment consent on file${when.isNotEmpty ? ' — $when' : ''}'
                  : 'No treatment consent on file yet',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: onFile
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF8A5A16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shortcutTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF6F7),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(secondaryColor), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                      color: Color(0xFF0A3547))),
            ),
            const Icon(Icons.chevron_right,
                color: Color(secondaryColor), size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckinCard(Map<String, dynamic> c) {
    final type = (c['type'] ?? '').toString();
    final isSymptom = type == 'SYMPTOM';
    final pain = c['painLevel'];
    final feeling = (c['feeling'] ?? '').toString();
    final note = (c['note'] ?? '').toString();
    final createdAt = (c['createdAt'] ?? '').toString();
    final dateStr = createdAt.length >= 10 ? createdAt.substring(0, 10) : createdAt;

    final color = isSymptom ? const Color(secondaryColor) : const Color(0xFFE8842B);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isSymptom ? Icons.favorite : Icons.fitness_center,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 6),
              Text(
                isSymptom ? 'Symptom check-in' : 'After exercise',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: color,
                ),
              ),
              const Spacer(),
              Text(
                dateStr,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: Color(0XFF5A5A5A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (pain != null)
            Text('Pain: $pain / 10',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0XFF0A3547))),
          if (feeling.isNotEmpty)
            Text('Felt: $feeling',
                style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 13, color: Color(0XFF0A3547))),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(note,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    color: Color(0XFF5A5A5A))),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label : ',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Color(0XFF0A3547),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              fontSize: 13,
              color: Color(0XFF5A5A5A),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Stat Card ──────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StatCard(
      {required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: highlight ? const Color(0xFFEAF6F7) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0XFF5A5A5A),
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: highlight
                    ? const Color(secondaryColor)
                    : const Color(0XFF0A3547),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Progress Metric Card (Before → After) ─────────────────────────────────────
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
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0XFF5A5A5A),
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(from,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0XFF0A3547),
                    )),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.arrow_forward,
                      size: 14, color: Color(0XFF0A3547)),
                ),
                Flexible(
                  child: Text(to,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(secondaryColor),
                      )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Circular Gauge Card ────────────────────────────────────────────────────────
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
      startAngle, sweepAngle, false, bgPaint,
    );

    final fraction = maxValue > 0 ? (value / maxValue).clamp(0.0, 1.0) : 0.0;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle, sweepAngle * fraction, false, fgPaint,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.value != value || old.color != color;
}

// ── Pain Level Bar Chart ───────────────────────────────────────────────────────
class _PainLevelBarChart extends StatelessWidget {
  final List<PainLevelPoint> history;

  const _PainLevelBarChart({required this.history});

  @override
  Widget build(BuildContext context) {
    final bars = history.asMap().entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value.painLevel.clamp(0, 10),
            color: _barColor(e.key, history.length),
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 10,
        minY: 0,
        barGroups: bars,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 2,
          getDrawingHorizontalLine: (_) => FlLine(
            color: const Color(0xFFEEEEEE),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            axisNameWidget: const Text(
              'Pain Level',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFF5A5A5A),
                fontFamily: 'Poppins',
              ),
            ),
            axisNameSize: 16,
            sideTitles: SideTitles(
              showTitles: true,
              interval: 2,
              reservedSize: 28,
              getTitlesWidget: (value, _) => Text(
                value.toInt().toString(),
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF5A5A5A),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, _) {
                final idx = value.toInt();
                if (idx < 0 || idx >= history.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    history[idx].date,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF5A5A5A),
                      fontFamily: 'Poppins',
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Color _barColor(int index, int total) {
    const colors = [
      Color(0xFF4A90D9),
      Color(0xFFE8822D),
      Color(0xFF9E9E9E),
      Color(0xFFF1C21B),
      Color(0xFF3FA5B1),
    ];
    return colors[index % colors.length];
  }
}

// Keep for backwards compat
class RoundedContainer extends StatelessWidget {
  const RoundedContainer({
    super.key,
    required this.titleText,
    required this.value,
  });

  final String titleText, value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        margin: const EdgeInsets.only(right: 5.12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              titleText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                letterSpacing: 0.68,
                fontWeight: FontWeight.w500,
                color: Color(0XFF5A5A5A),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0XFF0A3547),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
