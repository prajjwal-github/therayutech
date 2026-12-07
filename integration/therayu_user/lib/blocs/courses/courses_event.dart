import 'package:equatable/equatable.dart';

abstract class CoursesEvent extends Equatable {
  const CoursesEvent();

  @override
  List<Object?> get props => [];
}

class LoadCoursesScreen extends CoursesEvent {
  const LoadCoursesScreen();
}

class RefreshCoursesScreen extends CoursesEvent {
  const RefreshCoursesScreen();
}
