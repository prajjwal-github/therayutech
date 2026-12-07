import 'package:flutter/material.dart';
import 'package:therayu_doctor/services/user_api_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Doctor view: set & track measurable rehab goals for a patient.
class PatientGoalsScreen extends StatefulWidget {
  final int userId;
  const PatientGoalsScreen({super.key, required this.userId});

  @override
  State<PatientGoalsScreen> createState() => _PatientGoalsScreenState();
}

class _PatientGoalsScreenState extends State<PatientGoalsScreen> {
  final _service = UserApiService();
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchGoals(widget.userId);
  }

  void _reload() {
    setState(() => _future = _service.fetchGoals(widget.userId));
  }

  Future<void> _addGoalDialog() async {
    final titleC = TextEditingController();
    final metricC = TextEditingController();
    final baselineC = TextEditingController();
    final targetC = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New goal',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(titleC, 'Goal (e.g. Improve knee flexion)'),
              _field(metricC, 'Metric (e.g. ROM)'),
              _field(baselineC, 'Baseline (e.g. 60°)'),
              _field(targetC, 'Target (e.g. 90°)'),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(secondaryColor)),
            onPressed: () async {
              if (titleC.text.trim().isEmpty) return;
              final ok = await _service.addGoal(widget.userId, {
                'title': titleC.text.trim(),
                'metric': metricC.text.trim(),
                'baseline': baselineC.text.trim(),
                'target': targetC.text.trim(),
                'current': baselineC.text.trim(),
              });
              if (ctx.mounted) Navigator.pop(ctx, ok);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (saved == true) _reload();
  }

  Future<void> _updateDialog(Map<String, dynamic> g) async {
    final currentC =
        TextEditingController(text: (g['current'] ?? '').toString());
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(g['title']?.toString() ?? 'Update goal',
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${g['baseline'] ?? '—'}  →  target ${g['target'] ?? '—'}',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 13)),
            _field(currentC, 'Current value'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final ok = await _service.updateGoal(
                  widget.userId, (g['id'] as num).toInt(), {'status': 'ACHIEVED'});
              if (ctx.mounted) Navigator.pop(ctx, ok);
            },
            child: const Text('Mark achieved'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(secondaryColor)),
            onPressed: () async {
              final ok = await _service.updateGoal(
                  widget.userId,
                  (g['id'] as num).toInt(),
                  {'current': currentC.text.trim()});
              if (ctx.mounted) Navigator.pop(ctx, ok);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true) _reload();
  }

  Widget _field(TextEditingController c, String hint) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: TextField(
          controller: c,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13),
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0A3547),
        title: const Text('Treatment Goals',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(secondaryColor),
        onPressed: _addGoalDialog,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add goal',
            style: TextStyle(color: Colors.white)),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final goals = snap.data ?? [];
          if (goals.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No goals yet.\nTap "Add goal" to set a measurable target.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Poppins', color: Color(0xFF5A5A5A)),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: goals.length,
            itemBuilder: (context, i) => _goalCard(goals[i]),
          );
        },
      ),
    );
  }

  Widget _goalCard(Map<String, dynamic> g) {
    final achieved = (g['status'] ?? '').toString().toUpperCase() == 'ACHIEVED';
    return InkWell(
      onTap: () => _updateDialog(g),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(g['title']?.toString() ?? '',
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                          color: Color(0xFF0A3547))),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: achieved
                        ? const Color(0xFFE7F6E9)
                        : const Color(0xFFEAF6F7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(achieved ? 'Achieved' : 'Active',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: achieved
                              ? const Color(0xFF2E7D32)
                              : const Color(secondaryColor))),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _pill('Baseline', g['baseline']?.toString() ?? '—'),
                const Icon(Icons.arrow_forward, size: 14, color: Color(0xFF8A8A8A)),
                _pill('Current', g['current']?.toString() ?? '—',
                    highlight: true),
                const Icon(Icons.flag_outlined, size: 14, color: Color(0xFF8A8A8A)),
                _pill('Target', g['target']?.toString() ?? '—'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String label, String value, {bool highlight = false}) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: highlight
                      ? const Color(secondaryColor)
                      : const Color(0xFF0A3547))),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10.5,
                  color: Color(0xFF8A8A8A))),
        ],
      ),
    );
  }
}
