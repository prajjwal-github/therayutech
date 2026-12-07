import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/home/home_event.dart';
import 'package:therayu_user/blocs/home/home_state.dart';
import 'package:therayu_user/services/home_service.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {

  final HomeService _homeService = HomeService();

  HomeBloc() : super(HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
  }

  Future<void> _onLoadHomeData(
    LoadHomeData event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());
    try {
      final homeData = await _homeService.getHomeData();
      emit(HomeLoaded(homeData));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
