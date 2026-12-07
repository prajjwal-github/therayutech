import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/user_profile/user_profile_model.dart';

abstract class UserProfileState extends Equatable {
  const UserProfileState();
  @override
  List<Object?> get props => [];
}

class UserProfileInitial extends UserProfileState {}

class UserProfileLoading extends UserProfileState {}

class UserProfileLoaded extends UserProfileState {
  final UserProfileModel userProfileModel;

  const UserProfileLoaded(this.userProfileModel);

  @override
  List<Object?> get props => [userProfileModel ];
}

class UserProfileError extends UserProfileState {
  final String message;
  const UserProfileError(this.message);
  @override
  List<Object?> get props => [message];
}

class UserProfileSaved extends UserProfileState {
  final UserProfileModel userProfileModel;
  const UserProfileSaved(this.userProfileModel);
  @override
  List<Object?> get props => [userProfileModel];
}

class ProgressLogSubmitting extends UserProfileState {
  final UserProfileModel userProfileModel;
  const ProgressLogSubmitting(this.userProfileModel);
  @override
  List<Object?> get props => [userProfileModel];
}

class ProgressLogSubmitted extends UserProfileState {
  final UserProfileModel userProfileModel;
  const ProgressLogSubmitted(this.userProfileModel);
  @override
  List<Object?> get props => [userProfileModel];
}

class ProgressLogError extends UserProfileState {
  final UserProfileModel userProfileModel;
  final String message;
  const ProgressLogError(this.userProfileModel, this.message);
  @override
  List<Object?> get props => [userProfileModel, message];
}