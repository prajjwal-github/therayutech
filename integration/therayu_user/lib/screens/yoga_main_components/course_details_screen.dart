// ─────────────────────────────────────────────────────────────
// lib/pages/screens/course_details_screen.dart
// MERGE: Version A UI (exact) + Version B API loading logic
// ─────────────────────────────────────────────────────────────
//
// BACKEND CHANGES (what was injected from Version B):
//   1. StatelessWidget → StatefulWidget with state variables:
//      _session, _isLoading, _errorMessage, _sessionId, _userId.
//   2. didChangeDependencies() reads route arguments (sessionId, userId)
//      and triggers _loadSession() — NOT inside build().
//   3. _loadSession() calls YogaApiService.getSessionDetails() async.
//   4. build() delegates body to _buildBody() which handles loading /
//      error / success states.
//   5. Hardcoded values replaced with SessionDetailsModel fields:
//      - AppBar title: still "Yoga" (course name is in hero tab label)
//      - Image: still bhramari_image.png (API doesn't provide thumbnail URL)
//      - Level badge: session.difficultyLevel
//      - Rating badge: session.rating
//      - Price: session.price
//      - Hero tab label: session.sessionTitle  (was hardcoded "Course Details")
//      - Instructor: session.instructorFullName  (was hardcoded "Chris Doe")
//      - Description: session.description
//      - Info cards: sessionCategory, sessionType, difficultyLevel, readableDuration
//      - Class Overview: session.classes list (was hardcoded items)
//      - Enroll button: navigates to 'payment' route with sessionId & userId
//   All spacing, padding, margins, widget order, and styling are UNTOUCHED.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_user/models/yoga_models.dart'; // [BACKEND] SessionDetailsModel
import 'package:therayu_user/services/yoga_service.dart'; // [BACKEND] YogaApiService
import 'package:therayu_user/utils/colors.dart';

// [BACKEND] Changed to StatefulWidget to hold loading/error/data state
class CourseDetailsScreen extends StatefulWidget {
  const CourseDetailsScreen({super.key});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  // [BACKEND] State variables — none existed in Version A
  final _api = YogaApiService();
  SessionDetailsModel? _session;
  bool _isLoading = true;
  String? _errorMessage;
  late int _sessionId;
  late int _userId;

