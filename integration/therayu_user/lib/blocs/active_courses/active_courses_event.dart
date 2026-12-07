import 'package:equatable/equatable.dart';

abstract class ActiveCoursesEvent extends Equatable {
  const ActiveCoursesEvent();

  @override
  List<Object?> get props => [];
}

class LoadActiveCoursesScreen extends ActiveCoursesEvent {
  const LoadActiveCoursesScreen();
}

class RefreshActiveCoursesScreen extends ActiveCoursesEvent {
  const RefreshActiveCoursesScreen();
}
