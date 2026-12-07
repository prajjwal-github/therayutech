import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

/// Date + time slot picker shown before the payment screen.
/// Route arguments: {'sessionId': int, 'userId': int, 'sessionTitle': String}
class YogaEnrollCalendarScreen extends StatefulWidget {
  const YogaEnrollCalendarScreen({super.key});

  @override
  State<YogaEnrollCalendarScreen> createState() =>
      _YogaEnrollCalendarScreenState();
}

class _YogaEnrollCalendarScreenState extends State<YogaEnrollCalendarScreen> {
  DateTime _focusedMonth = DateTime.now();
  DateTime? _selectedDate;
  int _selectedSlot = -1;

  static const List<String> _slots = [
    '06:00 AM', '07:30 AM', '09:00 AM',
    '11:00 AM', '04:00 PM', '06:30 PM',
  ];

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final sessionId = args?['sessionId'] as int? ?? 0;
    final userId = args?['userId'] as int? ?? 0;
    final sessionTitle = args?['sessionTitle'] as String? ?? 'Yoga Session';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Select Date & Time',
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Session title chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(secondaryColor).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      sessionTitle,
                      style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(secondaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Month navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_monthName(_focusedMonth.month)} ${_focusedMonth.year}',
                        style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Color(primaryColor),
                        ),
                      ),
                      Row(
                        children: [
                          _NavBtn(
                            icon: Icons.chevron_left,
                            onTap: () => setState(() => _focusedMonth =
                                DateTime(_focusedMonth.year,
                                    _focusedMonth.month - 1)),
                          ),
                          const SizedBox(width: 8),
                          _NavBtn(
                            icon: Icons.chevron_right,
                            onTap: () => setState(() => _focusedMonth =
                                DateTime(_focusedMonth.year,
                                    _focusedMonth.month + 1)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Calendar grid
                  _buildCalendar(),
                  const SizedBox(height: 24),

                  // Time slots
                  const Text(
                    'Available Slots',
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(_slots.length, (i) {
                      final selected = _selectedSlot == i;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedSlot = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(secondaryColor)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? const Color(secondaryColor)
                                  : const Color(0xFFE0E0E0),
                            ),
                          ),
                          child: Text(
                            _slots[i],
                            style: TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: selected
                                  ? Colors.white
                                  : const Color(primaryColor),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),

          // Continue button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: (_selectedDate != null && _selectedSlot >= 0)
                    ? () => Navigator.pushNamed(
                          context,
                          'payment',
                          arguments: {
                            'sessionId': sessionId,
                            'userId': userId,
                            'selectedDate': _selectedDate,
                            'selectedSlot': _slots[_selectedSlot],
                          },
                        )
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(secondaryColor),
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  'Continue to Payment',
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final startWeekday = firstDay.weekday % 7; // Sunday = 0

    final today = DateTime.now();
    final cells = <Widget>[];

    // Day-of-week headers
    const headers = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
    for (final h in headers) {
      cells.add(Center(
        child: Text(h,
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            )),
      ));
    }

    // Empty leading cells
    for (var i = 0; i < startWeekday; i++) {
      cells.add(const SizedBox.shrink());
    }

    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_focusedMonth.year, _focusedMonth.month, d);
      final isPast = date.isBefore(DateTime(today.year, today.month, today.day));
      final isSelected = _selectedDate != null &&
          _selectedDate!.year == date.year &&
          _selectedDate!.month == date.month &&
          _selectedDate!.day == date.day;
      final isToday = date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;

      cells.add(GestureDetector(
        onTap: isPast ? null : () => setState(() => _selectedDate = date),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(secondaryColor)
                : isToday
                    ? const Color(secondaryColor).withValues(alpha: 0.12)
                    : null,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$d',
              style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight:
                    isSelected || isToday ? FontWeight.w700 : FontWeight.w400,
                fontSize: 13,
                color: isSelected
                    ? Colors.white
                    : isPast
                        ? Colors.grey.shade400
                        : const Color(primaryColor),
              ),
            ),
          ),
        ),
      ));
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1,
      children: cells,
    );
  }

  String _monthName(int month) {
    const names = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return names[month];
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        width: 32,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE0E0E0)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: const Color(primaryColor)),
      ),
    );
  }
}
