/// An exercise the patient's doctor prescribed in their treatment plan.
/// Served by GET /api/user/{userId}/exercises (backend ExerciseDTO).
class AssignedExerciseModel {
  final int id;
  final String name;
  final String? imageUrl;
  final String? videoUrl;
  final int? duration; // minutes
  final int? reps;
  final String? conditions;
  final String? description;
  final String? doctorNotes;
  final bool done;

  AssignedExerciseModel({
    required this.id,
    required this.name,
    this.imageUrl,
    this.videoUrl,
    this.duration,
    this.reps,
    this.conditions,
    this.description,
    this.doctorNotes,
    this.done = false,
  });

  factory AssignedExerciseModel.fromJson(Map<String, dynamic> j) {
    return AssignedExerciseModel(
      id: (j['id'] as num?)?.toInt() ?? 0,
      name: (j['exerciseName'] ?? j['name'] ?? '') as String,
      imageUrl: j['imageUrl'] as String?,
      videoUrl: j['videoUrl'] as String?,
      duration: (j['duration'] as num?)?.toInt(),
      reps: (j['reps'] as num?)?.toInt(),
      conditions: j['conditions'] as String?,
      description: j['description'] as String?,
      doctorNotes: (j['doctorNotes'] ?? j['notes']) as String?,
      done: (j['done'] as bool?) ?? (j['completed'] as bool?) ?? false,
    );
  }

  String get meta {
    final parts = <String>[
      if (duration != null && duration! > 0) '$duration min',
      if (reps != null && reps! > 0) '$reps reps',
    ];
    return parts.join(' • ');
  }
}
