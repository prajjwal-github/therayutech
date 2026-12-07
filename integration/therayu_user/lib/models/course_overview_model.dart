import 'package:therayu_user/utils/enums.dart';

class CourseOverviewModel {
  final String id;
  final String exerciseName;
  final String instructorName;
  final ExerciseLevel exerciseLevel;
  final int durationInMinutes;

  const CourseOverviewModel({
    required this.id,
    required this.exerciseName,
    required this.instructorName,
    required this.exerciseLevel,
    required this.durationInMinutes,
  });


}
