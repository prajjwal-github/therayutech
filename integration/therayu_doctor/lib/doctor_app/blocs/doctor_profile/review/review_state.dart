import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/review_model.dart';

abstract class ReviewState extends Equatable {
  const ReviewState();
  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {}

class ReviewLoading extends ReviewState {}

class ReviewLoaded extends ReviewState {
  final FeedBackModel feedBack;
  const ReviewLoaded({required this.feedBack});

  @override
  List<Object?> get props => [feedBack];
}

class ReviewError extends ReviewState {
  final String message;
  const ReviewError({required this.message});

  @override
  List<Object?> get props => [message];
}