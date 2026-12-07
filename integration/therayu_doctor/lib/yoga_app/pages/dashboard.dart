import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/services/instructor_services.dart';
import 'package:therayu_doctor/utils/colors.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final _service = InstructorServices();
  final _storage = const FlutterSecureStorage();

  bool _loading = true;
  String _instructorName = 'Instructor';
  String _monthlyEarnings = '—';
  String _totalStudents = '—';
  String _activeCourses = '—';
  List<Map<String, dynamic>> _schedule = [];
  List<Map<String, dynamic>> _topCourses = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final name = await _storage.read(key: 'fullName') ??
          await _storage.read(key: 'doctorName') ??
          'Instructor';

      final data = await _service.getYogaDashboard();

      if (mounted) {
        setState(() {
          _instructorName = (data['name'] as String?) ?? name;
          _monthlyEarnings = data['monthlyEarnings']?.toString() ?? '—';
          _totalStudents = data['totalStudents']?.toString() ?? '—';
          _activeCourses = data['activeCourses']?.toString() ?? '—';
          _schedule = (data['schedule'] as List?)
                  ?.cast<Map<String, dynamic>>() ??
              [];
          _topCourses = (data['topCourses'] as List?)
                  ?.cast<Map<String, dynamic>>() ??
              [];
          _loading = false;
        });
      }
    } catch (_) {
      // API not yet ready — fall through showing '—' values
      final name = await _storage.read(key: 'fullName') ??
          await _storage.read(key: 'doctorName') ??
          'Instructor';
      if (mounted) setState(() { _instructorName = name; _loading = false; });
    }
  }

  void _showAnalytics(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Analytics Overview',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A3547))),
                const SizedBox(height: 4),
                const Text('Summary from your latest dashboard data',
                    style: TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 20),
                _analyticsRow(Icons.currency_rupee, 'Monthly Earnings',
                    _monthlyEarnings == '—' ? '—' : '₹$_monthlyEarnings'),
                const Divider(height: 24),
                _analyticsRow(Icons.people_outline, 'Total Students', _totalStudents),
                const Divider(height: 24),
                _analyticsRow(Icons.play_circle_outline, 'Active Courses', _activeCourses),
                const Divider(height: 24),
                _analyticsRow(Icons.event_note_outlined, 'Today\'s Sessions',
                    _schedule.length.toString()),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _analyticsRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF3FA5B1), size: 22),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 14, color: Color(0xFF0A3547)))),
        Text(value,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A3547))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(secondaryColor),
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _load,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  _buildStatsCards(),
                  _buildQuickActions(),
                  _buildTodaysSchedule(),
                  _buildTopPerformingCourses(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topCenter,
          end: AlignmentDirectional.bottomCenter,
          colors: [Color(secondaryColor), Color(0xff6BBBCD)],
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 32, color: Colors.grey),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good Morning, $_instructorName',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.32,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Here's what ahead today",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                        letterSpacing: -0.32,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Stack(
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      "assets/icons/yoga/dashboard/notification.svg",
                      width: 25,
                      height: 27,
                    ),
                    onPressed: () {},
                  ),
                  Positioned(
                    right: 14,
                    top: 14,
                    child: Container(
                      height: 8,
                      width: 8,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "This Month's Earnings",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        fontSize: 17,
                        color: Color(0xff424957),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _loading ? '...' : _monthlyEarnings,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 29,
                        letterSpacing: -0.32,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 45,
                width: 120,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      child: Container(
                        width: 45,
                        height: 45,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage(
                              'assets/images/yoga/dashboard/eg2.png',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 28,
                      child: Container(
                        width: 45,
                        height: 45,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage(
                              'assets/images/yoga/dashboard/eg1.jpg',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 57,
                      child: Container(
                        width: 46,
                        height: 45,
                        clipBehavior: Clip.antiAlias,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        padding: const EdgeInsets.all(10),
                        child: SvgPicture.asset(
                          'assets/icons/yoga/dashboard/user.svg',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Transform.translate(
      offset: const Offset(0, -60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: 'assets/icons/yoga/dashboard/total-students.svg',
                label: 'Total Students',
                value: _loading ? '...' : _totalStudents,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: _StatCard(
                icon: 'assets/icons/yoga/dashboard/active-courses.svg',
                label: 'Active Courses',
                value: _loading ? '...' : _activeCourses,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Transform.translate(
      offset: const Offset(0, -60),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
                color: Color(primaryColor),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ActionButton(
                  icon: 'assets/icons/yoga/dashboard/add-course.svg',
                  label: 'Add Course',
                  onTap: () => Navigator.of(context).pushNamed('courses'),
                ),
                _ActionButton(
                  icon: 'assets/icons/yoga/dashboard/go-live.svg',
                  label: 'Go Live',
                  onTap: () => Navigator.of(context).pushNamed('yoga_live_consultation'),
                ),
                _ActionButton(
                  icon: 'assets/icons/yoga/dashboard/analytics.svg',
                  label: 'Analytics',
                  onTap: () => _showAnalytics(context),
                ),
                _ActionButton(
                  icon: 'assets/icons/yoga/dashboard/students.svg',
                  label: 'Students',
                  onTap: () => Navigator.of(context).pushNamed('yoga_students'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysSchedule() {
    return Transform.translate(
      offset: const Offset(0, -60),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Today's Schedule",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(secondaryColor),
                    letterSpacing: -0.32,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'See All',
                    style: TextStyle(
                      color: Color(0xffFFBB39),
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_schedule.isEmpty)
              _buildScheduleCard(
                title: 'Morning Flow Yoga',
                time: 'Today, 07:30 AM',
                isLive: true,
              )
            else
              ..._schedule.map((s) => _buildScheduleCard(
                    title: s['title'] as String? ?? 'Session',
                    time: s['time'] as String? ?? '',
                    isLive: s['isLive'] as bool? ?? false,
                  )),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard({
    required String title,
    required String time,
    required bool isLive,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(radius: 24, backgroundColor: Colors.grey[300]),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    letterSpacing: -0.32,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.access_time, size: 20, color: Colors.grey[400]),
              const SizedBox(width: 8),
              Text(time, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              if (isLive) ...[
                const SizedBox(width: 20),
                SvgPicture.asset('assets/icons/yoga/dashboard/live-streaming.svg'),
                const SizedBox(width: 8),
                Text('Live Streaming',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed('yoga_live_consultation'),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(secondaryColor),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 5.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Start Live'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0x1a3FA5B1),
                    foregroundColor: const Color(secondaryColor),
                    padding: const EdgeInsets.symmetric(vertical: 5.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Reschedule'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0x1aFF2727),
                    foregroundColor: const Color(0xffFF2727),
                    padding: const EdgeInsets.symmetric(vertical: 5.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopPerformingCourses() {
    return Transform.translate(
      offset: const Offset(0, -60),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Top Performing Courses',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(secondaryColor),
                    letterSpacing: -0.32,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed('courses'),
                  child: const Text(
                    'See All',
                    style: TextStyle(
                      color: Color(0xffFFBB39),
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_topCourses.isEmpty)
              Row(
                children: [
                  Expanded(child: _buildCourseCard(title: 'Yoga for Lower Back Pain', lessons: 15, rating: 4.8)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildCourseCard(title: 'Yoga for Lower Back Pain', lessons: 15, rating: 4.8)),
                ],
              )
            else
              Row(
                children: _topCourses.take(2).map((c) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _buildCourseCard(
                        title: c['title'] as String? ?? 'Course',
                        lessons: c['lessons'] as int? ?? 0,
                        rating: (c['rating'] as num?)?.toDouble() ?? 0,
                        imageUrl: c['imageUrl'] as String?,
                        level: c['level'] as String? ?? 'Beginner',
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseCard({
    required String title,
    required int lessons,
    required double rating,
    String? imageUrl,
    String level = 'Beginner',
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                    image: imageUrl != null
                        ? DecorationImage(
                            image: NetworkImage(imageUrl), fit: BoxFit.cover)
                        : const DecorationImage(
                            image: AssetImage(
                                'assets/images/yoga/dashboard/course-image.png'),
                            fit: BoxFit.cover),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(8.5),
                  ),
                  child: Text(
                    level,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: Color(0xFF0AB41E),
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: Color(primaryColor),
                    letterSpacing: -0.32,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(height: 1, color: const Color(0xFFE0E0E0)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.play_circle_outline,
                        size: 16, color: Color(0xFF9E9E9E)),
                    const SizedBox(width: 4),
                    Text(
                      '$lessons Lessons',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: Color(0xFF939393),
                      ),
                    ),
                    const Spacer(),
                    SvgPicture.asset(
                      'assets/icons/yoga/dashboard/rating.svg',
                      width: 11,
                      height: 11,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                        color: Color(0xFF757575),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon, label, value;
  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(icon, width: 24, height: 24),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    letterSpacing: -0.32,
                    color: Color(0xff424957),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.32,
              color: Color(primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String icon, label;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: const BoxDecoration(
              color: Color(0xFFE0F2F1),
              shape: BoxShape.circle,
            ),
            child: Center(child: SvgPicture.asset(icon, width: 24, height: 24)),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              fontSize: 12,
              letterSpacing: -0.32,
              color: Color(primaryColor),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
