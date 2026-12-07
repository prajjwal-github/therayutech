import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/schedule_online/schedule_online_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/schedule_online/schedule_online_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/schedule_online/schedule_online_states.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/schedule_screen.dart';

/// UI for online scheduling
class OnlineButtonCard extends StatelessWidget {
  final List<AvailableTimeSlot> preloadedTimeSlots;
  final double? preloadedFees;

  /// The doctor's registered clinic address id — enables the "also use these
  /// hours for in-person visits" toggle (CR #5). Null → toggle hidden.
  final int? offlineAddressId;

  /// Whether in-person (offline) hours are already saved — used to switch the
  /// "also use these hours" toggle ON when reopening, so it reflects state.
  final bool initialAlsoOffline;

  const OnlineButtonCard({
    super.key,
    this.preloadedTimeSlots = const [],
    this.preloadedFees,
    this.offlineAddressId,
    this.initialAlsoOffline = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScheduleOnlineBloc(),
      child: _OnlineButtonCardContent(
        preloadedTimeSlots: preloadedTimeSlots,
        preloadedFees: preloadedFees,
        offlineAddressId: offlineAddressId,
        initialAlsoOffline: initialAlsoOffline,
      ),
    );
  }
}

class _OnlineButtonCardContent extends StatefulWidget {
  final List<AvailableTimeSlot> preloadedTimeSlots;
  final double? preloadedFees;
  final int? offlineAddressId;
  final bool initialAlsoOffline;

  const _OnlineButtonCardContent({
    this.preloadedTimeSlots = const [],
    this.preloadedFees,
    this.offlineAddressId,
    this.initialAlsoOffline = false,
  });

  @override
  State<_OnlineButtonCardContent> createState() =>
      _OnlineButtonCardContentState();
}

class _OnlineButtonCardContentState extends State<_OnlineButtonCardContent> {
  // UI Controllers
  final TextEditingController slotDurationController = TextEditingController();
  final TextEditingController breakBetweenController = TextEditingController();
  final TextEditingController feesController = TextEditingController();

  // Local UI state
  Set<int> selectedDayIndices = {0};
  List<TimeOfDay?> selectedStartTimes = [null];
  List<TimeOfDay?> selectedEndTimes = [null];
  int totalTimeSlots = 1;
  List<AvailableTimeSlot> savedOnlineTimeSlots = [];

  // Default values for dropdowns
  int selectedSlotDuration = 20;
  int selectedBreakDuration = 5;

  // CR #5 — "also use these hours for in-person visits" toggle.
  bool _alsoOffline = false;

  final List<String> daysList = const [
    "Daily",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
  ];

  // Signature of the slots we last prefilled from, so didUpdateWidget only
  // re-applies when genuinely-new saved data arrives (not on every rebuild).
  String _prefilledFrom = '';

  @override
  void initState() {
    super.initState();
    slotDurationController.text = selectedSlotDuration.toString();
    breakBetweenController.text = selectedBreakDuration.toString();
    _prefillFromWidget();
  }

  @override
  void didUpdateWidget(covariant _OnlineButtonCardContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The profile often loads AFTER this card is first built. Flutter reuses the
    // State (so initState doesn't re-run) and just swaps the widget — without
    // this, the saved schedule never binds when it arrives late (the reported
    // "not binding after refresh / going back" bug). Re-apply when the slots
    // actually change.
    if (_slotSignature(widget.preloadedTimeSlots) != _prefilledFrom) {
      setState(_prefillFromWidget);
    }
  }

  String _slotSignature(List<AvailableTimeSlot> slots) => slots
      .map((s) =>
          '${s.dayOfWeek}|${s.startTime}|${s.endTime}|${s.sessionDuration}|${s.breakDuration}')
      .join(';');

