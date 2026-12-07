/// CR10: a meditation the patient's doctor assigned in their treatment plan.
class AssignedMeditationModel {
  final int id;
  final String name;
  final String? type; // PRANAYAMA / ASANA
  final String? category;
  final String? level;
  final String? description;
  final String? steps;
  final int? duration;
  final String? frequency;
  final String? contraindications;
  final String? imageUrl;
  final String? videoUrl;
  final String? doctorNotes;

  AssignedMeditationModel({
    required this.id,
    required this.name,
    this.type,
    this.category,
    this.level,
    this.description,
    this.steps,
    this.duration,
    this.frequency,
    this.contraindications,
    this.imageUrl,
    this.videoUrl,
    this.doctorNotes,
  });

  factory AssignedMeditationModel.fromJson(Map<String, dynamic> j) {
    return AssignedMeditationModel(
      id: j['id'] as int? ?? 0,
      name: j['name'] as String? ?? '',
      type: j['type'] as String?,
      category: j['category'] as String?,
      level: j['level'] as String?,
      description: j['description'] as String?,
      steps: j['steps'] as String?,
      duration: j['duration'] as int?,
      frequency: j['frequency'] as String?,
      contraindications: j['contraindications'] as String?,
      imageUrl: j['imageUrl'] as String?,
      videoUrl: j['videoUrl'] as String?,
      doctorNotes: j['doctorNotes'] as String?,
    );
  }
}
