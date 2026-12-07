class ExerciseModel {
  final int id;
  final String name;
  final String? imageUrl;
  final String? videoUrl;
  final String? conditions;
  final String? description;
  final int? duration;
  final int? reps;
  final String? discipline; // PHYSIO or AYURVEDIC

  ExerciseModel({
    required this.id,
    required this.name,
    this.imageUrl,
    this.videoUrl,
    this.conditions,
    this.description,
    this.duration,
    this.reps,
    this.discipline,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      conditions: json['conditions'] as String?,
      description: json['description'] as String?,
      duration: json['duration'] as int?,
      reps: json['reps'] as int?,
      discipline: json['discipline'] as String?,
    );
  }

  String get durationLabel => duration != null ? '$duration Mins' : '';
  String get repsLabel => reps != null ? '$reps Reps' : '';
}
