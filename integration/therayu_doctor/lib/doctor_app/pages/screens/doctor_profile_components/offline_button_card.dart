import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/schedule_offline/schedule_offline_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/models/time_slot.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/schedule_offline/schedule_offline_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/schedule_offline/schedule_offline_state.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/schedule_screen.dart';

/// UI for offline scheduling
class OfflineButtonCard extends StatelessWidget {
  final List<ClinicAddress>? preloadedClinics;
  final List<AvailableTimeSlot> preloadedTimeSlots;
  final double? preloadedFees;

  const OfflineButtonCard({
    super.key,
    this.preloadedClinics,
    this.preloadedTimeSlots = const [],
    this.preloadedFees,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ScheduleOfflineBloc()
            ..add(FetchClinicAddresses(preloadedClinics: preloadedClinics)),
      child: _OfflineButtonCardContent(
        preloadedTimeSlots: preloadedTimeSlots,
        preloadedClinics: preloadedClinics ?? const [],
        preloadedFees: preloadedFees,
      ),
    );
  }
}

class _OfflineButtonCardContent extends StatefulWidget {
  final List<AvailableTimeSlot> preloadedTimeSlots;
  final List<ClinicAddress> preloadedClinics;
  final double? preloadedFees;

  const _OfflineButtonCardContent({
    this.preloadedTimeSlots = const [],
    this.preloadedClinics = const [],
    this.preloadedFees,
  });

  @override
  State<_OfflineButtonCardContent> createState() =>
      _OfflineButtonCardContentState();
}

class _OfflineButtonCardContentState extends State<_OfflineButtonCardContent> {
  // UI Controllers
  final TextEditingController slotDurationController = TextEditingController();
  final TextEditingController breakBetweenController = TextEditingController();
  final TextEditingController feesController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  // Local UI state
  Set<int> selectedDayIndices = {0}; // 0 = Daily selected by default
  List<TimeOfDay?> selectedStartTimes = [null];
  List<TimeOfDay?> selectedEndTimes = [null];
  int totalTimeSlots = 1;
  int? selectedAddressId;

  // Default values for dropdowns
  int selectedSlotDuration = 20;
  int selectedBreakDuration = 5;

  // Saved offline slots — seeded from profile, refreshed after save
  List<AvailableTimeSlot> savedOfflineTimeSlots = [];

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

  // Build a map from clinic id → name for resolving preview labels
  Map<int, String> get _clinicNameById => {
    for (final c in widget.preloadedClinics) c.id: c.name,
  };

  // Signature of the slots we last prefilled from (see didUpdateWidget).
  String _prefilledFrom = '';

  @override
  void initState() {
    super.initState();
    slotDurationController.text = selectedSlotDuration.toString();
    breakBetweenController.text = selectedBreakDuration.toString();
    _prefillFromWidget();
  }

