import 'package:equatable/equatable.dart';
import 'package:therayu_user/services/user_settings_service.dart';

abstract class UserSettingsEvent extends Equatable {
  const UserSettingsEvent();
  @override
  List<Object?> get props => [];
}

class LoadUserSettings extends UserSettingsEvent {}

class SaveUserSettings extends UserSettingsEvent {
  final UserSettingsModel settings;
  const SaveUserSettings(this.settings);
  @override
  List<Object?> get props => [settings];
}
