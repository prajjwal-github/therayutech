import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/models/course_model.dart';
import 'package:therayu_user/models/instructor_model.dart';
import 'package:therayu_user/models/overview/licensing_model.dart';
import 'package:therayu_user/models/review_model.dart';
import 'package:therayu_user/services/instructor_service.dart';
import 'instructor_event.dart';
import 'instructor_state.dart';

class InstructorBloc extends Bloc<InstructorEvent, InstructorState> {


  final InstructorService _instructorService = InstructorService();

  InstructorBloc() : super(const InstructorState()) {
    on<LoadInstructor>(_onLoadInstructor);
  }

  Future<void> _onLoadInstructor(
    LoadInstructor event,
    Emitter<InstructorState> emit,
  ) async {
    emit(InstructorLoading());
    try {
      final int instructorId = int.tryParse(event.instructorId) ?? 0;
      final Map<String, dynamic> data = await _instructorService
          .getInstructorProfile(instructorId);

      final instructor = _mapToInstructorModel(instructorId, data);

      emit(
        InstructorLoaded(
          instructor: instructor,
          courses: const <CourseModel>[],
          reviews: const <ReviewModel>[],
        ),
      );
    } catch (e) {
      emit(InstructorError(e.toString()));
    }
  }

  InstructorModel _mapToInstructorModel(
    int instructorId,
    Map<String, dynamic> data,
  ) {
    final fullName = (data['instructorFullName'] as String? ?? '').trim();
    final nameParts = fullName.split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts.first : '';
    final lastName = nameParts.length > 1 ? nameParts.last : '';
    final middleName = nameParts.length > 2
        ? nameParts.sublist(1, nameParts.length - 1).join(' ')
        : '';

    final licenses = <LicensingModel>[];
    if (data['certificate'] != null || data['issuingOrganization'] != null) {
      licenses.add(
        LicensingModel(
          title: data['certificate'] as String? ?? '',
          issuingOrganization: data['issuingOrganization'] as String? ?? '',
          issuedYear: data['validTill'] != null
              ? (data['validTill'] as String).substring(0, 4)
              : '',
        ),
      );
    }

    return InstructorModel(
      id: instructorId.toString(),
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      profileImage: data['profilePicUrl'] as String? ?? '',
      bio: data['bio'] as String? ?? '',
      experienceYears: data['experienceYears'] as int? ?? 0,
      rating: ((data['instructorRating'] as num?) ?? 0).toDouble(),
      totalStudents: data['totalStudents'] as int? ?? 0,
      specializations: data['category'] != null
          ? [data['category'] as String]
          : [],
      certificates: data['certificateNumber'] != null
          ? [data['certificateNumber'] as String]
          : [],
      experiences: const [],
      classes: const [],
      educations: const [],
      licenses: licenses,
      isVerified: true,
    );
  }
}
