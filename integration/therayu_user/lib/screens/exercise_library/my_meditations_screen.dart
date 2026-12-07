import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/exercise/assigned_meditation_model.dart';
import 'package:therayu_user/services/exercise_library_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// CR10: meditations the patient's doctor assigned in their treatment plan.
class MyMeditationsScreen extends StatefulWidget {
  const MyMeditationsScreen({super.key});

  @override
  State<MyMeditationsScreen> createState() => _MyMeditationsScreenState();
}

class _MyMeditationsScreenState extends State<MyMeditationsScreen> {
  late Future<List<AssignedMeditationModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = ExerciseLibraryService().getAssignedMeditations();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = ExerciseLibraryService().getAssignedMeditations();
    });
    await _future.catchError((_) => <AssignedMeditationModel>[]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: Text(AppLocalizations.of(context).rowMyMeditations,
            style: const TextStyle(
                color: Color(primaryColor),
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 17)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<AssignedMeditationModel>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: [
                const SizedBox(height: 120),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      AppLocalizations.of(context).meditationsLoadError,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          color: Color(0xFF939393)),
                    ),
                  ),
                ),
              ]);
            }
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return ListView(children: [
                const SizedBox(height: 140),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      AppLocalizations.of(context).noMeditationsAssigned,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          color: Color(0xFF939393)),
                    ),
                  ),
                ),
              ]);
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, i) => _card(items[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _card(AssignedMeditationModel m) {
    final t = AppLocalizations.of(context);
    final meta = [
      if ((m.type ?? '').isNotEmpty) m.type!,
      if ((m.level ?? '').isNotEmpty) m.level!,
      if (m.duration != null && m.duration! > 0) t.minShort('${m.duration}'),
      if ((m.frequency ?? '').isNotEmpty) m.frequency!,
    ].join(' • ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Color(0x120A3547), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: (m.imageUrl != null && m.imageUrl!.startsWith('http'))
                    ? Image.network(m.imageUrl!,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _placeholder())
                    : _placeholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.name,
                        style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(primaryColor))),
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(meta,
                          style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 12,
                              color: Color(0xFF939393))),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if ((m.steps ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(m.steps!,
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular', fontSize: 13, height: 1.45)),
          ] else if ((m.description ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(m.description!,
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular', fontSize: 13, height: 1.45)),
          ],
          if ((m.doctorNotes ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0x143FA5B1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(t.doctorNote(m.doctorNotes!),
                  style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 12,
                      color: Color(0xFF0A3547))),
            ),
          ],
          if ((m.contraindications ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(t.avoidIf(m.contraindications!),
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 12,
                    color: Colors.redAccent)),
          ],
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
        width: 56,
        height: 56,
        color: const Color(0x143FA5B1),
        child: const Icon(Icons.self_improvement, color: Color(0xFF3FA5B1)),
      );
}
