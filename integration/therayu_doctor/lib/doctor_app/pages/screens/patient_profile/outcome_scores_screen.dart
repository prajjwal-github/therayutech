import 'package:flutter/material.dart';
import 'package:therayu_doctor/services/user_api_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Doctor view: record & trend standardised outcome measures.
class OutcomeScoresScreen extends StatefulWidget {
  final int userId;
  const OutcomeScoresScreen({super.key, required this.userId});

  @override
  State<OutcomeScoresScreen> createState() => _OutcomeScoresScreenState();
}

class _OutcomeScoresScreenState extends State<OutcomeScoresScreen> {
  final _service = UserApiService();
  late Future<List<Map<String, dynamic>>> _future;

  // scale → (label, unit, lower-is-better)
  static const _scales = {
    'OSWESTRY': ('Oswestry Disability Index', '%', true),
    'NDI': ('Neck Disability Index', '%', true),
    'LEFS': ('Lower Extremity Functional Scale', ' pts', false),
  };

  @override
  void initState() {
    super.initState();
    _future = _service.fetchOutcomeScores(widget.userId);
  }

  void _reload() =>
      setState(() => _future = _service.fetchOutcomeScores(widget.userId));

  Future<void> _addDialog() async {
    String scale = 'OSWESTRY';
    final scoreC = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Record score',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: scale,
                decoration: const InputDecoration(
                    labelText: 'Scale', border: OutlineInputBorder()),
                items: _scales.entries
                    .map((e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value.$1,
                            style: const TextStyle(
                                fontFamily: 'Poppins', fontSize: 13))))
                    .toList(),
                onChanged: (v) => setLocal(() => scale = v ?? 'OSWESTRY'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: scoreC,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Score', border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(secondaryColor)),
              onPressed: () async {
                final score = double.tryParse(scoreC.text.trim());
                if (score == null) return;
                final ok = await _service.addOutcomeScore(
                    widget.userId, {'scale': scale, 'score': score});
                if (ctx.mounted) Navigator.pop(ctx, ok);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0A3547),
        title: const Text('Outcome Scores',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(secondaryColor),
        onPressed: _addDialog,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Record', style: TextStyle(color: Colors.white)),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data ?? [];
          if (all.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No scores recorded yet.\nTap "Record" to add an '
                  'Oswestry, NDI or LEFS score.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Poppins', color: Color(0xFF5A5A5A)),
                ),
              ),
            );
          }
          // Group by scale.
          final byScale = <String, List<Map<String, dynamic>>>{};
          for (final s in all) {
            (byScale[(s['scale'] ?? '').toString()] ??= []).add(s);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children:
                byScale.entries.map((e) => _scaleCard(e.key, e.value)).toList(),
          );
        },
      ),
    );
  }

  Widget _scaleCard(String scale, List<Map<String, dynamic>> scores) {
    final meta = _scales[scale];
    final label = meta?.$1 ?? scale;
    final unit = meta?.$2 ?? '';
    final lowerBetter = meta?.$3 ?? true;

    final first = (scores.first['score'] as num?)?.toDouble() ?? 0;
    final last = (scores.last['score'] as num?)?.toDouble() ?? 0;
    final delta = last - first;
    final improved = lowerBetter ? delta < 0 : delta > 0;
    final deltaColor = delta == 0
        ? const Color(0xFF8A8A8A)
        : (improved ? const Color(0xFF2E7D32) : const Color(0xFFC62828));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                  color: Color(0xFF0A3547))),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${last.toStringAsFixed(last.truncateToDouble() == last ? 0 : 1)}$unit',
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 26,
                      color: Color(0xFF0A3547))),
              const SizedBox(width: 8),
              if (scores.length > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${delta > 0 ? '+' : ''}${delta.toStringAsFixed(delta.truncateToDouble() == delta ? 0 : 1)}$unit ${improved ? '↓ improving' : (delta == 0 ? '' : '↑')}'
                        .trim(),
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: deltaColor),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: scores.reversed.take(8).map((s) {
              final v = (s['score'] as num?)?.toDouble() ?? 0;
              final at = (s['recordedAt'] ?? '').toString();
              final d = at.length >= 10 ? at.substring(0, 10) : at;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('$d: ${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 1)}$unit',
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: Color(0xFF5A5A5A))),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