  /// Fill the whole form (fee, duration, break, start/end times, days) from the
  /// saved online slots. Safe to call again when new data arrives.
  void _prefillFromWidget() {
    // Prefill the saved consultation fee so it reflects on reopen.
    if (widget.preloadedFees != null && widget.preloadedFees! > 0) {
      feesController.text = widget.preloadedFees!
          .toStringAsFixed(widget.preloadedFees! % 1 == 0 ? 0 : 2);
    }

    savedOnlineTimeSlots = widget.preloadedTimeSlots;
    _prefilledFrom = _slotSignature(widget.preloadedTimeSlots);

    // Reflect whether in-person (offline) hours are already saved, so the
    // "also use these hours for in-person visits" toggle binds on reopen.
    _alsoOffline = widget.initialAlsoOffline;

    final saved = widget.preloadedTimeSlots;
    if (saved.isNotEmpty) {
      final first = saved.first;
      if (first.sessionDuration != null) {
        selectedSlotDuration = first.sessionDuration!;
        slotDurationController.text = selectedSlotDuration.toString();
      }
      if (first.breakDuration != null) {
        selectedBreakDuration = first.breakDuration!;
        breakBetweenController.text = selectedBreakDuration.toString();
      }
      if (first.startTime != null) selectedStartTimes[0] = first.startTime;
      if (first.endTime != null) selectedEndTimes[0] = first.endTime;
      const dayNameToIndex = {
        'MONDAY': 1, 'TUESDAY': 2, 'WEDNESDAY': 3, 'THURSDAY': 4,
        'FRIDAY': 5, 'SATURDAY': 6, 'SUNDAY': 7,
      };
      final indices = <int>{};
      for (final s in saved) {
        final idx = dayNameToIndex[s.dayOfWeek?.toUpperCase()];
        if (idx != null) indices.add(idx);
      }
      if (indices.length == 7) {
        selectedDayIndices = {0}; // all 7 days → "Daily"
      } else if (indices.isNotEmpty) {
        selectedDayIndices = indices;
      }
    }
  }

  static const _indexToDay = {
    1: "MONDAY",
    2: "TUESDAY",
    3: "WEDNESDAY",
    4: "THURSDAY",
    5: "FRIDAY",
    6: "SATURDAY",
    7: "SUNDAY",
  };

  List<String> _getSelectedDays() {
    if (selectedDayIndices.contains(0)) {
      return _indexToDay.values.toList();
    }
    return selectedDayIndices
        .where(_indexToDay.containsKey)
        .map((i) => _indexToDay[i]!)
        .toList();
  }

