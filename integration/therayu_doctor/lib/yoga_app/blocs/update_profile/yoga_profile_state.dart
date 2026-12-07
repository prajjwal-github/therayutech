import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/yoga_app/models/yoga_profile_data.dart';

abstract class YogaProfileState extends Equatable {
  const YogaProfileState();
  @override
  List<Object?> get props => [];
}

class YogaProfileLoading extends YogaProfileState {}

class YogaProfileLoaded extends YogaProfileState {
  final int stepIndex;
  final YogaProfileData data;

  const YogaProfileLoaded({required this.stepIndex, required this.data});
  YogaProfileLoaded copyWith({int? stepIndex, YogaProfileData? data}) {
    return YogaProfileLoaded(
      stepIndex: stepIndex ?? this.stepIndex,
      data: data ?? this.data,
    );
  }

  @override
  List<Object?> get props => [stepIndex, data];
}

class YogaProfileError extends YogaProfileState {
  final String message;

  const YogaProfileError({required this.message});

  @override
  List<Object?> get props => [message];
}
