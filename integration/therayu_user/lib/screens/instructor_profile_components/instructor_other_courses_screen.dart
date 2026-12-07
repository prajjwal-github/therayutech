import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/blocs/instructor/instructor_bloc.dart';
import 'package:therayu_user/blocs/instructor/instructor_event.dart';
import 'package:therayu_user/blocs/instructor/instructor_state.dart';
import 'package:therayu_user/components/cards/course_card.dart';
import 'package:therayu_user/models/course_model.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/enums.dart';

class InstructorOtherCourseScreen extends StatefulWidget {
  final List<CourseModel>? courses;
  final bool isLoading;
  const InstructorOtherCourseScreen({
    super.key,
    this.courses,
    this.isLoading = true,
  });

  @override
  State<InstructorOtherCourseScreen> createState() =>
      _InstructorOtherCourseScreenState();
}

class _InstructorOtherCourseScreenState
    extends State<InstructorOtherCourseScreen> {
  CourseType _selectedType = CourseType.personal;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InstructorBloc, InstructorState>(
      builder: (context, state) {
        if (widget.isLoading) {
          return _buildCoursesLoadingState();
        }

        if (!widget.isLoading && widget.courses == null) {
          return Center(child: Text("No Data Found!"));
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCategoryButtons(),
              const SizedBox(height: 16),
              Expanded(child: _buildCourseList(widget.courses!.where((e) => e.type == _selectedType).toList())),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCourseList(List<CourseModel> courses) {
    return ListView.separated(
      itemCount: courses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final course = courses[index];
        return CourseCard(
          course: course,
          onEnrollPressed: () {},
          leftWidget: GestureDetector(
            onTap: () => _toggleFavorite(course),
            child: _favourites.contains(course.id)
                ? const Icon(Icons.favorite, color: Colors.red, size: 24)
                : SvgPicture.asset(
                    "assets/icons/instructor_profile_icons/heart_outlined.svg",
                    height: 24,
                    width: 24,
                  ),
          ),
          showInstructorName: false,
        );
      },
    );
  }

  Widget _buildCoursesLoadingState() {
    return ListView.separated(
      itemCount: 3,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _buildLoadingCard(),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: const Color(inactiveColor).withAlpha(40),
        borderRadius: BorderRadius.circular(8),
      ),
      height: 160,
      width: double.infinity,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            "assets/icons/empty_state.svg",
            height: 120,
            width: 120,
          ),
          const SizedBox(height: 24),
          Text(
            'No ${_selectedType.displayName} Courses',
            style: const TextStyle(
              fontFamily: "PoppinsRegular",
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This instructor hasn\'t added any ${_selectedType.displayName.toLowerCase()} courses yet.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: "PoppinsRegular",
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Color(0xFF797373),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Oops! Something went wrong',
            style: TextStyle(
              fontFamily: "PoppinsRegular",
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF797373),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _retryLoadCourses,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(secondaryColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text(
              'Retry',
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButtons() {
    return Row(
      children: [
        Expanded(child: _buildCategoryButton(CourseType.personal)),
        const SizedBox(width: 20),
        Expanded(child: _buildCategoryButton(CourseType.group)),
      ],
    );
  }

  Widget _buildCategoryButton(CourseType type) {
    final isSelected = _selectedType == type;

    return FilledButton(
      onPressed: () {
        if (_selectedType != type) {
          setState(() {
            _selectedType = type;
          });
        }
      },
      style: FilledButton.styleFrom(
        foregroundColor: isSelected
            ? const Color(0xFFFFFFFF)
            : const Color(secondaryColor),
        backgroundColor: isSelected
            ? const Color(secondaryColor)
            : const Color(secondaryColor).withAlpha(26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        minimumSize: const Size(0, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(vertical: 8),
      ),
      child: Text(
        type.displayName,
        style: TextStyle(
          fontFamily: "PoppinsRegular",
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          letterSpacing: 0,
        ),
      ),
    );
  }

  final Set<String> _favourites = {};

  void _toggleFavorite(CourseModel course) {
    setState(() {
      if (_favourites.contains(course.id)) {
        _favourites.remove(course.id);
      } else {
        _favourites.add(course.id);
      }
    });
  }

  void _retryLoadCourses() {
    context.read<InstructorBloc>().add(LoadInstructor('1'));
  }
}
