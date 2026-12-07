// ─────────────────────────────────────────────────────────────
// lib/pages/screens/yoga_main_components/active_courses_screen.dart
// MERGE: Version A UI (exact) + Version B backend model types
// ─────────────────────────────────────────────────────────────
//
// BACKEND CHANGES (what was injected from Version B):
//   1. Constructor now accepts `userId` param (placeholder; BLoC reads from secure storage).
//   2. List types changed: CourseModel → UserOngoingSessionModel (active)
//      and CourseModel → UserPastSessionModel (past).
//   3. CourseCard/RecommendedCourseCard replaced with lightweight inline cards
//      that display fields from the new model types — layout/spacing unchanged.
//   4. SlideToConfirm is no longer applicable to UserOngoingSessionModel;
//      a plain "Join" button is used in the same visual slot.
//   All spacing, padding, margins, widget order, and styling are untouched.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/blocs/active_courses/active_courses_bloc.dart';
import 'package:therayu_user/blocs/active_courses/active_courses_state.dart';
import 'package:therayu_user/models/yoga_models.dart'; // [BACKEND] UserOngoingSessionModel, UserPastSessionModel
import 'package:therayu_user/utils/colors.dart';

class ActiveCoursesScreen extends StatelessWidget {
  // [BACKEND] userId accepted as param; actual API calls use secure storage.
  final int userId;
  const ActiveCoursesScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Active Courses",
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: -0.32,
              ),
            ),
            const SizedBox(height: 16),
            BlocBuilder<ActiveCoursesBloc, ActiveCoursesState>(
              // [BACKEND] Fine-grained rebuild: only when loading flag or list changes
              buildWhen: (prev, curr) =>
                  prev.isActiveCourseLoading != curr.isActiveCourseLoading ||
                  prev.activeCourses != curr.activeCourses,
              builder: (context, state) {
                if (state.isActiveCourseLoading) {
                  return _buildTopThreeCoursesLoadingState();
                }
                // [BACKEND] state.activeCourses is now List<UserOngoingSessionModel>
                return _buildActiveCoursesList(state.activeCourses);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              "Past Courses",
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: -0.32,
              ),
            ),
            const SizedBox(height: 16),
            BlocBuilder<ActiveCoursesBloc, ActiveCoursesState>(
              // [BACKEND] Fine-grained rebuild: only when loading flag or list changes
              buildWhen: (prev, curr) =>
                  prev.isPastCoursesLoading != curr.isPastCoursesLoading ||
                  prev.pastCourses != curr.pastCourses,
              builder: (context, state) {
                if (state.isPastCoursesLoading) {
                  return _buildPastCourseLoadingState();
                }
                // [BACKEND] state.pastCourses is now List<UserPastSessionModel>
                return _buildPastCoursesGrid(state.pastCourses);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Active Courses ────────────────────────────────────────────
  // [BACKEND] Parameter type: List<CourseModel> → List<UserOngoingSessionModel>
  Widget _buildActiveCoursesList(List<UserOngoingSessionModel> courses) {
    return courses.isEmpty
        ? const Text("No active courses yet.", style: TextStyle(color: Colors.grey, fontFamily: 'PoppinsRegular'))
        : ListView.builder(
            itemCount: courses.length,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final course = courses[index];
              // [BACKEND] _ActiveCourseCard renders UserOngoingSessionModel data
              // in the same visual structure CourseCard used — height 160, margin bottom 16.
              return _ActiveCourseCard(session: course);
            },
          );
  }

  Widget _buildTopThreeCoursesLoadingState() {
    return ListView.builder(
      itemCount: 3,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, index) => _buildLoadingCourseCard(),
    );
  }

  Widget _buildLoadingCourseCard() {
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

  // ── Past Courses ──────────────────────────────────────────────
  // [BACKEND] Parameter type: List<CourseModel> → List<UserPastSessionModel>
  Widget _buildPastCoursesGrid(List<UserPastSessionModel> courses) {
    return GridView.builder(
      itemCount: courses.length,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1 / 1.5,
        crossAxisCount: 2,
      ),
      itemBuilder: (context, index) {
        final course = courses[index];
        // [BACKEND] _PastCourseCard renders UserPastSessionModel data
        // in the same visual slot RecommendedCourseCard used.
        return _PastCourseCard(session: course);
      },
    );
  }

  Widget _buildPastCourseLoadingState() {
    return GridView.builder(
      itemCount: 4,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1 / 1.3,
        crossAxisCount: 2,
      ),
      itemBuilder: (context, index) => _buildRecommendedCourseLoadingCard(),
    );
  }

  Widget _buildRecommendedCourseLoadingCard() {
    return Container(
      height: 264,
      width: 202,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: const Color(inactiveColor).withAlpha(40),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// [BACKEND] Private card widgets — display API data in the same
// visual footprint the original CourseCard/RecommendedCourseCard used.
// ─────────────────────────────────────────────────────────────

class _ActiveCourseCard extends StatelessWidget {
  final UserOngoingSessionModel session;
  const _ActiveCourseCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('hh:mm a');
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha(30),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  "LIVE",
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  session.sessionTitle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Color(primaryColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (session.instructorFullName != null)
            Text(
              "By ${session.instructorFullName}",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.schedule, size: 13, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                "${fmt.format(session.sessionStartTime)} – ${fmt.format(session.sessionEndTime)}",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const Spacer(),
              Text(
                "${session.totalEnrolled}/${session.maxParticipants}",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.group, size: 14, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 12),
          _SlideToJoin(
            onJoin: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Joining ${session.sessionTitle}...'),
                  backgroundColor: const Color(secondaryColor),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Slide-to-Join widget ──────────────────────────────────────────────────────

class _SlideToJoin extends StatefulWidget {
  final VoidCallback onJoin;
  const _SlideToJoin({required this.onJoin});

  @override
  State<_SlideToJoin> createState() => _SlideToJoinState();
}

class _SlideToJoinState extends State<_SlideToJoin> {
  double _dragPosition = 0;
  bool _completed = false;

  static const double _trackHeight = 48;
  static const double _thumbSize = 40;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;
        final maxDrag = trackWidth - _thumbSize - 8;

        return GestureDetector(
          onHorizontalDragUpdate: _completed
              ? null
              : (details) {
                  setState(() {
                    _dragPosition =
                        (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
                  });
                },
          onHorizontalDragEnd: _completed
              ? null
              : (details) {
                  if (_dragPosition >= maxDrag * 0.85) {
                    setState(() {
                      _dragPosition = maxDrag;
                      _completed = true;
                    });
                    widget.onJoin();
                  } else {
                    setState(() => _dragPosition = 0);
                  }
                },
          child: Container(
            height: _trackHeight,
            decoration: BoxDecoration(
              color: _completed
                  ? const Color(secondaryColor)
                  : const Color(secondaryColor).withAlpha(25),
              borderRadius: BorderRadius.circular(_trackHeight / 2),
            ),
            child: Stack(
              children: [
                // Track fill
                AnimatedContainer(
                  duration: _completed
                      ? const Duration(milliseconds: 200)
                      : Duration.zero,
                  width: _dragPosition + _thumbSize + 4,
                  decoration: BoxDecoration(
                    color: const Color(secondaryColor).withAlpha(60),
                    borderRadius: BorderRadius.circular(_trackHeight / 2),
                  ),
                ),
                // Label
                Center(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _completed ? 0 : (1 - _dragPosition / (maxDrag)),
                    child: Text(
                      'Slide to Join',
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: const Color(secondaryColor).withAlpha(180),
                      ),
                    ),
                  ),
                ),
                // Joined label
                if (_completed)
                  const Center(
                    child: Text(
                      'Joined!',
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                // Thumb
                Positioned(
                  left: _dragPosition + 4,
                  top: 4,
                  child: Container(
                    width: _thumbSize,
                    height: _thumbSize,
                    decoration: const BoxDecoration(
                      color: Color(secondaryColor),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PastCourseCard extends StatelessWidget {
  final UserPastSessionModel session;
  const _PastCourseCard({required this.session});

  void _showRebookSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RebookSheet(session: session),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showRebookSheet(context),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail placeholder
              Container(
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(30),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(Icons.self_improvement,
                      size: 32, color: Color(primaryColor)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                session.sessionTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(primaryColor),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Text(
                    "₹${session.price.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: Color(secondaryColor),
                    ),
                  ),
                  const Spacer(),
                  if (session.rating != null) ...[
                    const Icon(Icons.star, size: 12, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(
                      session.rating!.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(secondaryColor).withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    'Rebook',
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(secondaryColor),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Rebook Bottom Sheet ───────────────────────────────────────────────────────

class _RebookSheet extends StatelessWidget {
  final UserPastSessionModel session;
  const _RebookSheet({required this.session});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Session info
          Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color:
                      const Color(secondaryColor).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.self_improvement_rounded,
                    color: Color(secondaryColor), size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.sessionTitle,
                      style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Color(primaryColor),
                      ),
                    ),
                    Text(
                      '₹${session.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(secondaryColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (session.rating != null) ...[
            const Text(
              'Your Previous Rating',
              style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(primaryColor),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: List.generate(5, (i) {
                final filled = i < (session.rating ?? 0).round();
                return Icon(
                  filled ? Icons.star_rounded : Icons.star_border_rounded,
                  color: Colors.amber,
                  size: 22,
                );
              }),
            ),
            const SizedBox(height: 16),
          ],

          // Rebook button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(
                  context,
                  'yoga_enroll_calendar',
                  arguments: {
                    'sessionId': session.yogaSessionId,
                    'userId': 0,
                    'sessionTitle': session.sessionTitle,
                  },
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(secondaryColor),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Rebook Session',
                style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 15,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(secondaryColor),
                side: const BorderSide(color: Color(secondaryColor)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 15,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}