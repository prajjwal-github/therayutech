import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/exercise/exercise_library_model.dart';
import 'package:therayu_user/screens/exercise_library/guided_exercise_player_screen.dart';
import 'package:therayu_user/utils/colors.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final exercise =
        ModalRoute.of(context)?.settings.arguments as ExerciseLibraryModel?;

    if (exercise == null) {
      return Scaffold(
        body: Center(child: Text(t.exerciseNotFound)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(secondaryColor),
        icon: const Icon(Icons.play_arrow, color: Colors.white),
        label: Text(
          t.startGuidedSession,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GuidedExercisePlayerScreen(exercise: exercise),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          // ── Hero image app bar ──────────────────────────────
          SliverAppBar(
            expandedHeight: MediaQuery.of(context).size.height * 0.35,
            pinned: true,
            backgroundColor: const Color(primaryColor),
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  exercise.imageUrl != null && exercise.imageUrl!.isNotEmpty
                      ? Image.network(
                          exercise.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, st) =>
                              _placeholder(exercise.name),
                        )
                      : _placeholder(exercise.name),
                  // Gradient overlay for readability
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.black.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Content ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + level badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          exercise.name,
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            color: Color(primaryColor),
                          ),
                        ),
                      ),
                      if (exercise.displayLevel.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(activeColor),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            exercise.displayLevel,
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Meta chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (exercise.category != null)
                        _MetaChip(
                            icon: Icons.category_outlined,
                            label: exercise.category!),
                      if (exercise.type != null)
                        _MetaChip(
                            icon: Icons.fitness_center,
                            label: exercise.type!),
                      if (exercise.frequency != null)
                        _MetaChip(
                            icon: Icons.timer_outlined,
                            label: exercise.frequency!),
                      if (exercise.durationWeeks != null)
                        _MetaChip(
                            icon: Icons.date_range_outlined,
                            label: t.weeksLabel('${exercise.durationWeeks}')),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Description
                  if (exercise.description != null &&
                      exercise.description!.isNotEmpty) ...[
                    _SectionTitle(t.sectionAbout),
                    const SizedBox(height: 8),
                    Text(
                      exercise.description!,
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Steps
                  if (exercise.steps != null &&
                      exercise.steps!.isNotEmpty) ...[
                    _SectionTitle(t.howToPerform),
                    const SizedBox(height: 8),
                    _StepsList(exercise.steps!),
                    const SizedBox(height: 20),
                  ],

                  // Contraindications
                  if (exercise.contraindications != null &&
                      exercise.contraindications!.isNotEmpty) ...[
                    _SectionTitle(t.contraindications),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.shade100),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Colors.red.shade400, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              exercise.contraindications!,
                              style: TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 12,
                                color: Colors.red.shade700,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Doctor notes
                  if (exercise.doctorNotes != null &&
                      exercise.doctorNotes!.isNotEmpty) ...[
                    _SectionTitle(t.doctorNotesTitle),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8EE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.medical_services_outlined,
                            color: Color(activeColor),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              exercise.doctorNotes!,
                              style: TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 13,
                                color: Colors.grey.shade700,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(String name) {
    return Container(
      color: const Color(secondaryColor).withValues(alpha: 0.15),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fitness_center,
                color: Color(secondaryColor), size: 48),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                color: Color(primaryColor),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'PoppinsRegular',
        fontWeight: FontWeight.w600,
        fontSize: 15,
        color: Color(primaryColor),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(secondaryColor).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(secondaryColor)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepsList extends StatelessWidget {
  final String stepsRaw;
  const _StepsList(this.stepsRaw);

  @override
  Widget build(BuildContext context) {
    // Steps may be newline-separated or numbered
    final steps = stepsRaw
        .split(RegExp(r'\n|\r\n'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: steps.asMap().entries.map((entry) {
        final i = entry.key;
        final step = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 24,
                width: 24,
                decoration: BoxDecoration(
                  color: const Color(secondaryColor).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(secondaryColor),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    step,
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
