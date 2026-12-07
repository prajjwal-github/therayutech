class MeditationModel {
  final int id;
  final String name;
  final String? type; // Pranayama / Asana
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

  MeditationModel({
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

  factory MeditationModel.fromJson(Map<String, dynamic> json) {
    return MeditationModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      type: json['type'] as String?,
      category: json['category'] as String?,
      level: json['level'] as String?,
      description: json['description'] as String?,
      steps: json['steps'] as String?,
      duration: json['duration'] as int?,
      frequency: json['frequency'] as String?,
      contraindications: json['contraindications'] as String?,
      imageUrl: json['imageUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      doctorNotes: json['doctorNotes'] as String?,
    );
  }

  String get durationLabel => duration != null ? '$duration Weeks' : '';

  List<String> get stepsList {
    if (steps == null || steps!.isEmpty) return [];
    return steps!.split('\n').where((s) => s.trim().isNotEmpty).toList();
  }
}
