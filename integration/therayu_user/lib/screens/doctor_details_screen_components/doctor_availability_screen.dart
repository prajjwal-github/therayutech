import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/blocs/doctor/doctor_bloc.dart';
import 'package:therayu_user/components/state_views.dart';
import 'package:therayu_user/blocs/doctor/doctor_event.dart';
import 'package:therayu_user/blocs/doctor/doctor_state.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/responses/doctor_availability_model.dart';
import 'package:therayu_user/screens/doctor_details_screen_components/doctor_payment_screen.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/enums.dart';

class DoctorAvailabilityScreen extends StatefulWidget {
  final int doctorId;
  final String doctorName;
  final bool isLoading;
  final double? doctorFee;
  final double? onlineFee;
  final double? offlineFee;

  const DoctorAvailabilityScreen({
    super.key,
    required this.doctorId,
    this.doctorName = '',
    this.isLoading = false,
    this.doctorFee,
    this.onlineFee,
    this.offlineFee,
  });

  @override
  State<DoctorAvailabilityScreen> createState() =>
      _DoctorAvailabilityScreenState();
}

class _DoctorAvailabilityScreenState extends State<DoctorAvailabilityScreen> {
  // ── Date state ────────────────────────────────────────────────────────────
  late DateTime _selectedDate;

  // ── Tab index for Online / Offline ────────────────────────────────────────
  int _tabIndex = 0;

