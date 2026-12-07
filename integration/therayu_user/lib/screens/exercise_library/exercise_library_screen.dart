import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/exercise/assigned_exercise_model.dart';
import 'package:therayu_user/models/exercise/assigned_meditation_model.dart';
import 'package:therayu_user/screens/checkin/checkin_screen.dart';
import 'package:therayu_user/services/exercise_library_service.dart';
import 'package:therayu_user/services/notification_service.dart';
import 'package:therayu_user/utils/colors.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text(
          t.exLibTitle,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Container(
            color: Colors.white,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(bottom: 8),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFF6B6B6B),
              // Pill-style selected tab so each tab reads as its own chip.
              indicator: BoxDecoration(
                color: const Color(secondaryColor),
                borderRadius: BorderRadius.circular(20),
              ),
              indicatorSize: TabBarIndicatorSize.label,
              dividerColor: Colors.transparent,
              labelPadding: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              labelStyle: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              unselectedLabelStyle: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              tabs: [
                _PillTab(t.tabMyExercises),
                _PillTab(t.rowMyMeditations),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _MyExercisesTab(),
          _MyMeditationsTab(),
        ],
      ),
    );
  }
}

// ── Pill-style tab ────────────────────────────────────────────────────────────

class _PillTab extends StatelessWidget {
  final String text;
  const _PillTab(this.text);

  @override
  Widget build(BuildContext context) {
    // Padding is inside the label so the label-sized pill indicator wraps it
    // with breathing room; horizontal labelPadding on the TabBar spaces chips.
    return Tab(
      height: 36,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Text(text),
      ),
    );
  }
}

// ── Tab 1: My Exercises (doctor-prescribed, mark done) ────────────────────────

class _MyExercisesTab extends StatefulWidget {
  const _MyExercisesTab();

  @override
  State<_MyExercisesTab> createState() => _MyExercisesTabState();
}

class _MyExercisesTabState extends State<_MyExercisesTab>
    with AutomaticKeepAliveClientMixin {
  final _service = ExerciseLibraryService();
  late Future<List<AssignedExerciseModel>> _future;
  final Set<int> _busy = {};
  final Map<int, bool> _doneOverride = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<AssignedExerciseModel>> _load() async {
    final t = AppLocalizations.of(context);
    final list = await _service.getAssignedExercises();
    // Keep the daily exercise reminder in sync with what's assigned.
    if (list.isNotEmpty) {
      NotificationService.scheduleDailyExerciseReminder(
        body: t.exerciseReminderBody(list.length.toString()),
      );
    } else {
      NotificationService.cancelExerciseReminder();
    }
    return list;
  }

  Future<void> _refresh() async {
    setState(() {
      _doneOverride.clear();
      _future = _load();
    });
    await _future;
  }

  Future<void> _toggle(AssignedExerciseModel e) async {
    if (_busy.contains(e.id)) return;
    setState(() => _busy.add(e.id));
    try {
      final done = await _service.toggleExerciseDone(e.id);
      setState(() => _doneOverride[e.id] = done);
      // When newly marked done: confirm to the patient (it counts toward the
      // adherence your doctor sees), then ask how it felt (POST_EXERCISE).
      if (done && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(secondaryColor),
            content: Text(AppLocalizations.of(context).exerciseMarkedDone),
            duration: const Duration(seconds: 2),
          ),
        );
        await showPostExerciseCheckin(context,
            exerciseId: e.id, exerciseName: e.name);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).couldntUpdate)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy.remove(e.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      color: const Color(secondaryColor),
      onRefresh: _refresh,
      child: FutureBuilder<List<AssignedExerciseModel>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _ErrorView(
              message: AppLocalizations.of(context).exercisesLoadError,
              onRetry: _refresh,
            );
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return ListView(children: [
              const SizedBox(height: 140),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    AppLocalizations.of(context).noExercisesAssigned,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontFamily: 'PoppinsRegular', color: Color(0xFF939393)),
                  ),
                ),
              ),
            ]);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final e = items[i];
              final done = _doneOverride[e.id] ?? e.done;
              return _AssignedExerciseCard(
                exercise: e,
                done: done,
                busy: _busy.contains(e.id),
                onToggle: () => _toggle(e),
              );
            },
          );
        },
      ),
    );
  }
}

class _AssignedExerciseCard extends StatelessWidget {
  final AssignedExerciseModel exercise;
  final bool done;
  final bool busy;
  final VoidCallback onToggle;

  const _AssignedExerciseCard({
    required this.exercise,
    required this.done,
    required this.busy,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x120A3547), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: (exercise.imageUrl != null &&
                        exercise.imageUrl!.startsWith('http'))
                    ? Image.network(exercise.imageUrl!,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _thumb())
                    : _thumb(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exercise.name,
                        style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(primaryColor))),
                    if (exercise.meta.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(exercise.meta,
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
          if ((exercise.description ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(exercise.description!,
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular', fontSize: 13, height: 1.45)),
          ],
          if ((exercise.doctorNotes ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0x143FA5B1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(AppLocalizations.of(context).doctorNote(exercise.doctorNotes!),
                  style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 12,
                      color: Color(0xFF0A3547))),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: busy ? null : onToggle,
              icon: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      done
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 18,
                      color: done ? Colors.green : const Color(secondaryColor),
                    ),
              label: Text(done
                  ? AppLocalizations.of(context).doneToday
                  : AppLocalizations.of(context).markAsDone),
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    done ? Colors.green : const Color(secondaryColor),
                side: BorderSide(
                    color: done
                        ? Colors.green
                        : const Color(secondaryColor)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumb() => Container(
        width: 56,
        height: 56,
        color: const Color(secondaryColor),
        child: const Icon(Icons.fitness_center, color: Colors.white, size: 26),
      );
}

// ── Tab 2: My Meditations (doctor-assigned) ───────────────────────────────────

class _MyMeditationsTab extends StatefulWidget {
  const _MyMeditationsTab();

  @override
  State<_MyMeditationsTab> createState() => _MyMeditationsTabState();
}

class _MyMeditationsTabState extends State<_MyMeditationsTab>
    with AutomaticKeepAliveClientMixin {
  late Future<List<AssignedMeditationModel>> _future =
      ExerciseLibraryService().getAssignedMeditations();

  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    setState(() {
      _future = ExerciseLibraryService().getAssignedMeditations();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      color: const Color(secondaryColor),
      onRefresh: _refresh,
      child: FutureBuilder<List<AssignedMeditationModel>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _ErrorView(
              message: AppLocalizations.of(context).meditationsLoadError,
              onRetry: _refresh,
            );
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
                        fontFamily: 'PoppinsRegular', color: Color(0xFF939393)),
                  ),
                ),
              ),
            ]);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, i) => _MeditationCard(items[i]),
          );
        },
      ),
    );
  }
}

class _MeditationCard extends StatelessWidget {
  final AssignedMeditationModel m;
  const _MeditationCard(this.m);

  @override
  Widget build(BuildContext context) {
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
          BoxShadow(
              color: Color(0x120A3547), blurRadius: 10, offset: Offset(0, 3)),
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
                        errorBuilder: (_, __, ___) => _placeholder())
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
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
        width: 56,
        height: 56,
        color: const Color(secondaryColor),
        child: const Icon(Icons.self_improvement, color: Colors.white, size: 26),
      );
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(secondaryColor)),
              child: Text(AppLocalizations.of(context).actionRetry),
            ),
          ],
        ),
      ),
    );
  }
}
