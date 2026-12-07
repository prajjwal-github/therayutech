import 'package:equatable/equatable.dart';
import 'package:therayu_user/services/user_settings_service.dart';

abstract class UserSettingsState extends Equatable {
  const UserSettingsState();
  @override
  List<Object?> get props => [];
}

class UserSettingsInitial extends UserSettingsState {}

class UserSettingsLoading extends UserSettingsState {}

class UserSettingsLoaded extends UserSettingsState {
  final UserSettingsModel settings;
  const UserSettingsLoaded(this.settings);
  @override
  List<Object?> get props => [settings];
}

class UserSettingsSaving extends UserSettingsState {
  final UserSettingsModel settings;
  const UserSettingsSaving(this.settings);
  @override
  List<Object?> get props => [settings];
}

class UserSettingsSaved extends UserSettingsState {
  final UserSettingsModel settings;
  const UserSettingsSaved(this.settings);
  @override
  List<Object?> get props => [settings];
}

class UserSettingsError extends UserSettingsState {
  final String message;
  const UserSettingsError(this.message);
  @override
  List<Object?> get props => [message];
}
