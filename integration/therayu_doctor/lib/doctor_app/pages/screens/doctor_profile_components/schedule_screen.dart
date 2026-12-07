import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/models/time_slot.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/holiday_button_card.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/offline_button_card.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/online_button_card.dart';

class ScheduleScreen extends StatefulWidget {
  final List<ClinicAddress>? preloadedClinics;
  final List<AvailableTimeSlot>? preloadedTimeSlots;
  final double? preloadedOnlineFees;
  final double? preloadedOfflineFees;

  const ScheduleScreen({
    super.key,
    this.preloadedClinics,
    this.preloadedTimeSlots,
    this.preloadedOnlineFees,
    this.preloadedOfflineFees,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int index = 0;
  static const List<String> tabNames = ["Online", "Offline", "Holiday"];

  List<AvailableTimeSlot> get _onlineSlots => (widget.preloadedTimeSlots ?? [])
      .where((s) => s.addressId == null)
      .toList();

  List<AvailableTimeSlot> get _offlineSlots => (widget.preloadedTimeSlots ?? [])
      .where((s) => s.addressId != null)
      .toList();

  // The doctor's registered clinic (mandatory at registration) — used by the
  // "same schedule for in-person" toggle on the Online tab (CR #5).
  int? get _firstClinicAddressId =>
      (widget.preloadedClinics != null && widget.preloadedClinics!.isNotEmpty)
          ? widget.preloadedClinics!.first.id
          : null;

  /// Build the active tab widget fresh each time — avoids stale widget instances
  Widget _buildActiveTab() {
    switch (index) {
      case 0:
        return OnlineButtonCard(
          preloadedTimeSlots: _onlineSlots,
          preloadedFees: widget.preloadedOnlineFees,
          offlineAddressId: _firstClinicAddressId,
          initialAlsoOffline: _offlineSlots.isNotEmpty,
        );
      case 1:
        return OfflineButtonCard(
          preloadedClinics: widget.preloadedClinics,
          preloadedTimeSlots: _offlineSlots,
          preloadedFees: widget.preloadedOfflineFees,
        );
      case 2:
        return const HolidayButtonCard();
      default:
        return OnlineButtonCard(
          preloadedTimeSlots: _onlineSlots,
          preloadedFees: widget.preloadedOnlineFees,
          offlineAddressId: _firstClinicAddressId,
          initialAlsoOffline: _offlineSlots.isNotEmpty,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint(
      "Splitting time slots into online and offline in schedule screen \n${widget.preloadedTimeSlots}",
    );
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          spacing: 20,
          children: [
            Row(
              children: List.generate(
                tabNames.length,
                (currentIndex) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: currentIndex == 0 ? 0 : 8,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        setState(() => index = currentIndex);
                      },
                      child: ModeChip(
                        label: tabNames[currentIndex],
                        selected: currentIndex == index,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _buildActiveTab(),
          ],
        ),
      ),
    );
  }
}

// Category Chip Widget
class ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  const ModeChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: selected ? const Color(0xff3FA5B1) : const Color(0x253FA5B1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 1, color: const Color(0xff3FA5B1)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: selected ? Colors.white : const Color(0xfb0A3547),
        ),
      ),
    );
  }
}

class DaySelector extends StatefulWidget {
  final int? initialDay;
  const DaySelector({super.key, this.initialDay});

  @override
  State<DaySelector> createState() => _DaySelectorState();
}

class _DaySelectorState extends State<DaySelector> {
  late int selectedDay;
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