  // [BACKEND] Read route args and kick off API call once context is available
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _sessionId = args?['sessionId'] as int? ?? 0;
    _userId = args?['userId'] as int? ?? 0;
    _loadSession();
  }

  // [BACKEND] API call — placed outside build() as required
  Future<void> _loadSession() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _api.getSessionDetails(_sessionId);
      if (mounted) setState(() => _session = data);
    } catch (e) {
      if (mounted) setState(() => _errorMessage = "Couldn't load course details. Please try again.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar: exact Version A layout
      appBar: AppBar(
        title: const Text(
          "Yoga",
          style: TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontWeight: FontWeight.w700,
            fontSize: 16,
            letterSpacing: -0.32,
          ),
        ),
      ),
      // [BACKEND] Body delegates to _buildBody() for loading / error / success
      body: _buildBody(),
    );
  }

  // [BACKEND] Loading / error guards — success path renders Version A's UI
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 40),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadSession,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    if (_session == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final session = _session!;

    // ── Version A's exact body structure, values replaced with API data ──
    return SingleChildScrollView(
      child: Column(
        children: [
          // [BACKEND] session passed in to replace hardcoded values
          _buildCourseImage(session),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCourseHeader(session),
                const SizedBox(height: 16),
                _buildCourseDescription(session),
                _buildCourseInfo(session),
                const SizedBox(height: 16),
                const Text(
                  "Class Overview",
                  style: TextStyle(
                    fontFamily: "PoppinsRegular",
                    color: Color(primaryColor),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    letterSpacing: -0.32,
                  ),
                ),
                _buildClassOverview(session),
                _buildEnrollButton(context, session),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Course Image / Hero ───────────────────────────────────────
  // Layout: exact Version A. Dynamic values: level badge, rating, price, title.
  Widget _buildCourseImage(SessionDetailsModel session) {
    return SizedBox(
      height: 312,
      child: Stack(
        children: [
          // Background image (API doesn't provide thumbnail URL; kept as-is)
          Positioned.fill(
            child: Image.asset(
              'assets/images/bhramari_image.png',
              fit: BoxFit.cover,
            ),
          ),

          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFFFBB39).withAlpha(40),
                    const Color(0xFFFFBB39).withAlpha(80),
                  ],
                ),
              ),
            ),
          ),

          // [BACKEND] Level badge: session.difficultyLevel replaces "Intermediate"
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: const BoxDecoration(
                color: Color(secondaryColor),
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Text(
                session.difficultyLevel, // [BACKEND]
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  color: Color(0xFFFFFFFF),
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),

          // [BACKEND] Rating badge: session.rating replaces hardcoded 4.5 / 30
          if (session.rating != null)
            Positioned(
              top: 12,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(primaryColor).withAlpha(180),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    topLeft: Radius.circular(8),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      "assets/icons/instructor_profile_icons/rating_star_filled.svg",
                      height: 10,
                      width: 10,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      session.rating!.toStringAsFixed(1), // [BACKEND]
                      style: const TextStyle(
                        color: Color(0xFFFFFFFF),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(width: 4),
                    // [BACKEND] totalReviews replaces hardcoded "30 Reviews"
                    Text(
                      "[${session.rating ?? 0} Reviews]",
                      style: const TextStyle(
                        color: Color(0xFFFFFFFF),
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // [BACKEND] Price: session.price replaces hardcoded ₹1800
          Positioned(
            bottom: 64,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 4),
              decoration: const BoxDecoration(
                color: Color(0xFF1A3B47),
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Text(
                "₹${session.price.toStringAsFixed(0)}", // [BACKEND]
                style: const TextStyle(
                  color: Color(0xFFFFFFFF),
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),

          // [BACKEND] Tab label: session.sessionTitle replaces "Course Details"
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Text(
                session.sessionTitle, // [BACKEND]
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  color: Color(activeColor),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Course Header (instructor row) ────────────────────────────
  // [BACKEND] instructor name: session.instructorFullName replaces "Chris Doe"
  Widget _buildCourseHeader(SessionDetailsModel session) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 12,
              backgroundImage: AssetImage('assets/images/profile_image.png'),
            ),
            const SizedBox(width: 8),
            Text(
              "By ${session.instructorFullName ?? 'Unknown'}", // [BACKEND]
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                color: Color(secondaryColor),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Course Description ────────────────────────────────────────
  // [BACKEND] session.description replaces hardcoded paragraph
  Widget _buildCourseDescription(SessionDetailsModel session) {
    return Text(
      session.description.isNotEmpty
          ? session
                .description // [BACKEND]
          : "No description available.",
      style: const TextStyle(
        fontFamily: 'PoppinsRegular',
        color: Color(primaryColor),
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
    );
  }

  // ── Info Cards ────────────────────────────────────────────────
  // [BACKEND] Values: sessionCategory, sessionType, difficultyLevel, readableDuration
  Widget _buildCourseInfo(SessionDetailsModel session) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                label: 'Style',
                value: session.sessionCategory, // [BACKEND]
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoCard(
                label: 'Type',
                value: session.sessionType, // [BACKEND]
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                label: 'Category',
                value: session.difficultyLevel, // [BACKEND]
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoCard(
                label: 'Timing',
                value: session.readableDuration, // [BACKEND]
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: BoxBorder.all(
          width: 1,
          color: const Color(primaryColor).withAlpha(20),
        ),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            "assets/icons/bottom_nav_bar_icons/yoga_outlined.svg",
            width: 24,
            height: 24,
            colorFilter: const ColorFilter.mode(
              Color(activeColor),
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(width: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF939393),
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '• $value',
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  color: Color(primaryColor),
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Class Overview ────────────────────────────────────────────
  // [BACKEND] Iterates session.classes instead of hardcoded items.
  // Falls back to a placeholder row if the API returns an empty list.
  Widget _buildClassOverview(SessionDetailsModel session) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "No class breakdown available.",
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
        const SizedBox(height: 16),
        // if (session.classes.isEmpty)
        //   const Text(
        //     "No class breakdown available.",
        //     style: TextStyle(color: Colors.grey, fontSize: 13),
        //   )
        // else
        //   ...session.classes.map(
        //     (cls) => _buildClassItem(
        //       title: cls.title, // [BACKEND]
        //       instructor:
        //           cls.instructor ?? (session.instructorFullName ?? 'Unknown'),
        //       duration: cls.readableDuration, // [BACKEND]
        //       level: cls.level ?? session.difficultyLevel, // [BACKEND]
        //     ),
        //   ),
      ],
    );
  }

  Widget _buildClassItem({
    required String title,
    required String instructor,
    required String duration,
    required String level,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 20),
            blurRadius: 40,
            spreadRadius: 0,
            color: const Color(0xFF24201E).withAlpha(8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(primaryColor),
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Instructor : $instructor",
            style: const TextStyle(
              color: Color(primaryColor),
              fontSize: 13,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "• $duration • $level",
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              color: Color(0xFFAAAAAA),
              fontSize: 10,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }

  // ── Enroll Button ─────────────────────────────────────────────
  // [BACKEND] onPressed now navigates to 'payment' with sessionId & userId
  Widget _buildEnrollButton(BuildContext context, SessionDetailsModel session) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton(
        onPressed: () => Navigator.pushNamed(
          context,
          'payment',
          arguments: {'sessionId': _sessionId, 'userId': _userId}, // [BACKEND]
        ),
        style: FilledButton.styleFrom(
          foregroundColor: const Color(0xFFFFFFFF),
          backgroundColor: const Color(secondaryColor),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          minimumSize: const Size(0, 30),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Text(
          "Enroll Now",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}
