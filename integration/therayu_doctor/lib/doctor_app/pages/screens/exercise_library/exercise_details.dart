import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/models/exercise/exercise_model.dart';
import 'package:therayu_doctor/doctor_app/models/exercise/meditation_model.dart';
import 'package:therayu_doctor/utils/images.dart';

class ExerciseDetails extends StatelessWidget {
  final ExerciseModel? exercise;
  final MeditationModel? meditation;

  const ExerciseDetails({super.key, this.exercise, this.meditation})
      : assert(exercise != null || meditation != null,
            'Either exercise or meditation must be provided');

  String get _title => exercise?.name ?? meditation?.name ?? '';
  String? get _imageUrl => exercise?.imageUrl ?? meditation?.imageUrl;
  String? get _videoUrl => exercise?.videoUrl ?? meditation?.videoUrl;
  String? get _description => exercise?.description ?? meditation?.description;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(
          children: [
            // Hero image + title + back button
            Stack(
              children: [
                SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: _buildImage(),
                ),
                Positioned(
                  top: 12,
                  left: 8,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Positioned(
                  bottom: 22,
                  left: 16,
                  child: Text(
                    _title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),

            const ExerciseTabHeader(),

            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1 — Overview & Benefits
                  _OverviewTab(
                    description: _description,
                    conditions: exercise?.conditions,
                    level: meditation?.level,
                    category: meditation?.category,
                  ),

                  // Tab 2 — Step-by-Step Guide
                  _StepsTab(
                    steps: meditation?.stepsList ?? [],
                    videoUrl: _videoUrl,
                    imageUrl: _imageUrl,
                    reps: exercise?.reps,
                    duration: exercise?.duration,
                  ),

                  // Tab 3 — Sets, Tips & Precautions
                  _TipsTab(
                    reps: exercise?.reps,
                    duration: exercise?.duration,
                    frequency: meditation?.frequency,
                    contraindications: meditation?.contraindications,
                    doctorNotes: meditation?.doctorNotes,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (_imageUrl != null && _imageUrl!.startsWith('http')) {
      return Image.network(
        _imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          ExerciseLibrary.exerciseLibraryBg,
          fit: BoxFit.cover,
        ),
      );
    }
    return Image.asset(ExerciseLibrary.exerciseLibraryBg, fit: BoxFit.cover);
  }
}

class _OverviewTab extends StatelessWidget {
  final String? description;
  final String? conditions;
  final String? level;
  final String? category;

  const _OverviewTab({this.description, this.conditions, this.level, this.category});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (level != null || category != null)
            Wrap(
              spacing: 8,
              children: [
                if (level != null) _Chip(label: level!),
                if (category != null) _Chip(label: category!),
              ],
            ),
          if (level != null || category != null) const SizedBox(height: 12),
          if (description != null && description!.isNotEmpty) ...[
            _SectionTitle("Description"),
            const SizedBox(height: 8),
            _BodyText(description!),
          ],
          if (conditions != null && conditions!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _SectionTitle("Conditions Treated"),
            const SizedBox(height: 8),
            _BodyText(conditions!),
          ],
        ],
      ),
    );
  }
}

class _StepsTab extends StatelessWidget {
  final List<String> steps;
  final String? videoUrl;
  final String? imageUrl;
  final int? reps;
  final int? duration;

  const _StepsTab({required this.steps, this.videoUrl, this.imageUrl, this.reps, this.duration});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (reps != null || duration != null) ...[
            _SectionTitle("Prescription"),
            const SizedBox(height: 8),
            if (duration != null) _BodyText("Duration: $duration mins"),
            if (reps != null) _BodyText("Reps: $reps"),
            const SizedBox(height: 16),
          ],
          if (steps.isNotEmpty) ...[
            _SectionTitle("Steps"),
            const SizedBox(height: 8),
            ...steps.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${e.key + 1}. ',
                            style: const TextStyle(fontSize: 14, color: Color(0xfb9E9E9E))),
                        Expanded(child: _BodyText(e.value)),
                      ],
                    ),
                  ),
                ),
          ] else
            const Center(child: Text("No steps available", style: TextStyle(color: Colors.grey))),
          if (imageUrl != null) ...[
            const SizedBox(height: 16),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 300,
                      child: imageUrl!.startsWith('http')
                          ? Image.network(imageUrl!, fit: BoxFit.cover)
                          : Image.asset(ExerciseLibrary.exerciseLibraryBg, fit: BoxFit.cover),
                    ),
                    if (videoUrl != null)
                      const Icon(Icons.play_arrow_rounded, size: 32, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TipsTab extends StatelessWidget {
  final int? reps;
  final int? duration;
  final String? frequency;
  final String? contraindications;
  final String? doctorNotes;

  const _TipsTab({this.reps, this.duration, this.frequency, this.contraindications, this.doctorNotes});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle("Repetitions & Frequency"),
          const SizedBox(height: 8),
          if (reps != null) _BodyText("• Reps: $reps"),
          if (duration != null) _BodyText("• Duration: $duration mins"),
          if (frequency != null && frequency!.isNotEmpty) _BodyText("• Frequency: $frequency"),
          if (reps == null && duration == null && frequency == null)
            const _BodyText("Not specified"),
          if (contraindications != null && contraindications!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _SectionTitle("Contraindications"),
            const SizedBox(height: 8),
            _BodyText(contraindications!),
          ],
          if (doctorNotes != null && doctorNotes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _SectionTitle("Doctor Notes"),
            const SizedBox(height: 8),
            _BodyText(doctorNotes!),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            fontFamily: "Poppins",
          ),
    );
  }
}

class _BodyText extends StatelessWidget {
  final String text;
  const _BodyText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xfb9E9E9E),
            fontSize: 14,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12, fontFamily: "Poppins")),
      backgroundColor: const Color.fromRGBO(63, 165, 177, 0.1),
      side: const BorderSide(color: Color(0xfb3FA5B1)),
    );
  }
}

class ExerciseTabHeader extends StatelessWidget {
  const ExerciseTabHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      child: const TabBar(
        isScrollable: false,
        labelColor: Colors.black,
        unselectedLabelColor: Colors.grey,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 2, color: Color(0xfb3FA5B1)),
        ),
        tabs: [
          Tab(child: Text("Overview & Benefits", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, fontFamily: "Poppins"), textAlign: TextAlign.center)),
          Tab(child: Text("Step-by-Step Guide", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, fontFamily: "Poppins"), textAlign: TextAlign.center)),
          Tab(child: Text("Sets, Tips & Precautions", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, fontFamily: "Poppins"), textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
