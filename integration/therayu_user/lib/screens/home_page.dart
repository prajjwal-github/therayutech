import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/screens/lab_reports_screen.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/blocs/home/home_bloc.dart';
import 'package:therayu_user/blocs/home/home_event.dart';
import 'package:therayu_user/blocs/home/home_state.dart';
import 'package:therayu_user/models/home_model.dart';
import 'package:therayu_user/providers/notifications_provider.dart';
import 'package:therayu_user/screens/documents_screen.dart';
import 'package:therayu_user/screens/assessment_screen.dart';
import 'package:therayu_user/screens/physio_ayurved_components/doctor_list_screen.dart'
    as finder;
import 'package:therayu_user/services/call_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// Whether the "Our Services" grid is expanded. Collapsed by default so the
/// home page stays short and the schedule is reachable without much scrolling.
final _servicesExpandedProvider = StateProvider<bool>((ref) => false);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _HomeView();
  }
}

class _HomeView extends ConsumerWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return RefreshIndicator(
            color: const Color(secondaryColor),
            onRefresh: () async {
              context.read<HomeBloc>().add(LoadHomeData());
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                _buildSliverHeader(context, state, ref),
                SliverToBoxAdapter(
                  child: state is HomeError
                      ? _buildErrorCard(context, "Couldn't load your home data. Please try again.")
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBookingCta(context),
                            _buildHealthStats(context, state),
                            const SizedBox(height: 24),
                            _buildSectionTitle(
                                AppLocalizations.of(context).homeOurServices),
                            const SizedBox(height: 8),
                            _buildServicesGrid(context, ref),
                            const SizedBox(height: 24),
                            _buildSectionTitle(AppLocalizations.of(context)
                                .homeUpcomingAppointments),
                            const SizedBox(height: 12),
                            _buildUpcomingSection(context, state),
                            const SizedBox(height: 32),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─── Sliver App Bar / Header ──────────────────────────────────────────────

  Widget _buildSliverHeader(BuildContext context, HomeState state, WidgetRef ref) {
    final userName = state is HomeLoaded ? state.homeData.userName : null;
    final photoUrl =
        state is HomeLoaded ? state.homeData.profilePictureUrl : null;
    final firstName = userName != null && userName.isNotEmpty
        ? userName.split(' ').first
        : null;

    return SliverAppBar(
      // Equal expanded/collapsed height => the header never collapses or
      // fades, so the greeting + avatar + bell stay fully visible and pinned
      // while the page scrolls.
      expandedHeight: 110,
      collapsedHeight: 110,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(primaryColor),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A3547), Color(0xFF0D4A62)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(secondaryColor).withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                right: 30,
                bottom: -10,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(secondaryColor).withValues(alpha: 0.06),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(secondaryColor).withValues(alpha: 0.5),
                            width: 2,
                          ),
                        ),
                        // Real profile photo (presigned); falls back to the
                        // placeholder asset only when there's none.
                        child: CircleAvatar(
                          radius: 20,
                          backgroundImage: (photoUrl != null &&
                                  photoUrl.isNotEmpty)
                              ? NetworkImage(photoUrl) as ImageProvider
                              : const AssetImage('assets/images/profile.png'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              firstName != null
                                  ? 'Hello, $firstName 👋'
                                  : 'Hello there 👋',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFamily: 'PoppinsRegular',
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'How are you feeling today?',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white60,
                                fontFamily: 'PoppinsRegular',
                              ),
                            ),
                          ],
                        ),
                      ),
                      _notificationBell(context, ref),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notificationBell(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, 'notifications'),
      child: Stack(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          if (unread > 0)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                width: unread > 9 ? 16 : 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: Color(activeColor),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  unread > 9 ? '9+' : '$unread',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Book Appointment CTA ─────────────────────────────────────────────────

  /// Opens the searchable doctor list directly (shows recently-viewed doctors
  /// and a live search), so booking is one tap from Home.
  void _openFindDoctor(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => const finder.DoctorListScreen()),
    );
  }

  Widget _buildBookingCta(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: GestureDetector(
        onTap: () => _openFindDoctor(context),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(primaryColor), Color(0xFF0D4A62)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(primaryColor).withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Book an Appointment',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'PoppinsRegular',
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Search & consult a specialist',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: 'PoppinsRegular',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: const Color(secondaryColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Search-bar styled affordance (taps into the same flow).
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, size: 18, color: Colors.grey.shade500),
                    const SizedBox(width: 8),
                    Text(
                      'Search doctors by name or specialty',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                        fontFamily: 'PoppinsRegular',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Health Stats ─────────────────────────────────────────────────────────

  Widget _buildHealthStats(BuildContext context, HomeState state) {
    final progress = state is HomeLoaded ? state.homeData.progress : null;
    final isLoading = state is HomeLoading;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(secondaryColor), Color(0xFF2B8E9A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(secondaryColor).withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: isLoading
          ? _statsSkeleton()
          : progress == null
              ? _wellnessBanner(context)
              : Row(
                  children: [
                    _statItem(
                      icon: Icons.healing_rounded,
                      value: progress.painLevel != null
                          ? '${progress.painLevel!.toStringAsFixed(1)}/10'
                          : '—',
                      label: 'Pain Level',
                      iconColor: const Color(0xFFFF6B6B),
                    ),
                    _verticalDivider(),
                    _statItem(
                      icon: Icons.directions_walk_rounded,
                      value: progress.mobility ?? '—',
                      label: 'Mobility',
                      iconColor: const Color(activeColor),
                    ),
                    _verticalDivider(),
                    _statItem(
                      icon: Icons.self_improvement_rounded,
                      value: progress.completedCourses != null &&
                              progress.totalCourses != null
                          ? '${progress.completedCourses}/${progress.totalCourses}'
                          : '—',
                      label: 'Yoga',
                      iconColor: const Color(0xFF98E2C6),
                    ),
                  ],
                ),
    );
  }

  Widget _statItem({
    required IconData icon,
    required String value,
    required String label,
    required Color iconColor,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFamily: 'PoppinsRegular',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontFamily: 'PoppinsRegular',
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 56, color: Colors.white24);
  }

  Widget _statsSkeleton() {
    return Row(
      children: List.generate(
        3,
        (_) => Expanded(
          child: Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 8),
              Container(height: 14, width: 48, color: Colors.white24),
              const SizedBox(height: 4),
              Container(height: 10, width: 36, color: Colors.white24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wellnessBanner(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.tips_and_updates_rounded,
            color: Color(activeColor), size: 28),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Start your wellness journey',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'PoppinsRegular',
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Book your first session to track progress',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontFamily: 'PoppinsRegular',
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => _openFindDoctor(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Book',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFamily: 'PoppinsRegular',
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Section Title ─────────────────────────────────────────────────────────

  Widget _buildSectionTitle(String title, {String? actionLabel, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(primaryColor),
              fontFamily: 'PoppinsRegular',
            ),
          ),
          const Spacer(),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(secondaryColor),
                  fontFamily: 'PoppinsRegular',
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Services Grid ─────────────────────────────────────────────────────────

  Widget _buildServicesGrid(BuildContext context, WidgetRef ref) {
    void switchTab(int index) =>
        ref.read(selectedTabProvider.notifier).state = index;

    final t = AppLocalizations.of(context);
    final services = [
      _ServiceItem(
        label: t.servicePhysiotherapy,
        // Shubham's physio icon. Falls back to this Material glyph if the
        // asset file is missing.
        icon: Icons.accessibility_new,
        asset: 'assets/icons/service_icons/physiotherapy.svg',
        color: const Color(0xFF4FC3F7),
        bgColor: const Color(0xFFE3F5FF),
        onTap: () => switchTab(3),
      ),
      _ServiceItem(
        label: t.serviceYoga,
        icon: Icons.self_improvement,
        color: const Color(0xFF66BB6A),
        bgColor: const Color(0xFFE8F5E9),
        comingSoon: true,
        onTap: () => showModalBottomSheet(
          context: context,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.self_improvement, color: Color(0xFF66BB6A), size: 30),
                ),
                const SizedBox(height: 16),
                Text(
                  t.comingSoon,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF0A3547)),
                ),
                const SizedBox(height: 8),
                Text(
                  t.comingSoonYogaBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      // Patient's own lab reports — upload with a description and view them.
      // Distinct from doctor↔patient document sharing.
      _ServiceItem(
        label: t.serviceLabReports,
        icon: Icons.biotech,
        asset: 'assets/icons/service_icons/lab.svg',
        color: const Color(0xFFAB47BC),
        bgColor: const Color(0xFFF3E5F5),
        onTap: () => Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(builder: (_) => const LabReportsScreen()),
        ),
      ),
      _ServiceItem(
        label: t.serviceLabTests,
        icon: Icons.science_outlined,
        color: const Color(0xFF7E57C2),
        bgColor: const Color(0xFFEDE7F6),
        comingSoon: true,
        onTap: () => showModalBottomSheet(
          context: context,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3E5F5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.biotech, color: Color(0xFFAB47BC), size: 30),
                ),
                const SizedBox(height: 16),
                Text(
                  t.comingSoon,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF0A3547)),
                ),
                const SizedBox(height: 8),
                Text(
                  t.comingSoonLabBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      _ServiceItem(
        label: t.serviceAyurvedic,
        icon: Icons.eco,
        asset: 'assets/icons/service_icons/ayurvedic.svg',
        color: const Color(0xFFF57C00),
        bgColor: const Color(0xFFFFF3E0),
        onTap: () => switchTab(3),
      ),
      _ServiceItem(
        label: t.serviceExercise,
        icon: Icons.fitness_center,
        color: const Color(secondaryColor),
        bgColor: const Color(0xFFE0F7FA),
        onTap: () => Navigator.pushNamed(context, 'exercise_library'),
      ),
      _ServiceItem(
        label: t.serviceMedicine,
        icon: Icons.medication,
        color: const Color(0xFFEF5350),
        bgColor: const Color(0xFFFFEBEE),
        onTap: () => Navigator.pushNamed(context, 'pill_remainder'),
      ),
      _ServiceItem(
        label: t.serviceAssessments,
        icon: Icons.assignment_outlined,
        color: const Color(0xFF3F51B5),
        bgColor: const Color(0xFFE8EAF6),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AssessmentScreen()),
        ),
      ),
      // "Documents" = files shared between patient and doctor. This used to be
      // mislabelled "Lab Reports", which duplicated the real Lab Reports card.
      _ServiceItem(
        label: t.serviceDocuments,
        icon: Icons.folder_shared_outlined,
        color: const Color(0xFF00897B),
        bgColor: const Color(0xFFE0F2F1),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DocumentsScreen()),
        ),
      ),
    ];

    // Live/working features first, 'Coming Soon' ones at the end (CR #7).
    final orderedServices = [
      ...services.where((s) => !s.comingSoon),
      ...services.where((s) => s.comingSoon),
    ];

    // Collapsed by default: show only the first row (3) so the home page stays
    // short and the schedule below is reachable without much scrolling. Tapping
    // "More" reveals the rest.
    final expanded = ref.watch(_servicesExpandedProvider);
    final collapsible = orderedServices.length > 3;
    final visible = (!expanded && collapsible)
        ? orderedServices.take(3).toList()
        : orderedServices;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.25,
            children: visible.map((s) => _serviceCard(s)).toList(),
          ),
          if (collapsible)
            GestureDetector(
              onTap: () => ref.read(_servicesExpandedProvider.notifier).state =
                  !expanded,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      expanded
                          ? 'Show less'
                          : 'More (${orderedServices.length - 3})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(secondaryColor),
                        fontFamily: 'PoppinsRegular',
                      ),
                    ),
                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: const Color(secondaryColor),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _serviceCard(_ServiceItem item) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: item.bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: item.asset == null
                      ? Icon(item.icon, color: item.color, size: 22)
                      : item.asset!.endsWith('.svg')
                          // Vector design assets (physiotherapy / ayurveda),
                          // tinted to the card's accent colour.
                          ? SvgPicture.asset(
                              item.asset!,
                              width: 22,
                              height: 22,
                              colorFilter: ColorFilter.mode(
                                  item.color, BlendMode.srcIn),
                              placeholderBuilder: (_) =>
                                  Icon(item.icon, color: item.color, size: 22),
                            )
                          : Image.asset(
                              item.asset!,
                              width: 22,
                              height: 22,
                              // Fall back to the Material icon if missing.
                              errorBuilder: (_, _, _) =>
                                  Icon(item.icon, color: item.color, size: 22),
                            ),
                ),
                if (item.comingSoon)
                  Positioned(
                    top: -6,
                    right: -10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF57C00),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Soon',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFamily: 'PoppinsRegular',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              item.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Color(primaryColor),
                fontFamily: 'PoppinsRegular',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Upcoming Appointments ────────────────────────────────────────────────

  Widget _buildUpcomingSection(BuildContext context, HomeState state) {
    final all =
        state is HomeLoaded ? state.homeData.upcomingAppointments : null;
    final isLoading = state is HomeLoading;

    // Drop appointments whose time has passed (start + 1h consultation grace)
    // so "upcoming" stays current — past ones move to the Schedule History tab.
    final now = DateTime.now();
    final appointments = all
        ?.where((a) =>
            a.appointmentDate == null ||
            !a.appointmentDate!.add(const Duration(hours: 1)).isBefore(now))
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: isLoading
          ? _appointmentSkeleton()
          : (appointments == null || appointments.isEmpty)
              ? _emptyStateCard(
                  icon: Icons.calendar_today_outlined,
                  message: 'No upcoming appointments',
                  subtitle: 'Book a session with a doctor or instructor',
                )
              : Column(
                  children: appointments
                      .take(5)
                      .map((a) => _appointmentCard(context, a))
                      .toList(),
                ),
    );
  }

  void _showAppointmentDetail(BuildContext context, HomeAppointment appt) {
    final dateStr = appt.appointmentDate != null
        ? DateFormat('EEE, dd MMM yyyy • hh:mm a').format(appt.appointmentDate!)
        : 'Date not available';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      appt.title.isNotEmpty ? appt.title : appt.providerName,
                      style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700,
                        color: Color(primaryColor), fontFamily: 'PoppinsRegular',
                      ),
                    ),
                  ),
                  _statusChip(appt.status),
                ],
              ),
              if (appt.providerName.isNotEmpty && appt.title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(appt.providerName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: Colors.grey, fontFamily: 'PoppinsRegular')),
                ),
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 12),
              _detailRow(Icons.calendar_today_rounded, 'Date & Time', dateStr),
              const SizedBox(height: 10),
              _detailRow(Icons.video_call_rounded, 'Mode',
                  appt.mode.isEmpty ? 'Online' : _capitalize(appt.mode)),
              if (appt.appointmentId != null) ...[
                const SizedBox(height: 14),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (_) => DocumentsScreen(
                          appointmentId: appt.appointmentId,
                          title: 'Appointment Documents',
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.folder_shared_outlined,
                          size: 18, color: Color(secondaryColor)),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('View / share documents',
                            style: TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 13,
                                color: Color(secondaryColor),
                                fontWeight: FontWeight.w600)),
                      ),
                      const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Builder(builder: (context) {
              // Video call only for online consultations; in-person/offline
              // visits get Chat only (no call).
              final m = appt.mode.toUpperCase();
              final bool isOnline =
                  appt.mode.isEmpty || m.contains('ONLINE') || m.contains('VIDEO');
              return Row(
                children: [
                  if (appt.appointmentId != null) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context, rootNavigator: true).pushNamed('chat', arguments: {
                            'appointmentId': appt.appointmentId!,
                            'doctorName': appt.providerName,
                          });
                        },
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                        label: const Text('Chat'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(secondaryColor),
                          side: const BorderSide(color: Color(secondaryColor)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    if (isOnline) const SizedBox(width: 12),
                  ],
                  if (isOnline)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: appt.appointmentId != null
                          ? () async {
                              final nav = Navigator.of(context, rootNavigator: true);
                              final messenger = ScaffoldMessenger.of(context);
                              Navigator.of(context).pop();
                              try {
                                final callInfo = await CallService.getCallInfo(appt.appointmentId!);
                                nav.pushNamed('video_call', arguments: {
                                  'meetingId': callInfo.meetingId,
                                  'wsUrl': callInfo.wsUrl,
                                  'doctorName': appt.providerName,
                                });
                              } catch (_) {
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Call has not been started by the doctor yet')),
                                );
                              }
                            }
                          : null,
                      icon: const Icon(Icons.video_call_rounded, size: 18),
                      label: const Text('Join Call'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(secondaryColor),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey[200],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: const Color(secondaryColor)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'PoppinsRegular')),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(primaryColor), fontFamily: 'PoppinsRegular')),
          ],
        ),
      ],
    );
  }

  Widget _appointmentCard(BuildContext context, HomeAppointment appt) {
    final dateStr = appt.appointmentDate != null
        ? DateFormat('EEE, dd MMM • hh:mm a').format(appt.appointmentDate!)
        : '';

    final roleUpper = appt.role.toUpperCase();
    final IconData roleIcon = roleUpper == 'YOGA'
        ? Icons.self_improvement_rounded
        : roleUpper == 'LAB'
            ? Icons.science_outlined
            : Icons.medical_services_rounded;

    final Color roleColor = roleUpper == 'YOGA'
        ? const Color(0xFF66BB6A)
        : roleUpper == 'LAB'
            ? const Color(0xFFAB47BC)
            : const Color(secondaryColor);

    return GestureDetector(
      onTap: () => _showAppointmentDetail(context, appt),
      child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: roleColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(roleIcon, color: roleColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appt.title.isNotEmpty ? appt.title : appt.providerName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(primaryColor),
                    fontFamily: 'PoppinsRegular',
                  ),
                ),
                if (appt.providerName.isNotEmpty && appt.title.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      appt.providerName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontFamily: 'PoppinsRegular',
                      ),
                    ),
                  ),
                if (dateStr.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          dateStr,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontFamily: 'PoppinsRegular',
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _modeTag(appt.mode),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _statusChip(appt.status),
        ],
      ),
    ),
    );
  }

  /// Online vs In-person tag — online consultations get a video call;
  /// in-person/offline visits don't.
  Widget _modeTag(String mode) {
    final m = mode.toUpperCase();
    final bool isOnline = m.contains('ONLINE') || m.contains('VIDEO');
    final color = isOnline ? const Color(0xFF3FA5B1) : const Color(0xFF7E57C2);
    final label = isOnline ? 'Online' : 'In-person';
    final icon = isOnline
        ? Icons.videocam_rounded
        : Icons.person_pin_circle_rounded;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    Color bg;
    Color fg;
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
        bg = const Color(0xFFE6F4EA);
        fg = const Color(0xFF2E7D32);
        break;
      case 'COMPLETED':
        bg = const Color(0xFFE4F3F5);
        fg = const Color(0xFF2A7D88);
        break;
      case 'PENDING':
      case 'SCHEDULED':
      case 'RESCHEDULE':
      case 'RESCHEDULED':
        bg = const Color(0xFFFFF4E0);
        fg = const Color(0xFF9A6100);
        break;
      case 'CANCELLED':
      case 'REJECTED':
        bg = const Color(0xFFFFE5E5);
        fg = const Color(0xFFB71C1C);
        break;
      default:
        bg = const Color(0xFFE9EEF2);
        fg = const Color(0xFF455A64);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.isEmpty ? 'Scheduled' : _capitalize(status),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
          fontFamily: 'PoppinsRegular',
        ),
      ),
    );
  }

  Widget _appointmentSkeleton() {
    return Column(
      children: List.generate(
        2,
        (_) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 76,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  // ─── Error State ──────────────────────────────────────────────────────────

  Widget _buildErrorCard(BuildContext context, String message) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.wifi_off_rounded,
                color: Color(0xFFEF5350), size: 28),
          ),
          const SizedBox(height: 16),
          const Text(
            'Could not load data',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(primaryColor),
              fontFamily: 'PoppinsRegular',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontFamily: 'PoppinsRegular',
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => context.read<HomeBloc>().add(LoadHomeData()),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(secondaryColor),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontFamily: 'PoppinsRegular',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────────────────

  Widget _emptyStateCard({
    required IconData icon,
    required String message,
    String? subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(secondaryColor).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: const Color(secondaryColor), size: 26),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(primaryColor),
              fontFamily: 'PoppinsRegular',
            ),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontFamily: 'PoppinsRegular',
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }
}

class _ServiceItem {
  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;
  final bool comingSoon;

  /// Optional PNG/SVG asset for the glyph (e.g. Shubham's physio/ayurveda
  /// icons). When null the Material [icon] is used instead.
  final String? asset;

  const _ServiceItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
    this.comingSoon = false,
    this.asset,
  });
}
