import 'package:equatable/equatable.dart';
import 'package:therayu_user/utils/enum_parser.dart';
import 'package:therayu_user/utils/enums.dart';
import 'course_overview_model.dart';
import 'course_schedule_model.dart';

class CourseModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String thumbnail;

  final InstructorObject instructorId;
  final String style;
  final CourseLevel level;
  final CourseType type;
  final CourseMode mode;

  final double rating;
  final int totalReviews;

  final double price;
  final int durationInMinutes;

  final int maxStudents;
  final int enrolledStudents;

  final List<CourseSchedule> schedules;
  final List<CourseOverviewModel> overview;

  final bool isActive;

  const CourseModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    this.description =
        "This course is designed to relieve tension, improve flexibility, and strengthen the muscles around the lower back using therapeutic yoga techniques. Ideal for people with sedentary lifestyles, desk jobs, or yoga chronic pain.",
    required this.instructorId,
    this.style = 'type',
    required this.level,
    required this.type,
    required this.mode,
    required this.rating,
    required this.totalReviews,
    required this.price,
    required this.durationInMinutes,
    required this.maxStudents,
    required this.enrolledStudents,
    required this.schedules,
    required this.isActive,
    this.overview = const [
      CourseOverviewModel(
        id: '1',
        exerciseName: "Foundation & Grounding",
        instructorName: "Chris Doe",
        exerciseLevel: ExerciseLevel.beginner,
        durationInMinutes: 10,
      ),
      CourseOverviewModel(
        id: '2',
        exerciseName: "Spinal Flexibility & Back Health",
        instructorName: "Chris Doe",
        exerciseLevel: ExerciseLevel.beginner,
        durationInMinutes: 10,
      ),
      CourseOverviewModel(
        id: '3',
        exerciseName: "Hip Opening",
        instructorName: "Chris Doe",
        exerciseLevel: ExerciseLevel.beginner,
        durationInMinutes: 5,
      ),
      CourseOverviewModel(
        id: '4',
        exerciseName: "Strength & Core Stability",
        instructorName: "Chris Doe",
        exerciseLevel: ExerciseLevel.intermediate,
        durationInMinutes: 15,
      ),
    ],
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'],
      title: json['title'],
      thumbnail: json['thumbnail'],
      instructorId: InstructorObject.fromJson(json['instructorId']),
      level: enumFromString(
        CourseLevel.values,
        json['level']?.toString(),
        fallback: CourseLevel.beginner,
      ),
      type: enumFromString(
        CourseType.values,
        json['type']?.toString(),
        fallback: CourseType.group,
      ),
      mode: enumFromString(
        CourseMode.values,
        json['mode']?.toString(),
        fallback: CourseMode.online,
      ),
      rating: (json['rating'] as num).toDouble(),
      totalReviews: json['totalReviews'],
      price: (json['price'] as num).toDouble(),
      durationInMinutes: json['durationInMinutes'],
      maxStudents: json['maxStudents'],
      enrolledStudents: json['enrolledStudents'],
      schedules: (json['schedules'] as List)
          .map((e) => CourseSchedule.fromJson(e))
          .toList(),
      isActive: json['isActive'],
    );
  }

  bool get isFull => enrolledStudents >= maxStudents;

  @override
  List<Object?> get props => [
    id,
    title,
    thumbnail,
    instructorId,
    level,
    type,
    mode,
    rating,
    totalReviews,
    price,
    durationInMinutes,
    maxStudents,
    enrolledStudents,
    schedules,
    isActive,
  ];
}

class InstructorObject {
  final String id;
  final String instructorName;

  InstructorObject({required this.id, required this.instructorName});

  factory InstructorObject.fromJson(Map<String, dynamic> json) {
    return InstructorObject(
      id: json['id'],
      instructorName: json['instructorName'],
    );
  }
}
