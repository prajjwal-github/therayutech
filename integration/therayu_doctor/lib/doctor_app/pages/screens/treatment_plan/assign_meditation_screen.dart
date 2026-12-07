import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/models/exercise/meditation_model.dart';
import 'package:therayu_doctor/services/assign_exercise_service.dart';
import 'package:therayu_doctor/services/exercise_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// CR10 — assign meditations from the existing meditation library.
///
/// Meditations are stored in the `library` table, so they're sent to the
/// treatment-plan endpoint as `meditationIds` (not `exerciseIds`).
class AssignMeditationScreen extends StatefulWidget {
  final int appointmentId;
  const AssignMeditationScreen({super.key, required this.appointmentId});

  @override
  State<AssignMeditationScreen> createState() => _AssignMeditationScreenState();
}

class _AssignMeditationScreenState extends State<AssignMeditationScreen> {
  late Future<List<MeditationModel>> _future;
  final Set<int> _selected = {};
  String _query = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _future = ExerciseService().fetchMeditations();
  }

  Future<void> _assign() async {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one meditation.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await AssignExerciseService().assignTreatmentPlan(
        appointmentId: widget.appointmentId,
        meditationIds: _selected.toList(),
        planName: 'Meditation Plan',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${_selected.length} meditation(s) assigned.')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Couldn't assign meditations: $e")),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text('Assign Meditation',
            style: TextStyle(
                color: Color(primaryColor),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 18)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search meditations',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF35A5B1)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<MeditationModel>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        "Couldn't load meditations.\n${snap.error}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontFamily: 'Poppins', color: Color(0xFF939393)),
                      ),
                    ),
                  );
                }
                final all = snap.data ?? [];
                final items = _query.isEmpty
                    ? all
                    : all
                        .where((m) =>
                            m.name.toLowerCase().contains(_query) ||
                            (m.type ?? '').toLowerCase().contains(_query) ||
                            (m.category ?? '').toLowerCase().contains(_query))
                        .toList();
                if (items.isEmpty) {
                  return const Center(
                    child: Text('No meditations found.',
                        style: TextStyle(
                            fontFamily: 'Poppins', color: Color(0xFF939393))),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final m = items[i];
                    final checked = _selected.contains(m.id);
                    return Card(
                      elevation: 0,
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: CheckboxListTile(
                        value: checked,
                        activeColor: const Color(0xFF35A5B1),
                        onChanged: (v) => setState(() {
                          if (v == true) {
                            _selected.add(m.id);
                          } else {
                            _selected.remove(m.id);
                          }
                        }),
                        title: Text(m.name,
                            style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                        subtitle: Text(
                          [
                            if ((m.type ?? '').isNotEmpty) m.type!,
                            if ((m.level ?? '').isNotEmpty) m.level!,
                            if (m.duration != null) '${m.duration} min',
                          ].join(' • '),
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: Color(0xFF939393)),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _saving ? null : _assign,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF35A5B1),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(
                          _selected.isEmpty
                              ? 'Assign Meditation'
                              : 'Assign ${_selected.length} Meditation(s)',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
