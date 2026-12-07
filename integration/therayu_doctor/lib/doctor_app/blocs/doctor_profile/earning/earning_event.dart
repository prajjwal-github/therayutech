import 'package:equatable/equatable.dart';

abstract class EarningsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadEarnings extends EarningsEvent {}

class ChangePeriod extends EarningsEvent {
  final String period;

  ChangePeriod(this.period);

  @override
  List<Object?> get props => [period];
}