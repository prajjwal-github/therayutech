import 'package:equatable/equatable.dart';
import 'package:therayu_user/utils/enums.dart';

class CourseSchedule extends Equatable {
  final WeekDay day;
  final String startTime; // 05:30 AM
  final String endTime; // 06: 30 AM

  const CourseSchedule({
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  factory CourseSchedule.fromJson(Map<String, dynamic> json) {
    return CourseSchedule(
      day: WeekDay.values.byName(json['day']),
      startTime: json['startTime'],
      endTime: json['endTime'],
    );
  }

  @override
  List<Object?> get props => [day, startTime, endTime];
}
