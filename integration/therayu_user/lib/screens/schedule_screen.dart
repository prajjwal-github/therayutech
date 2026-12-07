import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/blocs/schedule/schedule_bloc.dart';
import 'package:therayu_user/blocs/schedule/schedule_event.dart';
import 'package:therayu_user/blocs/schedule/schedule_state.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/schedule_model.dart';
import 'package:therayu_user/utils/enums.dart';
import 'package:therayu_user/screens/schedule_screen_components/all_schedule_screen.dart';
import 'package:therayu_user/screens/schedule_screen_components/doctor_schedule_screen.dart';
import 'package:therayu_user/screens/schedule_screen_components/lab_and_scans_schedule_screen.dart';
import 'package:therayu_user/screens/schedule_screen_components/yoga_schedule_screen.dart';
import 'package:therayu_user/utils/colors.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;

  // Auto-update: poll for status changes while the screen is open, and refresh
  // the moment the app is brought back to the foreground.
  Timer? _autoRefreshTimer;
  static const _autoRefreshInterval = Duration(seconds: 45);

  /// When set, the schedule is filtered to appointments on this date (via the
  /// calendar picker). Null = show all upcoming.
  DateTime? _selectedDate;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.light(primary: Color(secondaryColor)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    // Refresh statuses as soon as the screen opens, then silently on a timer.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<ScheduleBloc>();
      bloc.add(bloc.state is ScheduleLoaded ? RefreshSchedule() : LoadSchedule());
    });
    _autoRefreshTimer = Timer.periodic(_autoRefreshInterval, (_) {
      if (mounted) context.read<ScheduleBloc>().add(RefreshSchedule());
    });

    _tabController = TabController(length: 5, vsync: this);

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;

      final bloc = context.read<ScheduleBloc>();

      switch (_tabController.index) {
        case 0:
          bloc.add(FilterScheduleByCategory(category: null));
          break;
        case 1:
          bloc.add(
            FilterScheduleByCategory(category: AppointmentCategory.yoga),
          );
          break;
        case 2:
          bloc.add(
            FilterScheduleByCategory(category: AppointmentCategory.labScan),
          );
          break;
        case 3:
          bloc.add(
            FilterScheduleByCategory(category: AppointmentCategory.doctor),
          );
          break;
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back to the app is the most likely moment a status changed while
    // the user was away — refresh immediately (silently).
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<ScheduleBloc>().add(RefreshSchedule());
    }
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScheduleBloc, ScheduleState>(
      builder: (context, state) {
        final t = AppLocalizations.of(context);
        final bool isLoading = state is ScheduleLoading;
        final List<ScheduleModel>? schedules = state is ScheduleLoaded
            ? state.filteredSchedules
            : null;

        // Split into upcoming vs history. An appointment auto-moves to History
        // once its time has passed — it stays in the active tabs up to and
        // THROUGH its slot (start + a 1-hour consultation grace, so an ongoing
        // call isn't archived), then drops to History. Cancelled/rejected
        // always live in History.
        final now = DateTime.now();
        const consultationGrace = Duration(hours: 1);
        bool isHistory(ScheduleModel s) =>
            s.scheduledAt.add(consultationGrace).isBefore(now) ||
            s.status == AppointmentStatus.cancelled ||
            s.status == AppointmentStatus.rejected;
        List<ScheduleModel>? upcoming =
            schedules?.where((s) => !isHistory(s)).toList();
        List<ScheduleModel>? pastSchedules =
            schedules?.where(isHistory).toList();
        // Calendar filter: when a date is picked, restrict both lists to it.
        if (_selectedDate != null) {
          upcoming = upcoming
              ?.where((s) => _sameDay(s.scheduledAt, _selectedDate!))
              .toList();
          pastSchedules = pastSchedules
              ?.where((s) => _sameDay(s.scheduledAt, _selectedDate!))
              .toList();
        }
        if (state is ScheduleError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_month_outlined,
                      size: 52, color: Color(0xFFCFD8DC)),
                  const SizedBox(height: 16),
                  Text(
                    t.scheduleLoadError,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(primaryColor),
                      fontFamily: 'PoppinsRegular',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t.scheduleConnectionRetry,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      fontFamily: 'PoppinsRegular',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<ScheduleBloc>().add(LoadSchedule()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(secondaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      t.actionTryAgain,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'PoppinsRegular',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return DefaultTabController(
          length: 5,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                t.navSchedule,
                style: const TextStyle(
                  fontFamily: "PoppinsRegular",
                  color: Color(primaryColor),
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: -0.32,
                ),
              ),
              elevation: 0,
              backgroundColor: Colors.white,
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDateSection(),
                _buildTabBar(context),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      AllScheduleScreen(
                        schedules: upcoming,
                        isLoading: isLoading,
                      ),
                      YogaScheduleScreen(
                        schedules: upcoming,
                        isLoading: isLoading,
                      ),
                      LabAndScansScheduleScreen(
                        schedules: upcoming,
                        isLoading: isLoading,
                      ),
                      DoctorScheduleScreen(
                        schedules: upcoming,
                        isLoading: isLoading,
                      ),
                      // History: past / cancelled appointments, read-only.
                      AllScheduleScreen(
                        schedules: pastSchedules,
                        isLoading: isLoading,
                        readOnly: true,
                        emptyTitle: t.scheduleNoPast,
                        emptySubtitle: t.scheduleNoPastBody,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDateSection() {
    final t = AppLocalizations.of(context);
    final now = DateTime.now();
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F3D3E), Color(0xFF3FA5B1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE').format(now),
                  style: const TextStyle(
                    fontFamily: "PoppinsRegular",
                    color: Colors.white70,
                    fontWeight: FontWeight.w400,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('d MMMM yyyy').format(now),
                  style: const TextStyle(
                    fontFamily: "PoppinsRegular",
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                if (_selectedDate == null)
                  GestureDetector(
                    onTap: _pickDate,
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month,
                            color: Colors.white70, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          t.schedulePickDate,
                          style: const TextStyle(
                            fontFamily: "PoppinsRegular",
                            color: Colors.white60,
                            fontWeight: FontWeight.w400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  GestureDetector(
                    onTap: () => setState(() => _selectedDate = null),
                    child: Row(
                      children: [
                        Text(
                          "${t.scheduleShowingPrefix} ${DateFormat('d MMM').format(_selectedDate!)}",
                          style: const TextStyle(
                            fontFamily: "PoppinsRegular",
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(40),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "${t.scheduleClear} ✕",
                            style: const TextStyle(
                              fontFamily: "PoppinsRegular",
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(30),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('d').format(_selectedDate ?? now),
                    style: const TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      height: 1,
                    ),
                  ),
                  Text(
                    DateFormat('MMM').format(_selectedDate ?? now).toUpperCase(),
                    style: const TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final t = AppLocalizations.of(context);
    final labels = [t.tabAll, t.navYoga, t.tabLabScans, t.tabDoctor, t.tabHistory];
    const icons = [
      Icons.view_list_rounded,
      Icons.self_improvement_rounded,
      Icons.biotech_rounded,
      Icons.medical_services_rounded,
      Icons.history_rounded,
    ];

    return AnimatedBuilder(
      animation: _tabController,
      builder: (context, _) {
        return Container(
          height: 50,
          margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F4F8),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: List.generate(labels.length, (i) {
              final selected = _tabController.index == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => _tabController.animateTo(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      color: selected ? const Color(secondaryColor) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: const Color(secondaryColor).withAlpha(60),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icons[i],
                          size: 15,
                          color: selected ? Colors.white : const Color(0xFF9EAAB8),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          labels[i],
                          style: TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 10,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? Colors.white : const Color(0xFF9EAAB8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