  @override
  void didUpdateWidget(covariant _OfflineButtonCardContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Re-apply the prefill when the saved slots arrive late (profile loads
    // after this card was built and Flutter reused the State) — otherwise the
    // in-person schedule never binds on reopen. Same fix as the online card.
    if (_slotSignature(widget.preloadedTimeSlots) != _prefilledFrom) {
      setState(_prefillFromWidget);
    }
  }

  String _slotSignature(List<AvailableTimeSlot> slots) => slots
      .map((s) =>
          '${s.dayOfWeek}|${s.startTime}|${s.endTime}|${s.sessionDuration}|${s.breakDuration}|${s.addressId}')
      .join(';');

  void _prefillFromWidget() {
    // Prefill the saved consultation fee so it reflects on reopen.
    if (widget.preloadedFees != null && widget.preloadedFees! > 0) {
      feesController.text = widget.preloadedFees!
          .toStringAsFixed(widget.preloadedFees! % 1 == 0 ? 0 : 2);
    }

    savedOfflineTimeSlots = List<AvailableTimeSlot>.from(
      widget.preloadedTimeSlots,
    );
    _prefilledFrom = _slotSignature(widget.preloadedTimeSlots);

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
      if (first.addressId != null) selectedAddressId = first.addressId;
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
        selectedDayIndices = {0};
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

  // Convert day index to backend format
  List<String> _getSelectedDays() {
    if (selectedDayIndices.contains(0)) return _indexToDay.values.toList();
    return selectedDayIndices
        .where(_indexToDay.containsKey)
        .map((i) => _indexToDay[i]!)
        .toList();
  }

  // UI Dialogs
  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Success'),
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

    if (selectedAddressId == null) {
      _showErrorDialog('Please select a clinic address');
      return;
    }

    final fees = double.tryParse(feesController.text);
    if (fees == null || fees <= 0) {
      _showErrorDialog('Please enter valid consultation fees');
      return;
    }

    context.read<ScheduleOfflineBloc>().add(
      UploadScheduleOffline(
        startTime: selectedStartTimes[0]!,
        endTime: selectedEndTimes[0]!,
        days: _getSelectedDays(),
        slotDuration: selectedSlotDuration,
        breakDuration: selectedBreakDuration,
        fees: fees,
        addressId: selectedAddressId!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> setTimeWidgets = [];
    for (int i = 0; i < totalTimeSlots; i++) {
      setTimeWidgets.add(_buildSetTime(context, index: i));
    }

    return BlocListener<ScheduleOfflineBloc, ScheduleOfflineState>(
      listener: (context, state) {
        if (state is ScheduleOfflineUploadSuccess) {
          _showSuccessDialog(state.message);
          // Re-fetch the profile so the just-saved slots show immediately.
          try {
            context.read<PhysioProfileBloc>().add(const LoadPhysioProfile());
          } catch (_) {}
        } else if (state is ScheduleOfflineError) {
          _showErrorDialog(state.message);
        } else if (state is ClinicsLoaded && state.clinics.isNotEmpty) {
          // Auto-select first clinic
          setState(() => selectedAddressId = state.clinics.first.id);
        }
      },
      child: BlocBuilder<ScheduleOfflineBloc, ScheduleOfflineState>(
        builder: (context, state) {
          final isLoading =
              state is UploadOfflineLoading || state is ClinicsLoading;

          return Stack(
            children: [
              // CR3: no scroll view here — see online_button_card. A third
              // nested vertical scrollable made content clip while scrolling.
              Column(
                  spacing: 20,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Offline Consultancy title and para
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Offline Consultancy',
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

                          // Clinic Address Dropdown
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Choose Clinic Address',
                                style: TextStyle(
                                  fontSize: 14,
                                  letterSpacing: -0.32,
                                  height: 1.5,
                                  color: Color(0XFF0A3547),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildClinicDropdown(state, context),
                            ],
                          ),
                        ],
                      ),
                    ),

                    _buildSaveButtons(isLoading),

                    // Preview of already-saved offline time slots
                    buildTimeSlotsPreview(
                      slots: savedOfflineTimeSlots,
                      showClinicName: true,
                      clinicNameResolver: (id) =>
                          id != null ? _clinicNameById[id] : null,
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

  Widget _buildClinicDropdown(
    ScheduleOfflineState state,
    BuildContext context,
  ) {
    // Extract clinics from various states
    List<ClinicAddress>? clinics;

    if (state is ClinicsLoaded) {
      clinics = state.clinics;
    } else if (state is ScheduleOfflineUploadSuccess) {
      clinics = state.clinics;
    } else if (state is ScheduleOfflineError) {
      clinics = state.clinics;
    }

    // Show loading indicator
    if (state is ClinicsLoading) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0x4B8D7575)),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0XFF3FA5B1),
              ),
            ),
            SizedBox(width: 12),
            Text('Loading clinics...'),
          ],
        ),
      );
    }

    // Show empty state
    if (clinics == null || clinics.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0x4B8D7575)),
        ),
        child: const Text(
          'No clinic addresses found',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Show dropdown with clinics. DropdownMenu needs an explicit width, so it
    // is measured against the slot this card actually occupies -- taking it
    // from the screen width overflowed whenever the card sat inside padding.
    // (Captured in a local: a field doesn't stay promoted inside a closure.)
    final List<ClinicAddress> clinicList = clinics;
    return LayoutBuilder(
      builder: (context, constraints) => Container(
        height: 45,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0x4B8D7575)),
        ),
        child: DropdownMenu<int>(
          controller: addressController,
          width: constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.of(context).size.width - 60,
          menuHeight: 200,
          initialSelection: selectedAddressId,
          textStyle: const TextStyle(fontSize: 14, height: 1.2),
          menuStyle: const MenuStyle(
            backgroundColor: WidgetStatePropertyAll(Colors.white),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            isDense: true,
            contentPadding: EdgeInsets.only(left: 10),
            constraints: BoxConstraints(maxHeight: 45),
            border: InputBorder.none,
          ),
          onSelected: (value) {
            if (value != null) setState(() => selectedAddressId = value);
          },
          dropdownMenuEntries: clinicList.map((clinic) {
            return DropdownMenuEntry<int>(value: clinic.id, label: clinic.name);
          }).toList(),
        ),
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
    // Use Expanded (not fixed 172px each) so the two buttons + gap always fit
    // the row width — the fixed widths overflowed by ~8px on narrower screens.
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
    addressController.dispose();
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
