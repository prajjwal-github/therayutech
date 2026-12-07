import 'package:equatable/equatable.dart';

abstract class TopDoctorEvent extends Equatable {
  const TopDoctorEvent();
  @override
  List<Object?> get props => [];
}

class LoadTopDoctor extends TopDoctorEvent {}