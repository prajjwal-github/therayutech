import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/services/progressive_assessment_service.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/degree_input.dart';

/// CR14 — Progressive (follow-up) assessment. Built to the Figma
/// (Progressive Assessment screens A13-A15): VAS, mobility, ROM per affected
/// site, weekly progress and functional activity.
class ProgressiveAssessmentScreen extends StatefulWidget {
  final int appointmentId;
  const ProgressiveAssessmentScreen({super.key, required this.appointmentId});

  @override
  State<ProgressiveAssessmentScreen> createState() =>
      _ProgressiveAssessmentScreenState();
}

class _ProgressiveAssessmentScreenState
    extends State<ProgressiveAssessmentScreen> {
  final _service = ProgressiveAssessmentService();

  // Pain (VAS)
  double _vasAtRest = 0;
  double _vasOnActivity = 0;
  final _painActivity = TextEditingController();

  // Mobility
  double _mobilityToday = 0;
  String? _mobilityCompared; // Improved / Same / Reduced

  // ROM — site -> {affectedROM, compared}
  List<String> _affectedSites = [];
  final Map<String, Map<String, String>> _romData = {};

  // Weekly progress
  final _weeklyFocus = TextEditingController();
  final Set<String> _improvements = {};

  // Functional activity
  final Set<String> _functional = {};

  // Notes (via the Add Notes button)
  String _notes = '';

  // Previous-visit baseline (read-only reference for comparison).
  Map<String, dynamic>? _previous;

  bool _loading = true;
  bool _saving = false;

  static const _compareOptions = ['Improved', 'Same', 'Reduced'];
  static const _improvementOptions = [
    'Less Pain', 'Better Mobility', 'Better Balance', 'Better Posture',
    'Better Lumbar Control', 'Reduced Stiffness', 'Improved Walking', 'Other',
  ];
  static const _functionalOptions = [
    'Sit to Stand', 'Walking', 'Climbing Stairs', 'Standing for 20 minutes',
    'Need assistance to do Movements / Self care / Exercises',
  ];

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  @override
  void dispose() {
    _painActivity.dispose();
    _weeklyFocus.dispose();
    super.dispose();
  }

  Future<void> _prefill() async {
    try {
      final results = await Future.wait([
        _service.fetch(widget.appointmentId),
        _service.fetchPrevious(widget.appointmentId),
      ]);
      final data = results[0];
      _previous = results[1];
      if (data != null && mounted) {
        setState(() {
          _vasAtRest = (data['vasAtRest'] as num?)?.toDouble() ?? 0;
          _vasOnActivity = (data['vasOnActivity'] as num?)?.toDouble() ?? 0;
          _painActivity.text = data['painActivity'] as String? ?? '';
          _mobilityToday = (data['mobilityToday'] as num?)?.toDouble() ?? 0;
          _mobilityCompared = data['mobilityCompared'] as String?;
          _weeklyFocus.text = data['weeklyFocus'] as String? ?? '';
          final rom = data['romData'] as Map<String, dynamic>?;
          if (rom != null) {
            rom.forEach((site, v) {
              _romData[site] = Map<String, String>.from(
                  (v as Map).map((k, val) => MapEntry(k.toString(), '$val')));
            });
            _affectedSites = _romData.keys.toList();
          }
          for (final i in (data['improvements'] as List? ?? [])) {
            _improvements.add('$i');
          }
          for (final f in (data['functionalActivities'] as List? ?? [])) {
            _functional.add('$f');
          }
          _notes = data['notes'] as String? ?? '';
        });
      }
    } catch (_) {
      // best-effort prefill; a fresh form is fine
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await _service.save(widget.appointmentId, {
        'vasAtRest': _vasAtRest.round(),
        'vasOnActivity': _vasOnActivity.round(),
        'painActivity': _painActivity.text.trim(),
        'mobilityToday': _mobilityToday.round(),
        'mobilityCompared': _mobilityCompared,
        'romData': _romData,
        'weeklyFocus': _weeklyFocus.text.trim(),
        'improvements': _improvements.toList(),
        'functionalActivities': _functional.toList(),
        'notes': _notes.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progressive assessment saved.')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Couldn't save: $e")),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text('Progressive Assessment',
            style: TextStyle(
                color: Color(primaryColor),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 16)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_previous != null) ...[
                          _previousBaselineCard(_previous!),
                          const SizedBox(height: 16),
                        ],
                        _sectionTitle('Pain Scale (VAS):'),
                        _sliderRow('At Rest', _vasAtRest,
                            (v) => setState(() => _vasAtRest = v)),
                        _sliderRow('On Activity', _vasOnActivity,
                            (v) => setState(() => _vasOnActivity = v)),
                        const SizedBox(height: 16),

                        _label('What activity causes the most pain?'),
                        _textField(_painActivity, 'Enter the details...'),
                        const SizedBox(height: 20),

                        _sectionTitle('Mobility'),
                        _sliderRow('rate your overall mobility today?',
                            _mobilityToday, (v) => setState(() => _mobilityToday = v)),
                        const SizedBox(height: 12),

                        _label('Mobility Compared to Last Visit'),
                        _compareRadios(),
                        const SizedBox(height: 20),

                        _sectionTitle('Range of Motion (ROM)'),
                        _label('Affected Site(s)'),
                        const SizedBox(height: 8),
                        PainSiteSelector(
                          key: const ValueKey('progressive_pain_sites'),
                          initialSelectedSites: _affectedSites,
                          onSelectionChanged: (sites) => setState(() {
                            _affectedSites = sites;
                            _romData.removeWhere((k, _) => !sites.contains(k));
                          }),
                        ),
                        const SizedBox(height: 12),
                        ..._affectedSites.map(_romInput),
                        const SizedBox(height: 8),

                        _sectionTitle('Weekly Progress'),
                        _label('What was your main focus this week?'),
                        _textField(_weeklyFocus, 'Enter the details...'),
                        const SizedBox(height: 12),
                        _label('What improvement have you noticed this week?'),
                        ..._improvementOptions.map((o) => _checkTile(
                            o, _improvements.contains(o), (v) => setState(() {
                              v ? _improvements.add(o) : _improvements.remove(o);
                            }))),
                        const SizedBox(height: 16),

                        _sectionTitle('Functional Activity Assessment'),
                        ..._functionalOptions.map((o) => _checkTile(
                            o, _functional.contains(o), (v) => setState(() {
                              v ? _functional.add(o) : _functional.remove(o);
                            }))),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    // CR14 / Figma: Add Notes (secondary) + Start Now (primary).
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _saving ? null : _addNotes,
                              icon: const Icon(Icons.edit_note,
                                  size: 20, color: Color(0xFF35A5B1)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF35A5B1),
                                side: const BorderSide(color: Color(0xFF35A5B1)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              label: Text(
                                _notes.trim().isEmpty ? 'Add Notes' : 'Notes ✓',
                                style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF35A5B1),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _saving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Text('Start Now',
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  /// CR14 / Figma: "Add Notes" opens a dialog to attach a free-text note to
  /// this progressive assessment. Saved with the rest via "Start Now".
  Future<void> _addNotes() async {
    final controller = TextEditingController(text: _notes);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Notes',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        content: TextField(
          controller: controller,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Notes for this progressive assessment…',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF35A5B1)),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save Note'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) setState(() => _notes = result);
  }

  // ── previous-visit comparison panel ────────────────────────────────────

  /// Read-only card showing the previous visit's key numbers so the doctor can
  /// judge progress while filling this session. Data is from the last
  /// progressive assessment, or the initial assessment on the first follow-up.
  Widget _previousBaselineCard(Map<String, dynamic> p) {
    final source = (p['source'] as String?) ?? 'Previous visit';
    final date = _shortDate(p['assessmentDate'] as String?);
    final rom = p['romData'] as Map<String, dynamic>?;

    final metrics = <Widget>[];
    if (p['vasAtRest'] != null) {
      metrics.add(_baselineMetric('Pain at rest', '${p['vasAtRest']}/10'));
    }
    if (p['vasOnActivity'] != null) {
      metrics.add(_baselineMetric('Pain on activity', '${p['vasOnActivity']}/10'));
    }
    if (p['mobilityToday'] != null) {
      metrics.add(_baselineMetric('Mobility', '${p['mobilityToday']}/10'));
    }
    if ((p['siteOfPain'] as String?)?.trim().isNotEmpty ?? false) {
      metrics.add(_baselineMetric('Site of pain', '${p['siteOfPain']}'));
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x0F35A5B1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x3335A5B1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history_rounded, size: 18, color: Color(0xFF35A5B1)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  date.isEmpty ? source : '$source · $date',
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(primaryColor)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('For comparison — last recorded values',
              style: TextStyle(
                  fontFamily: 'Poppins', fontSize: 11, color: Color(0xFF6B6B6B))),
          const SizedBox(height: 10),
          if (metrics.isEmpty)
            const Text('No numeric baseline recorded.',
                style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 12, color: Color(0xFF939393)))
          else
            ...metrics,
          if (rom != null && rom.isNotEmpty) ...[
            const SizedBox(height: 6),
            ...rom.entries.map((e) {
              final m = e.value is Map ? e.value as Map : const {};
              final affected = m['affectedROM'];
              return _baselineMetric(
                  'ROM · ${e.key}',
                  affected == null || '$affected'.isEmpty
                      ? '—'
                      : '$affected°');
            }),
          ],
        ],
      ),
    );
  }

  Widget _baselineMetric(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Text(label,
                  style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 12, color: Color(0xFF6B6B6B))),
            ),
            Expanded(
              flex: 4,
              child: Text(value,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(primaryColor))),
            ),
          ],
        ),
      );

  String _shortDate(String? iso) {
    if (iso == null || iso.length < 10) return '';
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  // ── small building blocks ──────────────────────────────────────────────

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: Color(primaryColor))),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 4, top: 4),
        child: Text(t,
            style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 13, color: Color(0xFF0A3547))),
      );

  Widget _sliderRow(String label, double value, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 13)),
            Text('${value.round()}',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF35A5B1))),
          ],
        ),
        Slider(
          value: value,
          min: 0,
          max: 10,
          divisions: 10,
          activeColor: const Color(0xFFEDB13F),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _textField(TextEditingController c, String hint) => TextField(
        controller: c,
        minLines: 1,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0x1AA9A9A9),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none),
        ),
      );

  Widget _compareRadios() => Row(
        children: _compareOptions.map((o) {
          final sel = _mobilityCompared == o;
          return Expanded(
            child: InkWell(
              onTap: () => setState(() => _mobilityCompared = o),
              child: Row(
                children: [
                  Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off,
                      size: 18,
                      color: sel ? const Color(0xFF35A5B1) : const Color(0xFF939393)),
                  const SizedBox(width: 4),
                  Text(o,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 12)),
                ],
              ),
            ),
          );
        }).toList(),
      );

  Widget _romInput(String site) {
    final data = _romData[site] ?? {};
    return Padding(
      key: ValueKey('rom_$site'),
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(site,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  color: Color(primaryColor))),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: data['affectedROM'],
                  keyboardType: TextInputType.number,
                  inputFormatters: kDegreeInputFormatters,
                  decoration: _romDecoration('Affected ROM (deg)'),
                  onChanged: (v) {
                    final m = Map<String, String>.from(_romData[site] ?? {});
                    m['affectedROM'] = v;
                    _romData[site] = m;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: data['compared'],
                  keyboardType: TextInputType.number,
                  inputFormatters: kDegreeInputFormatters,
                  decoration: _romDecoration('Compared (deg)'),
                  onChanged: (v) {
                    final m = Map<String, String>.from(_romData[site] ?? {});
                    m['compared'] = v;
                    _romData[site] = m;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _romDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF939393)),
        filled: true,
        fillColor: const Color(0x1AA9A9A9),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      );

  Widget _checkTile(String label, bool checked, ValueChanged<bool> onChanged) {
    return InkWell(
      onTap: () => onChanged(!checked),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(checked ? Icons.check_box : Icons.check_box_outline_blank,
                size: 20,
                color: checked ? const Color(0xFF35A5B1) : const Color(0xFF939393)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}