  // ── Slot selection ────────────────────────────────────────────────────────
  String? _selectedOnlineSlot;
  String? _selectedOfflineSlot;


  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadAvailability();
  }

  void _loadAvailability() {
    context.read<DoctorBloc>().add(
      LoadDoctorAvailability(
        doctorId: widget.doctorId,
        selectedDate: _selectedDate,
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _dayOfWeek(DateTime date) =>
      DateFormat('EEEE').format(date).toUpperCase();

  /// Formats minutes-from-midnight to "hh:mm a" for display.
  String _formatMinutes(int minutes) {
    final h = (minutes ~/ 60) % 24;
    final m = minutes % 60;
    final period = h < 12 ? 'AM' : 'PM';
    final displayH = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '${displayH.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $period';
  }

  DateTime _combineDateTime(DateTime date, String slotKey) {
    final parts = slotKey.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  Future<void> _bookAppointment(String slotKey, Consultation mode) async {
    // CR: don't allow booking until the patient profile is complete.
    if (!await _ensureProfileComplete()) return;
    if (!mounted) return;
    final slotDateTime = _combineDateTime(_selectedDate, slotKey);
    final isOnline = mode == Consultation.online;
    // Use the fee for the chosen mode; fall back to the legacy single fee.
    final fee = isOnline
        ? (widget.onlineFee ?? widget.doctorFee ?? 500.0)
        : (widget.offlineFee ?? widget.doctorFee ?? 500.0);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DoctorPaymentScreen(
          doctorId: widget.doctorId,
          doctorName: widget.doctorName,
          doctorFee: fee,
          slotDateTime: slotDateTime,
          mode: mode,
          dayOfWeek: _dayOfWeek(_selectedDate),
          // In-person visits are paid at the clinic — skip online payment.
          requiresPayment: mode == Consultation.online,
        ),
      ),
    );
  }

  /// Returns true if booking may proceed. Only blocks when it POSITIVELY
  /// confirms the patient profile is incomplete (missing name / dob / sex);
  /// any uncertainty (no id, fetch error) fails open so booking isn't wrongly
  /// blocked.
  Future<bool> _ensureProfileComplete() async {
    try {
      final idStr = await const FlutterSecureStorage().read(key: 'userId');
      final userId = int.tryParse(idStr ?? '');
      if (userId == null) return true;
      final p = await ApiService().getUserProfile(userId);
      final ok = (p['firstName']?.toString().trim().isNotEmpty ?? false) &&
          p['dob'] != null &&
          (p['sex']?.toString().trim().isNotEmpty ?? false);
      if (!ok && mounted) {
        final t = AppLocalizations.of(context);
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(t.completeProfileTitle),
            content: Text(t.completeProfileBody),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(t.actionLater)),
              FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(context, rootNavigator: true)
                      .pushNamed('create_user');
                },
                child: Text(t.completeNow),
              ),
            ],
          ),
        );
      }
      return ok;
    } catch (_) {
      return true; // never block on a lookup failure
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  bool _joiningWaitlist = false;

  Widget _buildWaitlistLink() {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.notifications_active_outlined,
              size: 16, color: Color(secondaryColor)),
          const SizedBox(width: 6),
          Text(t.cantFindSlot,
              style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 12.5,
                  color: Color(0xFF6B6B6B))),
          _joiningWaitlist
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : GestureDetector(
                  onTap: _joinWaitlist,
                  child: Text(t.joinWaitlist,
                      style: TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(secondaryColor))),
                ),
        ],
      ),
    );
  }

  Future<void> _joinWaitlist() async {
    if (_joiningWaitlist) return;
    setState(() => _joiningWaitlist = true);
    try {
      final api = ApiService();
      final userId = await api.currentUserId();
      if (userId == null) throw Exception('Not logged in');
      await api.joinWaitlist(userId, widget.doctorId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: const Color(secondaryColor),
              content: Text(AppLocalizations.of(context).waitlistJoined)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).waitlistFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _joiningWaitlist = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _MonthCalendar(
            selectedDate: _selectedDate,
            onDateSelected: (date) {
              setState(() {
                _selectedDate = date;
                _selectedOnlineSlot = null;
                _selectedOfflineSlot = null;
                _tabIndex = 0;
              });
              _loadAvailability();
            },
          ),
        ),
        SliverToBoxAdapter(child: _buildConsultationTabBar()),
        SliverToBoxAdapter(child: _buildWaitlistLink()),
        SliverFillRemaining(
          hasScrollBody: true,
          child: BlocBuilder<DoctorBloc, DoctorState>(
            builder: (context, state) {
              if (state is DoctorAvailabilityLoading) {
                return AppLoading(message: t.loadingAvailability);
              }
              if (state is DoctorAvailabilityError) {
                return AppError(
                  message: t.availabilityLoadFailed,
                  onRetry: _loadAvailability,
                );
              }
              if (state is DoctorAvailabilityLoaded) {
                final dow = _dayOfWeek(_selectedDate);
                final availability = state.doctorAvailability;

                final dayData = availability.firstWhere(
                  (a) => a.dayOfWeek?.toUpperCase() == dow,
                  orElse: () => const DoctorAvailabilityModel(),
                );

                final hasAnySlots = (dayData.onlineSlots?.isNotEmpty == true) ||
                    (dayData.offlineSlots?.isNotEmpty == true);

                if (!hasAnySlots && dayData.dayOfWeek == null) {
                  final availableDays = availability
                      .map((a) => a.dayOfWeek ?? '')
                      .where((d) => d.isNotEmpty)
                      .join(', ');
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.event_busy_rounded,
                              size: 48,
                              color: const Color(inactiveColor).withAlpha(120)),
                          const SizedBox(height: 12),
                          Text(
                            t.doctorNotAvailableDay,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 14,
                              color: Color(primaryColor),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (availableDays.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              t.availableOnDays(availableDays),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 13,
                                color: Color(inactiveColor),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }

                if (_tabIndex == 0) {
                  return _SlotPanel(
                    key: ValueKey('online-${_selectedDate.toIso8601String()}'),
                    label: t.modeOnline,
                    availability: dayData.onlineSlots ?? [],
                    selectedDate: _selectedDate,
                    selectedSlot: _selectedOnlineSlot,
                    fee: widget.onlineFee ?? widget.doctorFee,
                    onSlotSelected: (slot) => setState(() => _selectedOnlineSlot = slot),
                    onBook: _selectedOnlineSlot != null
                        ? () => _bookAppointment(_selectedOnlineSlot!, Consultation.online)
                        : null,
                  );
                }
                return _SlotPanel(
                  key: ValueKey('offline-${_selectedDate.toIso8601String()}'),
                  label: t.modeInPerson,
                  availability: dayData.offlineSlots ?? [],
                  selectedDate: _selectedDate,
                  selectedSlot: _selectedOfflineSlot,
                  fee: widget.offlineFee ?? widget.doctorFee,
                  onSlotSelected: (slot) => setState(() => _selectedOfflineSlot = slot),
                  clinicAddress: dayData.offlineAddress,
                  onBook: _selectedOfflineSlot != null
                      ? () => _bookAppointment(_selectedOfflineSlot!, Consultation.inPerson)
                      : null,
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildConsultationTabBar() {
    final t = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(secondaryColor).withAlpha(26),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _TabButton(
            label: t.modeOnline,
            selected: _tabIndex == 0,
            onTap: () => setState(() => _tabIndex = 0),
          ),
          _TabButton(
            label: t.modeInPerson,
            selected: _tabIndex == 1,
            onTap: () => setState(() => _tabIndex = 1),
          ),
        ],
      ),
    );
  }
}

// ── Month Calendar ────────────────────────────────────────────────────────────

class _MonthCalendar extends StatefulWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const _MonthCalendar({
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  State<_MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<_MonthCalendar> {
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isPast(DateTime date) {
    final today = DateTime.now();
    return date.isBefore(DateTime(today.year, today.month, today.day));
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM yyyy').format(_displayedMonth);
    final daysInMonth = DateUtils.getDaysInMonth(
      _displayedMonth.year,
      _displayedMonth.month,
    );
    // Sunday-first grid: DateTime.weekday Mon=1…Sun=7 → offset = weekday % 7
    final startOffset = _displayedMonth.weekday % 7;
    const dayLabels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          // ── Month header ───────────────────────────────────────
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() {
                  _displayedMonth = DateTime(
                    _displayedMonth.year,
                    _displayedMonth.month - 1,
                  );
                }),
                icon: const Icon(Icons.chevron_left_rounded),
                color: const Color(primaryColor),
                iconSize: 22,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Expanded(
                child: Text(
                  monthLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(primaryColor),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() {
                  _displayedMonth = DateTime(
                    _displayedMonth.year,
                    _displayedMonth.month + 1,
                  );
                }),
                icon: const Icon(Icons.chevron_right_rounded),
                color: const Color(primaryColor),
                iconSize: 22,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // ── Day-of-week labels ─────────────────────────────────
          Row(
            children: dayLabels
                .map((d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(inactiveColor),
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          // ── Day grid ───────────────────────────────────────────
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: startOffset + daysInMonth,
            itemBuilder: (context, index) {
              if (index < startOffset) return const SizedBox.shrink();
              final day = index - startOffset + 1;
              final date = DateTime(
                _displayedMonth.year,
                _displayedMonth.month,
                day,
              );
              final isSelected = _isSameDay(date, widget.selectedDate);
              final isPast = _isPast(date);
              final isToday = _isSameDay(date, DateTime.now());

              return GestureDetector(
                onTap: isPast ? null : () => widget.onDateSelected(date),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.all(2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(secondaryColor)
                        : isToday
                            ? const Color(secondaryColor).withAlpha(40)
                            : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    day.toString(),
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 13,
                      fontWeight: (isSelected || isToday)
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : isPast
                              ? const Color(inactiveColor).withAlpha(100)
                              : const Color(primaryColor),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Slot Panel ────────────────────────────────────────────────────────────────

class _SlotPanel extends StatefulWidget {
  final String label;
  final List<TimeSlot> availability;
  final DateTime selectedDate;
  final String? selectedSlot;
  final ValueChanged<String> onSlotSelected;
  final String? clinicAddress;
  final VoidCallback? onBook;
  final double? fee;

  const _SlotPanel({
    super.key,
    required this.label,
    required this.availability,
    required this.selectedDate,
    required this.selectedSlot,
    required this.onSlotSelected,
    required this.onBook,
    this.clinicAddress,
    this.fee,
  });

  @override
  State<_SlotPanel> createState() => _SlotPanelState();
}

class _SlotPanelState extends State<_SlotPanel> {
  bool _isSlotDisabled(TimeSlot slot) {
    if (slot.booked || slot.holiday || !slot.active) return true;
    // Disable slots whose start time has already passed (e.g. earlier times
    // today). Future dates are never past.
    final parts = slot.startTime.split(':');
    if (parts.length >= 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null) {
        final slotTime = DateTime(
          widget.selectedDate.year,
          widget.selectedDate.month,
          widget.selectedDate.day,
          h,
          m,
        );
        if (slotTime.isBefore(DateTime.now())) return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (widget.availability.isEmpty) {
      // Wrapped in a LayoutBuilder + scroll view so the empty state centres
      // when there is room but never overflows when the remaining sliver
      // space is tight (small screens / tall headers).
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_busy_rounded,
                        size: 48,
                        color: const Color(inactiveColor).withAlpha(120),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        t.noModeSlots(widget.label),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: "PoppinsRegular",
                          color: Color(inactiveColor),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (widget.clinicAddress != null &&
              widget.clinicAddress!.isNotEmpty) ...[
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Color(secondaryColor),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.clinicAddress!,
                    style: const TextStyle(
                      fontFamily: "PoppinsRegular",
                      fontSize: 12,
                      color: Color(inactiveColor),
                    ),
                  ),
                ),
              ],
            ),
          ],
          Text(
            t.selectDayTime,
            style: const TextStyle(
              fontFamily: "PoppinsRegular",
              color: Color(primaryColor),
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: widget.availability.map((slot) {
              final isDisabled = _isSlotDisabled(slot);
              final slotKey = slot.startTime;
              final isSelected = widget.selectedSlot == slotKey;

              return GestureDetector(
                onTap: isDisabled
                    ? null
                    : () {
                        widget.onSlotSelected(slotKey);
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isDisabled
                        ? const Color(0xFFF0F0F0)
                        : isSelected
                        ? const Color(secondaryColor)
                        : const Color(secondaryColor).withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDisabled
                          ? const Color(inactiveColor).withAlpha(60)
                          : isSelected
                          ? const Color(secondaryColor)
                          : const Color(secondaryColor).withAlpha(60),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        slot.startTime,
                        style: TextStyle(
                          fontFamily: "PoppinsRegular",
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDisabled
                              ? const Color(inactiveColor)
                              : isSelected
                              ? Colors.white
                              : const Color(primaryColor),
                          decoration: slot.booked
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (slot.booked) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.block_rounded,
                          size: 12,
                          color: isDisabled
                              ? const Color(inactiveColor).withAlpha(180)
                              : Colors.white70,
                        ),
                      ],
                      if (isDisabled && !slot.booked) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.lock_clock_rounded,
                          size: 12,
                          color: const Color(inactiveColor).withAlpha(180),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          // Legend
          Row(
            children: [
              _LegendDot(color: const Color(secondaryColor)),
              const SizedBox(width: 4),
              Text(
                t.legendAvailable,
                style: const TextStyle(fontSize: 11, color: Color(inactiveColor)),
              ),
              const SizedBox(width: 16),
              _LegendDot(color: const Color(inactiveColor)),
              const SizedBox(width: 4),
              Text(
                t.legendBooked,
                style: const TextStyle(fontSize: 11, color: Color(inactiveColor)),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.lock_clock_rounded,
                size: 10,
                color: const Color(inactiveColor),
              ),
              const SizedBox(width: 4),
              Text(
                t.legendSoon,
                style: const TextStyle(fontSize: 11, color: Color(inactiveColor)),
              ),
            ],
          ),
          if (widget.selectedSlot != null)
            _buildSelectedSlotCard(widget.selectedSlot!),
          _buildBookButton(),
        ],
      ),
    );
  }

  Widget _buildSelectedSlotCard(String slotKey) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(secondaryColor).withAlpha(20),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(secondaryColor).withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(secondaryColor),
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context).selectedSlot(slotKey.substring(0, 5)),
            style: const TextStyle(
              fontFamily: "PoppinsRegular",
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(secondaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookButton() {
    final t = AppLocalizations.of(context);
    final canBook = widget.selectedSlot != null && widget.onBook != null;
    final fee = widget.fee;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fee != null && fee > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t.consultationFee,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 14,
                    color: Color(inactiveColor),
                  ),
                ),
                Text(
                  '₹${fee.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(secondaryColor),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: canBook ? widget.onBook : null,
        style: FilledButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: const Color(secondaryColor),
          disabledBackgroundColor: const Color(secondaryColor).withAlpha(80),
          disabledForegroundColor: Colors.white70,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          minimumSize: const Size(0, 50),
        ),
        child: Text(
          t.bookAppointment,
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(secondaryColor) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: "PoppinsRegular",
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 14,
              color: selected ? Colors.white : const Color(secondaryColor),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  const _LegendDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
