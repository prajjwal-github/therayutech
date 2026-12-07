import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:therayu_doctor/doctor_app/components/cards/appointment_card.dart';
import 'package:therayu_doctor/doctor_app/components/date_selector.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';
import 'package:therayu_doctor/doctor_app/blocs/appointments/appointment_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/appointments/appointment_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/appointments/appointment_states.dart';
import 'package:therayu_doctor/utils/colors.dart';

class UpcomingAppointments extends StatefulWidget {
  const UpcomingAppointments({super.key});

  @override
  State<UpcomingAppointments> createState() => _UpcomingAppointmentsState();
}

class _UpcomingAppointmentsState extends State<UpcomingAppointments>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  int selectedDateIndex = 0;
  late TabController _tabController;
  TextEditingController searchController = TextEditingController();
  late AppointmentBloc _appointmentBloc; // Add this line

  // Auto-update: silently poll for status changes while open and refresh on
  // app resume, so a patient cancel/reschedule shows without a manual reload.
  Timer? _autoRefreshTimer;
  static const _autoRefreshInterval = Duration(seconds: 45);

  List<DateSlot> availableDates = [];

  /// When set from the calendar, the Upcoming tab is filtered to this date.
  /// Null = show all upcoming (today onward), grouped by date.
  DateTime? _calendarDate;

  Future<void> _pickCalendarDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _calendarDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.light(primary: Color(secondaryColor)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _calendarDate = picked);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appointmentBloc = AppointmentBloc(); // Initialize the bloc here
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _onTabChanged();
      }
    });
    _generateDateSlots();
    searchController.addListener(_onSearchChanged);

    // Load appointments when screen initializes
    _appointmentBloc.add(
      LoadAppointments(selectedDate: availableDates[selectedDateIndex].date),
    );
    _autoRefreshTimer = Timer.periodic(_autoRefreshInterval, (_) {
      if (mounted) _appointmentBloc.add(RefreshAppointments());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _appointmentBloc.add(RefreshAppointments());
    }
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    searchController.dispose();
    _appointmentBloc.close(); // Don't forget to close the bloc
    super.dispose();
  }

  void _generateDateSlots() {
    availableDates = AppointmentHelper.generateDateSlots();
  }

  void _onTabChanged() {
    // Tabs 0-2 map to a status; tab 3 is the "History" (all past days, all
    // statuses) view which renders from allAppointments, so it needs no filter.
    if (_tabController.index < AppointmentStatus.values.length) {
      _appointmentBloc.add(
        ChangeStatusFilter(
            status: AppointmentStatus.values[_tabController.index]),
      );
    }
  }

  void _onSearchChanged() {
    _appointmentBloc.add(SearchAppointments(query: searchController.text));
  }

  String _statusLabel(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.upcoming:
        return 'upcoming';
      case AppointmentStatus.completed:
        return 'completed';
      case AppointmentStatus.missed:
        return 'missed';
    }
  }

  void _onDateSelected(int index) {
    setState(() {
      selectedDateIndex = index;
    });

    _appointmentBloc.add(
      ChangeDateFilter(selectedDate: availableDates[index].date),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppointmentBloc>.value(
      value: _appointmentBloc, // Provide the existing bloc instance
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Color(0xFFFFFFFF),
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: Color(0xFFebebeb),
          appBar: _buildAppBar(),
          body: Column(
            children: [
              Divider(height: 1, thickness: 1, color: Color(0xFFD8D8D8)),
              DateSelector(
                availableDates: availableDates,
                selectedIndex: selectedDateIndex,
                onDateSelected: _onDateSelected,
              ),
              _buildSearchBar(),
              _buildTabBar(),
              _buildContent(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFFFFFFF),
      elevation: 0,
      title: Text(
        "Upcoming Appointments",
        style: TextStyle(
          fontFamily: 'Poppins',
          color: Color(primaryColor),
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          tooltip: _calendarDate == null ? 'Pick a date' : 'Change date',
          icon: Icon(Icons.calendar_month,
              color: _calendarDate == null
                  ? const Color(primaryColor)
                  : const Color(secondaryColor)),
          onPressed: _pickCalendarDate,
        ),
        if (_calendarDate != null)
          IconButton(
            tooltip: 'Clear date filter',
            icon: const Icon(Icons.close, color: Color(primaryColor)),
            onPressed: () => setState(() => _calendarDate = null),
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: const Color(0xFFFFFFFF),
      padding: EdgeInsets.fromLTRB(20, 15, 24, 15),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Color(0xFFD0D0D0), width: 1),
        ),
        child: TextField(
          controller: searchController,
          decoration: InputDecoration(
            hintText: 'Search patients',
            hintStyle: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              color: Color(0xFF686767),
              fontSize: 16,
            ),
            prefixIcon: Icon(
              Icons.search,
              color: Color(secondaryColor),
              size: 26,
            ),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        indicatorColor: Color(secondaryColor),
        indicatorWeight: 2,
        labelColor: Color(primaryColor),
        unselectedLabelColor: Color(0xFF939393),
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          fontSize: 14,
          letterSpacing: -0.32,
        ),
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        tabs: [
          Tab(text: "Upcoming"),
          Tab(text: "Completed"),
          Tab(text: "Missed"),
          Tab(text: "History"),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: BlocBuilder<AppointmentBloc, AppointmentState>(
        builder: (context, state) {
          if (state is AppointmentLoading) {
            return Center(child: CircularProgressIndicator());
          } else if (state is AppointmentError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Color(0xFF9E9E9E)),
                  SizedBox(height: 16),
                  const Text(
                    "Couldn't load appointments. Please try again.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF9E9E9E),
                      fontFamily: 'Poppins',
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _appointmentBloc.add(
                        LoadAppointments(
                          selectedDate: availableDates[selectedDateIndex].date,
                        ),
                      );
                    },
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (state is AppointmentLoaded) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildUpcomingDatewise(state),
                _buildAppointmentsList(state, AppointmentStatus.completed),
                _buildAppointmentsList(state, AppointmentStatus.missed),
                _buildHistoryList(state),
              ],
            );
          }

          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildAppointmentsList(
    AppointmentLoaded state,
    AppointmentStatus status,
  ) {
    final appointments = state.filteredAppointments
        .where((appointment) => appointment.status == status)
        .toList();

    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 64,
              color: Color(0xFF9E9E9E),
            ),
            SizedBox(height: 16),
            Text(
              'No ${_statusLabel(status)} appointments',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF9E9E9E),
                fontFamily: 'Poppins',
              ),
            ),
            if (state.searchQuery.isNotEmpty) ...[
              SizedBox(height: 8),
              Text(
                'for "${state.searchQuery}"',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF9E9E9E),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(left: 19, right: 23, top: 12),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        return AppointmentCard(appointment: appointments[index]);
      },
    );
  }

  /// Upcoming tab: every upcoming appointment (today onward) across all dates,
  /// grouped by day with a date header above each group. A calendar date, when
  /// picked, narrows this to that single day.
  Widget _buildUpcomingDatewise(AppointmentLoaded state) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final q = state.searchQuery.toLowerCase().trim();

    var upcoming = state.allAppointments
        .where((a) => a.status == AppointmentStatus.upcoming)
        .where((a) => !a.appointmentDateTime.isBefore(todayStart))
        .where((a) =>
            q.isEmpty ||
            a.patientName.toLowerCase().contains(q) ||
            a.complaint.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => a.appointmentDateTime.compareTo(b.appointmentDateTime));

    if (_calendarDate != null) {
      upcoming = upcoming
          .where((a) => _sameDay(a.appointmentDateTime, _calendarDate!))
          .toList();
    }

    if (upcoming.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 64, color: Color(0xFF9E9E9E)),
            const SizedBox(height: 16),
            Text(
              _calendarDate != null
                  ? 'No appointments on ${DateFormat('d MMM yyyy').format(_calendarDate!)}'
                  : 'No upcoming appointments',
              style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF9E9E9E),
                  fontFamily: 'Poppins'),
            ),
          ],
        ),
      );
    }

    // Build a flat list of [date header, cards…] grouped by day.
    final children = <Widget>[];
    DateTime? lastDay;
    for (final a in upcoming) {
      final d = a.appointmentDateTime;
      final day = DateTime(d.year, d.month, d.day);
      if (lastDay == null || !_sameDay(day, lastDay)) {
        lastDay = day;
        String label;
        if (_sameDay(day, todayStart)) {
          label = 'Today';
        } else if (_sameDay(day, todayStart.add(const Duration(days: 1)))) {
          label = 'Tomorrow';
        } else {
          label = DateFormat('EEEE, d MMM yyyy').format(day);
        }
        children.add(Padding(
          padding: EdgeInsets.only(top: children.isEmpty ? 4 : 18, bottom: 8),
          child: Row(
            children: [
              const Icon(Icons.event, size: 16, color: Color(secondaryColor)),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(primaryColor)),
              ),
            ],
          ),
        ));
      }
      children.add(AppointmentCard(appointment: a));
    }

    return ListView(
      padding: const EdgeInsets.only(left: 19, right: 23, top: 12, bottom: 20),
      children: children,
    );
  }

  /// History: every past appointment across all days and all statuses
  /// (completed / missed / cancelled), newest first. Renders from the full
  /// fetched list so it isn't scoped to the picked date or a single status.
  Widget _buildHistoryList(AppointmentLoaded state) {
    final now = DateTime.now();
    final q = state.searchQuery.toLowerCase().trim();
    final history = state.allAppointments
        .where((a) =>
            a.status == AppointmentStatus.completed ||
            a.status == AppointmentStatus.missed ||
            a.appointmentDateTime.isBefore(now))
        .where((a) =>
            q.isEmpty ||
            a.patientName.toLowerCase().contains(q) ||
            a.complaint.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) =>
          b.appointmentDateTime.compareTo(a.appointmentDateTime));

    if (history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Color(0xFF9E9E9E)),
            SizedBox(height: 16),
            Text(
              q.isEmpty ? 'No past appointments' : 'No results for "$q"',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF9E9E9E),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(left: 19, right: 23, top: 12),
      itemCount: history.length,
      itemBuilder: (context, index) {
        return AppointmentCard(appointment: history[index]);
      },
    );
  }
}
