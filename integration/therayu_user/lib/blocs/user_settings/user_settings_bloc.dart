import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/user_settings/user_settings_event.dart';
import 'package:therayu_user/blocs/user_settings/user_settings_state.dart';
import 'package:therayu_user/services/user_settings_service.dart';

class UserSettingsBloc extends Bloc<UserSettingsEvent, UserSettingsState> {

  final UserSettingsService _service = UserSettingsService();

  UserSettingsBloc() : super(UserSettingsInitial()) {
    on<LoadUserSettings>(_onLoad);
    on<SaveUserSettings>(_onSave);
  }

  Future<void> _onLoad(
    LoadUserSettings event,
    Emitter<UserSettingsState> emit,
  ) async {
    emit(UserSettingsLoading());
    try {
      final settings = await _service.getSettings();
      emit(UserSettingsLoaded(settings));
    } catch (e) {
      emit(UserSettingsLoaded(const UserSettingsModel()));
    }
  }

  Future<void> _onSave(
    SaveUserSettings event,
    Emitter<UserSettingsState> emit,
  ) async {
    emit(UserSettingsSaving(event.settings));
    try {
      final saved = await _service.updateSettings(event.settings);
      emit(UserSettingsSaved(saved));
    } catch (e) {
      emit(UserSettingsError(e.toString()));
    }
  }
}
