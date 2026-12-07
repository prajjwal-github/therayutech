import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/blocs/instructor/instructor_bloc.dart';
import 'package:therayu_user/blocs/instructor/instructor_event.dart';
import 'package:therayu_user/blocs/instructor/instructor_state.dart';
import 'package:therayu_user/components/state_views.dart';
import 'package:therayu_user/utils/colors.dart';
import 'instructor_profile_components/instructor_details_screen.dart';
import 'instructor_profile_components/instructor_other_courses_screen.dart';
import 'instructor_profile_components/instructor_reviews_screen.dart';

class InstructorProfileScreen extends StatelessWidget {
  const InstructorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InstructorBloc()..add(LoadInstructor('1')),
      child: BlocBuilder<InstructorBloc, InstructorState>(
        builder: (context, state) {
          final isLoading = state is InstructorLoading;
          final instructor = state is InstructorLoaded
              ? state.instructor
              : null;
          final courses = state is InstructorLoaded ? state.courses : null;
          final reviews = state is InstructorLoaded ? state.reviews : null;

          if (state is InstructorError) {
            return Scaffold(
              body: AppError(
                message: "Couldn't load instructor profile.",
                onRetry: () =>
                    context.read<InstructorBloc>().add(LoadInstructor('1')),
              ),
            );
          }

          return Scaffold(
            body: DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  _buildInstructorProfileHeader(
                    context: context,
                    name: '${instructor?.firstName} ${instructor?.lastName}',
                    id: instructor?.id,
                    students: instructor?.totalStudents,
                    experience: instructor?.experienceYears,
                    rating: instructor?.rating,
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 8),
                  _buildTabBar(),
                  Expanded(
                    child: TabBarView(
                      children: [
                        InstructorDetailsScreen(
                          instructor: instructor,
                          isLoading: isLoading,
                        ),
                        InstructorOtherCourseScreen(
                          courses: courses,
                          isLoading: isLoading,
                        ),
                        InstructorReviewsScreen(
                          reviews: reviews,
                          isLoading: isLoading,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  Widget _buildInstructorProfileHeader({
    required BuildContext context,
    required String? name,
    required String? id,
    required int? students,
    required int? experience,
    required double? rating,
    bool isLoading = true,
  }) {
    return Column(
      children: [
        SizedBox(
          height: 288,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Background Image + color
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SizedBox(
                  height: 216,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/images/bhramari_image.png',
                          height: 216,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          color: const Color(activeColor).withAlpha(38),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // back button
              Positioned(
                left: 16,
                top: 16,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.arrow_back,
                    color: const Color(primaryColor),
                  ),
                ),
              ),
              // Profile Avatar
              Positioned(
                top: 152,
                left: 24,
                child: isLoading
                    ? Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: const Color(
                            inactiveColor,
                          ).withAlpha(40),
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const CircleAvatar(
                          radius: 60,
                          backgroundImage: AssetImage(
                            'assets/images/profile_image.png',
                          ),
                        ),
                      ),
              ),
              // name + id
              Positioned(
                top: 228,
                left: 160,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + Verified Icon
                    if (isLoading)
                      Container(
                        height: 20,
                        width: 120,
                        decoration: BoxDecoration(
                          color: const Color(inactiveColor).withAlpha(40),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name ?? "",
                            style: const TextStyle(
                              color: Color(primaryColor),
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              letterSpacing: 0,
                            ),
                          ),
                          const SizedBox(width: 8),
                          SvgPicture.asset(
                            "assets/icons/instructor_profile_icons/verified_icon.svg",
                            height: 20,
                            width: 20,
                          ),
                        ],
                      ),
                    const SizedBox(height: 4),
                    // ID
                    if (isLoading)
                      Container(
                        height: 16,
                        width: 100,
                        decoration: BoxDecoration(
                          color: const Color(inactiveColor).withAlpha(40),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      )
                    else
                      Text(
                        id ?? "",
                        style: const TextStyle(
                          color: Color(0xFF605E5E),
                          fontWeight: FontWeight.w400,
                          fontSize: 15,
                          letterSpacing: 0,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(width: 1, color: const Color(0xFFD9D9D9)),
          ),
          child: IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildComponentColumn(
                  iconPath:
                      "assets/icons/instructor_profile_icons/profile_filled.svg",
                  title: "No.Student",
                  subTitle: students?.toString() ?? "0",
                  isLoading: isLoading,
                ),
                const VerticalDivider(color: Color(0xFFD9D9D9), width: 2),
                _buildComponentColumn(
                  iconPath:
                      "assets/icons/instructor_profile_icons/briefcase_filled.svg",
                  title: "${experience ?? 0} Years",
                  subTitle: "Experience",
                  isLoading: isLoading,
                ),
                const VerticalDivider(color: Color(0xFFD9D9D9), width: 2),
                _buildComponentColumn(
                  iconPath:
                      "assets/icons/instructor_profile_icons/star_filled.svg",
                  title: rating?.toStringAsFixed(1) ?? '0.0',
                  subTitle: "Rating",
                  isLoading: isLoading,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      indicatorWeight: 2,
      tabs: const [
        Tab(text: 'Details'),
        Tab(text: 'Other Course'),
        Tab(text: 'Review'),
      ],
    );
  }

  Widget _buildComponentColumn({
    required String iconPath,
    required String title,
    required String subTitle,
    required bool isLoading,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            SvgPicture.asset(iconPath, height: 21, width: 21),
            const SizedBox(width: 4),
            isLoading
                ? Container(
                    height: 15,
                    width: 40,
                    decoration: BoxDecoration(
                      color: const Color(inactiveColor).withAlpha(40),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )
                : Text(
                    title,
                    style: const TextStyle(
                      color: Color(primaryColor),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      letterSpacing: 0,
                      height: 1,
                    ),
                  ),
          ],
        ),
        const SizedBox(height: 4),
        isLoading
            ? Container(
                height: 13,
                width: 60,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(4),
                ),
              )
            : Text(
                subTitle,
                style: const TextStyle(
                  color: Color(0xFFD48B00),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  letterSpacing: 0,
                  height: 1,
                ),
              ),
      ],
    );
  }
}
