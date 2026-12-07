import 'package:equatable/equatable.dart';

class PillState extends Equatable {
  const PillState();
  @override
  List<Object?> get props => [];
}

class PillInitial extends PillState {}

class PillLoading extends PillState {}

class PillLoaded extends PillState {
  final List<Map<String, String>> pills;

  const PillLoaded({required this.pills});

  @override
  List<Object?> get props => [pills];
}

class PillError extends PillState {
  final String message;

  const PillError(this.message);

  @override
  List<Object?> get props => [message];
}
