import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/blocs/pill_reminder/pill_reminder_bloc.dart';
import 'package:therayu_user/blocs/pill_reminder/pill_reminder_event.dart';
import 'package:therayu_user/blocs/pill_reminder/pill_reminder_state.dart';
import 'package:therayu_user/services/prescription_pdf_service.dart';
import 'package:therayu_user/utils/colors.dart' as app_colors;

class PillReminderScreen extends StatelessWidget {
  const PillReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PillBloc()..add(LoadPrescriptions()),
      child: const _PillReminderView(),
    );
  }
}

class _PillReminderView extends StatelessWidget {
  const _PillReminderView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(app_colors.primaryColor)),
        title: const Text(
          "Pill Reminder",
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(app_colors.primaryColor),
          ),
        ),
        actions: [
          BlocBuilder<PillBloc, PillState>(
            builder: (context, state) {
              if (state is! PillLoaded || state.pills.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: 'Download PDF',
                icon: const Icon(Icons.download_outlined,
                    color: Color(app_colors.primaryColor)),
                onPressed: () =>
                    PrescriptionPdfService.downloadPrescriptions(state.pills),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<PillBloc, PillState>(
        builder: (context, state) {
          if (state is PillLoading) {
            return const Center(
              child: CircularProgressIndicator(color: app_colors.primary),
            );
          } else if (state is PillLoaded) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Today's Schedule",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "${state.pills.length} Pills",
                        style: const TextStyle(color: app_colors.secondaryText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: state.pills.length,
                      itemBuilder: (context, index) {
                        final pill = state.pills[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: PillCard(
                            index: index,
                            title: pill["title"]!,
                            subtitle: pill["subtitle"]!,
                            time: pill["time"]!,
                            status: pill["status"]!,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          } else if (state is PillError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    "Couldn't load medications. Please try again.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text("No medications found.", style: TextStyle(color: Colors.grey)));
          }
        },
      ),
    );
  }
}

/// =====================
/// CARD
/// =====================
class PillCard extends StatefulWidget {
  final int index;
  final String title;
  final String subtitle;
  final String time;
  final String status;

  const PillCard({
    super.key,
    required this.index,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.status,
  });

  @override
  State<PillCard> createState() => _PillCardState();
}

class _PillCardState extends State<PillCard>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;
  bool isEditMode = false;
  bool routineEnabled = true;
  int? selectedMinutes;
  TimeOfDay selectedTime = const TimeOfDay(hour: 7, minute: 00);

  /// Reliable native time picker → persists the time on the pill and schedules
  /// the daily alarm (handled in PillBloc._onUpdatePillTime), then confirms to
  /// the user. Replaces the old custom analog clock (off-by-one hour bug).
  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      helpText: 'Set reminder time for ${widget.title}',
    );
    if (picked == null || !mounted) return;
    setState(() => selectedTime = picked);
    context.read<PillBloc>().add(
          UpdatePillTime(
            widget.index,
            '${picked.format(context)} • Daily',
            hour: picked.hour,
            minute: picked.minute,
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: app_colors.primary,
        content: Text('Reminder set for ${picked.format(context)} daily'),
      ),
    );
  }

  Color getStatusBg() {
    switch (widget.status) {
      case "Missed":
        return app_colors.missedBg;
      case "Taken":
        return app_colors.takenBg;
      default:
        return app_colors.scheduledBg;
    }
  }

  Color getStatusText() {
    switch (widget.status) {
      case "Missed":
        return app_colors.missedText;
      case "Taken":
        return app_colors.takenText;
      default:
        return app_colors.scheduledText;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: app_colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          /// TOP SECTION
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: app_colors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 16,
                          color: app_colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.time,
                          style: const TextStyle(
                            fontSize: 13,
                            color: app_colors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: getStatusBg(),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      widget.status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: getStatusText(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isEditMode = !isEditMode;
                      });
                    },
                    child: SvgPicture.asset(
                      "assets/icons/edit.svg",
                      height: 18,
                      width: 18,
                      colorFilter: const ColorFilter.mode(
                        app_colors.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          /// BUTTON SECTION
          /// BUTTON SECTION
          if (isEditMode) ...[
            Column(
              children: [
                const SizedBox(height: 12),

                /// ROUTINE ROW
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Set Routine",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Switch(
                      value: routineEnabled,
                      activeThumbColor: app_colors.primary,
                      onChanged: (value) {
                        setState(() => routineEnabled = value);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                /// TIME ROW — shows the reminder time; tap to change.
                InkWell(
                  onTap: routineEnabled ? _pickReminderTime : null,
                  child: Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 16, color: app_colors.primary),
                      const SizedBox(width: 8),
                      Text(
                        selectedTime.format(context),
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        routineEnabled ? '(tap to change)' : '(routine off)',
                        style: const TextStyle(
                            fontSize: 12, color: app_colors.secondaryText),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                /// SET REMINDER TIME
                GestureDetector(
                  onTap: routineEnabled ? _pickReminderTime : null,
                  child: Row(
                    children: [
                      const Icon(Icons.alarm_add, color: app_colors.primary),
                      const SizedBox(width: 6),
                      const Text(
                        "Set Reminder Time",
                        style: TextStyle(
                          color: app_colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// SAVE BUTTON
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isEditMode = false;
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: app_colors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      "Save",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (widget.status == "Taken") ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: app_colors.takenBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Taken ✓",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: app_colors.takenText,
                ),
              ),
            ),
          ] else if (widget.status == "Scheduled") ...[
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: app_colors.scheduledBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "Scheduled",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: app_colors.scheduledText,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _button("Skip", app_colors.skipBg, Colors.red, () {
                  context.read<PillBloc>().add(
                    UpdatePillStatus(widget.index, "Missed"),
                  );
                }),
              ],
            ),
          ] else ...[
            Column(
              children: [
                if (!isExpanded)
                  Row(
                    children: [
                      _button("Take Now", app_colors.primary, Colors.white, () {
                        context.read<PillBloc>().add(
                          UpdatePillStatus(widget.index, "Taken"),
                        );
                      }),
                      const SizedBox(width: 8),
                      _button(
                        "Later",
                        app_colors.laterBg,
                        app_colors.primary,
                        () {
                          setState(() {
                            isExpanded = true;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _button("Skip", app_colors.skipBg, Colors.red, () {
                        context.read<PillBloc>().add(
                          UpdatePillStatus(widget.index, "Missed"),
                        );
                      }),
                    ],
                  )
                else
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isExpanded = false;
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: app_colors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        "Later",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: isExpanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _circleOption("10"),
                              _circleOption("20"),
                              _circleOption("30"),
                            ],
                          ),
                        )
                      : const SizedBox(),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _circleOption(String mins) {
    final int value = int.parse(mins);
    final bool isSelected = selectedMinutes == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMinutes = value;
        });

        Future.delayed(const Duration(milliseconds: 250), () {
          if (!mounted) return;
          setState(() {
            isExpanded = false;
          });
          context.read<PillBloc>().add(
            UpdatePillStatus(widget.index, "Scheduled"),
          );
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 75,
        width: 75,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? app_colors.primary : app_colors.laterBg,
          border: Border.all(color: app_colors.primary, width: 2),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              mins,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : app_colors.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              "mins",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : app_colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _button(String text, Color bg, Color textColor, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// =====================
/// ADD NEW EVENT SHEET
/// =====================

class AddNewEventSheet extends StatefulWidget {
  final TimeOfDay initialTime;
  final Function(TimeOfDay) onTimeSelected;

  const AddNewEventSheet({
    super.key,
    required this.initialTime,
    required this.onTimeSelected,
  });

  @override
  State<AddNewEventSheet> createState() => _AddNewEventSheetState();
}

class _AddNewEventSheetState extends State<AddNewEventSheet> {
  final TextEditingController eventController = TextEditingController();

  late int hour;
  late int minute;
  bool isAM = true;
  bool selectingHour = true;

  @override
  void initState() {
    super.initState();
    hour = widget.initialTime.hourOfPeriod == 0
        ? 12
        : widget.initialTime.hourOfPeriod;
    minute = widget.initialTime.minute;
    isAM = widget.initialTime.period == DayPeriod.am;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Center(
      child: Container(
        width: screenWidth * 0.9,
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.zero,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// HEADER STRIP
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF4F4F4),
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: const Center(
                child: Text(
                  "ADD NEW EVENT",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  /// EVENT INPUT
                  TextField(
                    controller: eventController,
                    decoration: InputDecoration(
                      hintText: "Add event name (eg. bedtime, workout)",
                      hintStyle: const TextStyle(fontSize: 13),
                      filled: true,
                      fillColor: const Color(0xFFF1F1F1),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  /// ✅ INNER WHITE CARD (STARTS RIGHT BELOW INPUT)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        /// SELECT TIME
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "SELECT TIME",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                              letterSpacing: 1,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        /// TIME DISPLAY
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _timeBox(
                              hour,
                              selected: selectingHour,
                              isHour: true,
                            ),
                            const SizedBox(width: 6),
                            const Text(":", style: TextStyle(fontSize: 26)),
                            const SizedBox(width: 6),
                            _timeBox(
                              minute,
                              selected: !selectingHour,
                              isHour: false,
                            ),
                            const SizedBox(width: 14),
                            Column(
                              children: [
                                _ampmButton("AM", isAM),
                                const SizedBox(height: 6),
                                _ampmButton("PM", !isAM),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        /// CLOCK
                        SizedBox(
                          height: (screenWidth * 0.9 - 32).clamp(180.0, 280.0),
                          width: (screenWidth * 0.9 - 32).clamp(180.0, 280.0),
                          child: AnalogClockDial(
                            selectingHour: selectingHour,
                            selectedHour: hour,
                            selectedMinute: minute,
                            onHourChanged: (h) {
                              setState(() {
                                hour = h;
                              });
                            },
                            onMinuteChanged: (m) {
                              setState(() {
                                minute = m;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const SizedBox(height: 10),

                  /// ACTION BUTTONS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "CANCEL",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          int finalHour = hour % 12;
                          if (!isAM) finalHour += 12;

                          widget.onTimeSelected(
                            TimeOfDay(hour: finalHour, minute: minute),
                          );

                          Navigator.pop(context);
                        },
                        child: const Text(
                          "OK",
                          style: TextStyle(color: Colors.teal),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeBox(int value, {required bool selected, required bool isHour}) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectingHour = isHour;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFAEDAD7) : const Color(0xFFE6F0EF),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _ampmButton(String text, bool selected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isAM = text == "AM";
        });
      },
      child: Container(
        width: 45,
        padding: const EdgeInsets.symmetric(vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF009688) : const Color(0xFFE0E0E0),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: selected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}

/// =====================
/// ANALOG CLOCK DIAL
/// =====================
class AnalogClockDial extends StatelessWidget {
  final bool selectingHour;
  final int selectedHour;
  final int selectedMinute;
  final Function(int) onHourChanged;
  final Function(int) onMinuteChanged;

  const AnalogClockDial({
    super.key,
    required this.selectingHour,
    required this.selectedHour,
    required this.selectedMinute,
    required this.onHourChanged,
    required this.onMinuteChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;

        final numberRadius = size.width * 0.40;
        final handRadius = size.width * 0.32;

        return GestureDetector(
          onPanStart: (d) => _handleTouch(d.localPosition, size),
          onPanUpdate: (d) => _handleTouch(d.localPosition, size),
          child: Stack(
            alignment: Alignment.center,
            children: [
              /// Background Circle
              Container(
                width: size.width,
                height: size.width,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF1F1F1),
                ),
              ),

              /// Numbers (Hour + Minute)
              ...List.generate(12, (index) {
                final angle = (2 * pi / 12) * index - pi / 2;

                final displayNumber = selectingHour
                    ? (index == 0 ? 12 : index)
                    : (index * 5);

                return Transform.translate(
                  offset: Offset(
                    numberRadius * cos(angle),
                    numberRadius * sin(angle),
                  ),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Center(
                      child: Text(
                        "$displayNumber",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black, // ← STEP 5 HERE
                        ),
                      ),
                    ),
                  ),
                );
              }),

              /// Hand
              CustomPaint(
                size: size,
                painter: _HandPainter(
                  selectingHour ? (selectedHour - 1) : (selectedMinute ~/ 5),
                  handRadius,
                ),
              ),

              /// Center Dot
              Container(
                height: 6,
                width: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF0E8C7E),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleTouch(Offset position, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final dx = position.dx - center.dx;
    final dy = position.dy - center.dy;

    double angle = atan2(dy, dx) * 180 / pi + 90;
    if (angle < 0) angle += 360;

    int index = (angle / 30).round() % 12;

    if (selectingHour) {
      int hour = index == 0 ? 12 : index;
      onHourChanged(hour);
    } else {
      onMinuteChanged(index * 5);
    }
  }
}

class _HandPainter extends CustomPainter {
  final int index;
  final double radius;

  _HandPainter(this.index, this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final radians = (index * 30) * pi / 180 - pi / 2;

    final end = Offset(
      center.dx + radius * cos(radians),
      center.dy + radius * sin(radians),
    );

    final linePaint = Paint()
      ..color = const Color(0xFF0E8C7E)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(center, end, linePaint);

    final circlePaint = Paint()..color = const Color(0xFF0E8C7E);

    canvas.drawCircle(end, 12, circlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
