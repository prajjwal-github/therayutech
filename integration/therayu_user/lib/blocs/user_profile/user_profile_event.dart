import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/create_user_profile.dart';

abstract class UserProfileEvent extends Equatable {
  const UserProfileEvent();
  @override
  List<Object?> get props => [];
}

class LoadUserProfileData extends UserProfileEvent {}

class UpdateUserProfile extends UserProfileEvent {
  final UserProfileData profileData;
  const UpdateUserProfile(this.profileData);
  @override
  List<Object?> get props => [profileData];
}

class SubmitProgressLog extends UserProfileEvent {
  final int painLevel;
  final String? mobility;
  final String? notes;

  const SubmitProgressLog({required this.painLevel, this.mobility, this.notes});

  @override
  List<Object?> get props => [painLevel, mobility, notes];
}

/// Mark / un-mark an assigned exercise as done (updates Exercise Done).
class ToggleExerciseDone extends UserProfileEvent {
  final int exerciseId;
  const ToggleExerciseDone(this.exerciseId);

  @override
  List<Object?> get props => [exerciseId];
}