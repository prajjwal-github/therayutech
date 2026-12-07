import 'package:therayu_user/models/course_model.dart';
import 'package:therayu_user/models/instructor_model.dart';
import 'package:therayu_user/models/review_model.dart';

class InstructorDetailsResponse {
  final InstructorModel instructor;
  final List<CourseModel> courses;
  final List<ReviewModel> reviews;

  InstructorDetailsResponse({
    required this.instructor,
    required this.courses,
    required this.reviews,
  });
}
