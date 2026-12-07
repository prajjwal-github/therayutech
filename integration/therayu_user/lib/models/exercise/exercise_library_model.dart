import 'package:equatable/equatable.dart';

class ExerciseLibraryModel extends Equatable {
  final int id;
  final String name;
  final String? type;
  final String? category;
  final String? level;
  final String? description;
  final String? steps;
  final int? durationWeeks;
  final String? frequency;
  final String? contraindications;
  final String? imageUrl;
  final String? videoUrl;
  final String? doctorNotes;

  const ExerciseLibraryModel({
    required this.id,
    required this.name,
    this.type,
    this.category,
    this.level,
    this.description,
    this.steps,
    this.durationWeeks,
    this.frequency,
    this.contraindications,
    this.imageUrl,
    this.videoUrl,
    this.doctorNotes,
  });

  String get displayLevel {
    if (level == null || level!.isEmpty) return '';
    final l = level!.toLowerCase();
    if (l.contains('1') || l.contains('begin') || l.contains('easy')) return 'L1';
    if (l.contains('2') || l.contains('inter') || l.contains('med')) return 'L2';
    if (l.contains('3') || l.contains('adv') || l.contains('hard')) return 'L3';
    return level!.length > 3 ? level!.substring(0, 2).toUpperCase() : level!.toUpperCase();
  }

  factory ExerciseLibraryModel.fromJson(Map<String, dynamic> json) =>
      ExerciseLibraryModel(
        id: json['id'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        type: json['type'] as String?,
        category: json['category'] as String?,
        level: json['level'] as String?,
        description: json['description'] as String?,
        steps: json['steps'] as String?,
        durationWeeks: json['duration'] as int?,
        frequency: json['frequency'] as String?,
        contraindications: json['contraindications'] as String?,
        imageUrl: json['imageUrl'] as String?,
        videoUrl: json['videoUrl'] as String?,
        doctorNotes: json['doctorNotes'] as String?,
      );

  @override
  List<Object?> get props => [id, name, type, category, level];
}
