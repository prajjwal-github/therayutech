import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/utils/colors.dart';

class SelectDateAndTimeWidget extends StatefulWidget {
  final Function(DateTime selectedDate, String selectedTime)?
  onAppointmentSelected;
  final List<String> availableTimeSlots;

  const SelectDateAndTimeWidget({
    super.key,
    this.onAppointmentSelected,
    this.availableTimeSlots = const [
      '09:00 AM',
      '09:30 AM',
      '10:00 AM',
      '10:30 AM',
      '11:00 AM',
      '11:30 AM',
      '3:00 PM',
      '3:30 PM',
      '4:00 PM',
      '4:30 PM',
      '5:00 PM',
      '5:30 PM',
    ],
  });

  @override
  State<SelectDateAndTimeWidget> createState() =>
      _SelectDateAndTimeWidgetState();
}

class _SelectDateAndTimeWidgetState extends State<SelectDateAndTimeWidget> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  DateTime _currentMonth = DateTime.now();

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
  }

  List<DateTime> _getDaysInMonth() {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);

    List<DateTime> days = [];

    // Add empty spaces for days before the first day of month
    for (int i = 0; i < firstDay.weekday % 7; i++) {
      days.add(DateTime(0));
    }

    // Add all days of the month
    for (int i = 1; i <= lastDay.day; i++) {
      days.add(DateTime(_currentMonth.year, _currentMonth.month, i));
    }

    return days;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  bool _isPastDate(DateTime date) {
    final now = DateTime.now();
    return date.isBefore(DateTime(now.year, now.month, now.day));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateSelector(),
        const SizedBox(height: 16),
        _buildTimeSelector(),
      ],
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Date',
          style: TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Month Navigation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.navigate_before_rounded),
                    onPressed: _previousMonth,
                    color: const Color(primaryColor),
                  ),
                  Text(
                    DateFormat('MMMM yyyy').format(_currentMonth),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(primaryColor),
                      letterSpacing: 0,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.navigate_next_rounded),
                    onPressed: _nextMonth,
                    color: const Color(primaryColor),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Weekday Headers
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                    .map(
                      (day) => SizedBox(
                        width: 40,
                        child: Center(
                          child: Text(
                            day,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(primaryColor),
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),

              // Calendar Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: _getDaysInMonth().length,
                itemBuilder: (context, index) {
                  final date = _getDaysInMonth()[index];
                  if (date.year == 0) {
                    return const SizedBox();
                  }

                  final isSelected = _isSameDay(date, _selectedDate);
                  final isPast = _isPastDate(date);
                  final isToday = _isSameDay(date, DateTime.now());

                  return InkWell(
                    onTap: isPast
                        ? null
                        : () {
                            setState(() {
                              _selectedDate = date;
                              if (_selectedTime != null) {
                                widget.onAppointmentSelected?.call(
                                  _selectedDate,
                                  _selectedTime!,
                                );
                              }
                            });
                          },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(activeColor)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: isToday && !isSelected
                            ? Border.all(
                                color: const Color(activeColor),
                                width: 2,
                              )
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isPast
                                ? const Color(0xFFC2C2C2)
                                : isSelected
                                ? const Color(0xFFFFFFFF)
                                : const Color(primaryColor),
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Time',
          style: TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.5,
          ),
          itemCount: widget.availableTimeSlots.length,
          itemBuilder: (context, index) {
            final time = widget.availableTimeSlots[index];
            final isSelected = _selectedTime == time;
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedTime = time;
                  widget.onAppointmentSelected?.call(
                    _selectedDate,
                    _selectedTime!,
                  );
                });
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(activeColor)
                      : const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    time,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? const Color(0xFFFFFFFF)
                          : const Color(0xFF6B7280),
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