  // UI Dialogs
  void _showSuccessDialog(String message, {bool partial = false}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              partial ? Icons.warning_amber_rounded : Icons.check_circle,
              color: partial ? const Color(0xFFF57C00) : const Color(0xFF1DB954),
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(partial ? 'Partially saved' : 'Success'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleSave() {
    if (selectedStartTimes[0] == null || selectedEndTimes[0] == null) {
      _showErrorDialog('Please select both start and end time');
      return;
    }

    final fees = double.tryParse(feesController.text);

    context.read<ScheduleOnlineBloc>().add(
      UploadScheduleOnline(
        startTime: selectedStartTimes[0]!,
        endTime: selectedEndTimes[0]!,
        days: _getSelectedDays(),
        slotDuration: selectedSlotDuration,
        breakDuration: selectedBreakDuration,
        fees: fees,
        alsoOffline: _alsoOffline && widget.offlineAddressId != null,
        offlineAddressId: widget.offlineAddressId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> setTimeWidgets = [];
    for (int i = 0; i < totalTimeSlots; i++) {
      setTimeWidgets.add(_buildSetTime(context, index: i));
    }

    return BlocListener<ScheduleOnlineBloc, ScheduleOnlineState>(
      listener: (context, state) {
        if (state is ScheduleOnlineUploadSuccess) {
          _showSuccessDialog(state.message, partial: state.partial);
          // Re-fetch the profile so the just-saved slots show immediately
          // (previously the schedule looked empty until a full reload).
          try {
            context.read<PhysioProfileBloc>().add(const LoadPhysioProfile());
          } catch (_) {}
        } else if (state is ScheduleOnlineError) {
          _showErrorDialog(state.message);
        }
      },
      child: BlocBuilder<ScheduleOnlineBloc, ScheduleOnlineState>(
        builder: (context, state) {
          final isLoading = state is UploadOnlineLoading;

          return Stack(
            children: [
              // CR3: no scroll view here. This card already sits inside
              // NestedScrollView > TabBarView > ScheduleScreen's scroll view;
              // a third nested vertical scrollable made content clip and
              // "disappear" while scrolling.
              Column(
                  spacing: 20,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Online Consultancy title and para
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Online Consultancy',
                          style: TextStyle(
                            fontSize: 16,
                            height: 21 / 16,
                            letterSpacing: -0.32,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Text(
                          'This information will be displayed to the patient who will request',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            letterSpacing: -0.32,
                            fontWeight: FontWeight.w500,
                            color: Color(0XFFA1A1A1),
                          ),
                        ),
                      ],
                    ),

                    // Slot Duration and Break Between
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Slot Duration',
                              style: TextStyle(
                                fontSize: 14,
                                letterSpacing: -0.32,
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            scheduleDropDownMenu(
                              initialValue: selectedSlotDuration,
                              entries: const {
                                '10': 10,
                                '15': 15,
                                '20': 20,
                                '25': 25,
                                '30': 30,
                              },
                              dropdownController: slotDurationController,
                              onChanged: (value) => setState(
                                () => selectedSlotDuration = value as int,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Break Between',
                              style: TextStyle(
                                fontSize: 14,
                                letterSpacing: -0.32,
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            scheduleDropDownMenu(
                              initialValue: selectedBreakDuration,
                              entries: const {'5': 5, '10': 10, '15': 15},
                              dropdownController: breakBetweenController,
                              onChanged: (value) => setState(
                                () => selectedBreakDuration = value as int,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Fees
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fees ',
                          style: TextStyle(
                            fontSize: 14,
                            letterSpacing: -0.32,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(
                          height: 43,
                          child: TextField(
                            controller: feesController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'Enter Fees',
                              hintStyle: const TextStyle(
                                fontSize: 14,
                                letterSpacing: -0.32,
                                height: 1.5,
                                color: Color(0XFF939393),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0X4B8D7575),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0XFF3FA5B1),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Set Availability
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 10,
                      ),
                      width: double.maxFinite,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x170A3547),
                            offset: Offset(-3, 0),
                            blurRadius: 18,
                          ),
                          BoxShadow(
                            color: Color(0x170A3547),
                            offset: Offset(3, 4),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                      child: Column(
                        spacing: 15,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Availability',
                            style: TextStyle(
                              fontSize: 14,
                              letterSpacing: -0.32,
                              height: 1.5,
                              color: Color(0XFF0A3547),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Select Day',
                                style: TextStyle(
                                  fontSize: 14,
                                  letterSpacing: -0.32,
                                  height: 1.5,
                                  color: Color(0XFF0A3547),
                                ),
                              ),
                              _buildDaySelector(),
                            ],
                          ),
                          ...setTimeWidgets,
                        ],
                      ),
                    ),

                    // CR #5 — reuse these hours for in-person visits at the
                    // doctor's registered clinic (only shown when a clinic
                    // exists).
                    if (widget.offlineAddressId != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          activeThumbColor: const Color(0xFF3FA5B1),
                          value: _alsoOffline,
                          onChanged: (v) => setState(() => _alsoOffline = v),
                          title: const Text(
                            'Also use these hours for in-person visits',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF0A3547),
                            ),
                          ),
                          subtitle: const Text(
                            'Saves the same schedule for your clinic too',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: Color(0xFF939393),
                            ),
                          ),
                        ),
                      ),

                    _buildSaveButtons(isLoading),

                    // Preview of already-saved online time slots
                    buildTimeSlotsPreview(
                      slots: savedOnlineTimeSlots,
                      showClinicName: false,
                    ),

                    const SizedBox(height: 20),
                  ],
                ),

              // Loading overlay — fill the whole card so the spinner is
              // centered over the content instead of floating at the top.
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black26,
                    child: const Center(
                      child: CircularProgressIndicator(color: Color(0XFF3FA5B1)),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDaySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        mainAxisSize: MainAxisSize.min,
        children: daysList.asMap().entries.map((entry) {
          int index = entry.key;
          String day = entry.value;

          return GestureDetector(
            onTap: () => setState(() {
              if (index == 0) {
                selectedDayIndices = {0};
              } else {
                selectedDayIndices.remove(0);
                if (!selectedDayIndices.add(index)) {
                  selectedDayIndices.remove(index);
                }
                if (selectedDayIndices.isEmpty) {
                  selectedDayIndices = {0};
                }
              }
            }),
            child: Container(
              alignment: Alignment.center,
              width: 37,
              height: 35,
              decoration: selectedDayIndices.contains(index)
                  ? BoxDecoration(
                      border: Border.all(color: const Color(0XFF3FA5B1)),
                      borderRadius: BorderRadius.circular(4),
                    )
                  : BoxDecoration(
                      color: const Color(0xFFD9D9D9),
                      borderRadius: BorderRadius.circular(4),
                    ),
              child: Text(
                day,
                style: selectedDayIndices.contains(index)
                    ? const TextStyle(
                        letterSpacing: -0.32,
                        color: Color(0XFF3FA5B1),
                      )
                    : const TextStyle(letterSpacing: -0.32),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSetTime(BuildContext context, {required int index}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        custSelectTimeContainer(
          context: context,
          title: "Set Time",
          hintText: selectedStartTimes[index] == null
              ? 'Start Time'
              : _formatTime(selectedStartTimes[index]!),
          iconImage: 'assets/icons/clock.svg',
          iconColor: const Color(0XFF3FA5B1),
          onTimeSelected: (newTime) =>
              setState(() => selectedStartTimes[index] = newTime),
        ),
        custSelectTimeContainer(
          context: context,
          hintText: selectedEndTimes[index] == null
              ? 'End Time'
              : _formatTime(selectedEndTimes[index]!),
          iconImage: 'assets/icons/clock.svg',
          iconColor: const Color(0XFF3FA5B1),
          onTimeSelected: (newTime) =>
              setState(() => selectedEndTimes[index] = newTime),
        ),
      ],
    );
  }

  void _showPreview() {
    final days = _getSelectedDays();
    final start = selectedStartTimes[0];
    final end = selectedEndTimes[0];
    final fees = feesController.text.trim().isEmpty
        ? 'Not set'
        : '₹${feesController.text.trim()}';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Schedule Preview',
            style: TextStyle(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _previewRow('Days',
                days.isEmpty ? 'None' : days.map((d) => d[0] + d.substring(1, 3).toLowerCase()).join(', ')),
            _previewRow('Start Time', start == null ? 'Not set' : _formatTime(start)),
            _previewRow('End Time', end == null ? 'Not set' : _formatTime(end)),
            _previewRow('Slot Duration', '$selectedSlotDuration min'),
            _previewRow('Break', '$selectedBreakDuration min'),
            _previewRow('Fees', fees),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 110,
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF555454)))),
        ],
      ),
    );
  }

  Widget _buildSaveButtons(bool isLoading) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 41,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Color(0XFF3FA5B1)),
                ),
              ),
              onPressed: isLoading ? null : _showPreview,
              child: const Text(
                'Preview',
                style: TextStyle(color: Color(0XFF3FA5B1)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: 41,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0XFF3FA5B1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: isLoading ? null : _handleSave,
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    slotDurationController.dispose();
    breakBetweenController.dispose();
    feesController.dispose();
    super.dispose();
  }
}

/// Shared helper to format TimeOfDay consistently
String _formatTime(TimeOfDay time) {
  final hour = time.hour > 12
      ? time.hour - 12
      : time.hour == 0
      ? 12
      : time.hour;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.hour >= 12 ? 'PM' : 'AM';
  return '$hour : $minute $period';
}
