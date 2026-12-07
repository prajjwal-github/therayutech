import 'package:flutter/material.dart';
import 'package:therayu_doctor/services/user_api_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Doctor view: mark pain by body region and see how each region trends over
/// time (latest intensity per region, colour-coded, with change vs first).
class BodyPainScreen extends StatefulWidget {
  final int userId;
  const BodyPainScreen({super.key, required this.userId});

  @override
  State<BodyPainScreen> createState() => _BodyPainScreenState();
}

class _BodyPainScreenState extends State<BodyPainScreen> {
  final _service = UserApiService();
  late Future<List<Map<String, dynamic>>> _future;

  // region key → display label
  static const _regions = <String, String>{
    'HEAD': 'Head',
    'NECK': 'Neck',
    'LEFT_SHOULDER': 'L Shoulder',
    'RIGHT_SHOULDER': 'R Shoulder',
    'UPPER_BACK': 'Upper back',
    'LOWER_BACK': 'Lower back',
    'LEFT_ELBOW': 'L Elbow',
    'RIGHT_ELBOW': 'R Elbow',
    'LEFT_WRIST': 'L Wrist',
    'RIGHT_WRIST': 'R Wrist',
    'LEFT_HIP': 'L Hip',
    'RIGHT_HIP': 'R Hip',
    'LEFT_KNEE': 'L Knee',
    'RIGHT_KNEE': 'R Knee',
    'LEFT_ANKLE': 'L Ankle',
    'RIGHT_ANKLE': 'R Ankle',
  };

  @override
  void initState() {
    super.initState();
    _future = _service.fetchBodyPain(widget.userId);
  }

  void _reload() =>
      setState(() => _future = _service.fetchBodyPain(widget.userId));

  Color _painColor(int v) {
    if (v <= 0) return const Color(0xFFE0E0E0);
    if (v <= 3) return const Color(0xFFF9D849);
    if (v <= 6) return const Color(0xFFF0932B);
    return const Color(0xFFC62828);
  }

  Future<void> _mark() async {
    String region = _regions.keys.first;
    double intensity = 5;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Mark pain',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: region,
                isExpanded: true,
                decoration: const InputDecoration(
                    labelText: 'Region', border: OutlineInputBorder()),
                items: _regions.entries
                    .map((e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value,
                            style: const TextStyle(
                                fontFamily: 'Poppins', fontSize: 13))))
                    .toList(),
                onChanged: (v) => setLocal(() => region = v ?? region),
              ),
              const SizedBox(height: 12),
              Text('Intensity: ${intensity.round()} / 10',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13)),
              Slider(
                value: intensity,
                min: 0,
                max: 10,
                divisions: 10,
                activeColor: _painColor(intensity.round()),
                label: '${intensity.round()}',
                onChanged: (v) => setLocal(() => intensity = v),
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
                final ok = await _service.addBodyPain(widget.userId,
                    {'region': region, 'intensity': intensity.round()});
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
        title: const Text('Pain Map',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(secondaryColor),
        onPressed: _mark,
        icon: const Icon(Icons.add_location_alt_outlined, color: Colors.white),
        label: const Text('Mark pain', style: TextStyle(color: Colors.white)),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final marks = snap.data ?? [];
          if (marks.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No pain marked yet.\nTap "Mark pain" to record a region.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontFamily: 'Poppins', color: Color(0xFF5A5A5A)),
                ),
              ),
            );
          }
          // Group by region → chronological list of intensities.
          final byRegion = <String, List<int>>{};
          for (final m in marks) {
            final r = (m['region'] ?? '').toString();
            final v = (m['intensity'] as num?)?.toInt() ?? 0;
            (byRegion[r] ??= []).add(v);
          }
          final entries = byRegion.entries.toList()
            ..sort((a, b) => b.value.last.compareTo(a.value.last));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _legend(),
              const SizedBox(height: 16),
              ...entries.map((e) => _regionRow(e.key, e.value)),
            ],
          );
        },
      ),
    );
  }

  Widget _legend() {
    Widget dot(Color c, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 11, color: Color(0xFF5A5A5A))),
          ],
        );
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        dot(const Color(0xFFF9D849), 'Mild (1–3)'),
        dot(const Color(0xFFF0932B), 'Moderate (4–6)'),
        dot(const Color(0xFFC62828), 'Severe (7–10)'),
      ],
    );
  }

  Widget _regionRow(String region, List<int> series) {
    final latest = series.last;
    final first = series.first;
    final delta = latest - first;
    final improved = delta < 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration:
                BoxDecoration(color: _painColor(latest), shape: BoxShape.circle),
            child: Text('$latest',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_regions[region] ?? region,
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF0A3547))),
                if (series.length > 1)
                  Text(
                    'was $first → now $latest',
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Color(0xFF8A8A8A)),
                  ),
              ],
            ),
          ),
          if (series.length > 1)
            Row(
              children: [
                Icon(
                    delta == 0
                        ? Icons.remove
                        : (improved ? Icons.arrow_downward : Icons.arrow_upward),
                    size: 14,
                    color: delta == 0
                        ? const Color(0xFF8A8A8A)
                        : (improved
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFC62828))),
                Text('${delta.abs()}',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: delta == 0
                            ? const Color(0xFF8A8A8A)
                            : (improved
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFFC62828)))),
              ],
            ),
        ],
      ),
    );
  }
}