  @override
  void initState() {
    super.initState();
    selectedDay = widget.initialDay ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        mainAxisSize: MainAxisSize.min,
        children: daysList.map((day) {
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedDay = daysList.indexOf(day);
              });
            },
            child: Container(
              alignment: Alignment.center,
              width: 37,
              height: 35,
              decoration: daysList[selectedDay] == day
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
                style: daysList[selectedDay] == day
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
}

Widget custSelectDateContainer({
  required String hintText,
  required String iconImage,
  required BuildContext context,
  required Function(DateTime) onDateSelected,
  String? title,
  Color? iconColor,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title ?? "",
        style: const TextStyle(
          fontSize: 14,
          letterSpacing: -0.32,
          height: 1.5,
          color: Color(0XFF0A3547),
        ),
      ),
      GestureDetector(
        onTap: () async {
          DateTime? selectedDate = await showDatePicker(
            context: context,
            firstDate: DateTime(2025),
            lastDate: DateTime(DateTime.now().year + 1),
            initialDate: DateTime.now(),
          );

          if (selectedDate != null) {
            onDateSelected(selectedDate);
          }
        },
        child: Container(
          width: 141,
          height: 38,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0XFF8D7575).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hintText,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  letterSpacing: -0.32,
                ),
              ),
              SvgPicture.asset(
                iconImage,
                colorFilter: ColorFilter.mode(
                  iconColor ?? Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

Widget custSelectTimeContainer({
  required String hintText,
  required String iconImage,
  required BuildContext context,
  required Function(TimeOfDay) onTimeSelected,
  String? title,
  Color? iconColor,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title ?? "",
        style: const TextStyle(
          fontSize: 14,
          letterSpacing: -0.32,
          height: 1.5,
          color: Color(0XFF0A3547),
        ),
      ),
      GestureDetector(
        onTap: () async {
          TimeOfDay? selectedDate = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.now(),
          );

          if (selectedDate != null) {
            onTimeSelected(selectedDate);
          }
        },
        child: Container(
          width: 141,
          height: 38,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0XFF8D7575).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hintText,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  letterSpacing: -0.32,
                ),
              ),
              SvgPicture.asset(
                iconImage,
                colorFilter: ColorFilter.mode(
                  iconColor ?? Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

/// Helper widget for dropdown menus in schedule screens
Widget scheduleDropDownMenu({
  required Map<String, dynamic> entries,
  dynamic initialValue,
  TextEditingController? dropdownController,
  double width = 127,
  Function(dynamic)? onChanged,
}) {
  return Container(
    height: 45,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0x4B8D7575)),
    ),
    child: DropdownMenu(
      controller: dropdownController,
      width: width,
      menuHeight: 150,
      initialSelection: initialValue,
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
      onSelected: onChanged,
      dropdownMenuEntries: entries.entries.map((entry) {
        return DropdownMenuEntry(value: entry.value, label: entry.key);
      }).toList(),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared preview section — used by both Online and Offline tabs
// ─────────────────────────────────────────────────────────────────────────────

/// Renders a labelled list of saved time-slot preview cards.
///
/// [showClinicName] — pass `true` for the Offline tab so the clinic name row
/// is visible; `false` for Online tab where it should be hidden.
///
/// [clinicNameResolver] — called with a slot's [offlineAddressId] and should
/// return the human-readable clinic name, or `null` when unavailable.
Widget buildTimeSlotsPreview({
  required List<AvailableTimeSlot> slots,
  required bool showClinicName,
  String? Function(int? addressId)? clinicNameResolver,
  void Function(AvailableTimeSlot slot)? onDelete,
}) {
  if (slots.isEmpty) return const SizedBox.shrink();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Preview',
        style: TextStyle(
          fontSize: 14,
          letterSpacing: -0.32,
          height: 1.5,
          fontWeight: FontWeight.w600,
          color: Color(0XFF0A3547),
        ),
      ),
      ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: slots.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return TimeSlotPreviewCard(
            slot: slots[index],
            showClinicName: showClinicName,
            // CR3: resolve the human-readable clinic name. This previously
            // rendered the raw addressId, so the preview showed e.g. "12".
            clinicName: clinicNameResolver?.call(slots[index].addressId),
            onDelete: onDelete != null ? () => onDelete(slots[index]) : null,
          );
        },
      ),
    ],
  );
}

/// A single preview card matching the design
class TimeSlotPreviewCard extends StatelessWidget {
  final AvailableTimeSlot slot;
  final bool showClinicName;
  final String? clinicName;
  final VoidCallback? onDelete;

  const TimeSlotPreviewCard({
    super.key,
    required this.slot,
    required this.showClinicName,
    this.clinicName,
    this.onDelete,
  });

  /// CR3: render as zero-padded 12-hour time. The old version interpolated
  /// hour/minute directly, producing "9:5" instead of "09:05" — and a bare
  /// ":" when the time was null.
  static String _fmt(dynamic t) {
    if (t == null) return '--:--';
    final h = t.hour as int;
    final m = t.minute as int;
    final period = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $period';
  }

  String get _startTime => _fmt(slot.startTime);

  String get _endTime => _fmt(slot.endTime);

  String get _daysLabel => slot.dayOfWeek ?? "";

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120A3547),
            offset: Offset(-2, 0),
            blurRadius: 12,
          ),
          BoxShadow(
            color: Color(0x120A3547),
            offset: Offset(2, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Clock icon
          const Icon(Icons.access_time, color: Color(0XFF3FA5B1), size: 22),
          const SizedBox(width: 10),

          // Days / time / clinic info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _daysLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0XFF0A3547),
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$_startTime - $_endTime',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0XFF939393),
                    letterSpacing: -0.2,
                  ),
                ),
                if (showClinicName && clinicName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    clinicName!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0XFF939393),
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Delete button
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 22,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }
}
