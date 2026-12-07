import 'package:flutter/material.dart';
import 'package:therayu_user/models/lab/lab_model.dart';
import 'package:therayu_user/models/lab/lab_test_model.dart';
import 'package:therayu_user/utils/colors.dart';

class LabBookingScreen extends StatefulWidget {
  const LabBookingScreen({super.key});

  @override
  State<LabBookingScreen> createState() => _LabBookingScreenState();
}

class _LabBookingScreenState extends State<LabBookingScreen> {
  LabModel? _lab;
  List<LabTestModel> _selectedTests = [];

  String _visitType = 'home'; // 'home' | 'in_person'
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;

  // Build a 3-column grid of available time slots
  static const List<String> _timeSlots = [
    '7:00 AM',  '8:00 AM',  '9:00 AM',
    '10:00 AM', '11:00 AM', '12:00 PM',
    '1:00 PM',  '2:00 PM',  '3:00 PM',
    '4:00 PM',  '5:00 PM',  '6:00 PM',
    '7:00 PM',  '8:00 PM',  '9:00 PM',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _lab = args?['lab'] as LabModel?;
    _selectedTests =
        List<LabTestModel>.from(args?['selectedTests'] as List? ?? []);
  }

  double get _total =>
      _selectedTests.fold<double>(0, (sum, t) => sum + t.price);

  void _onClickToPay() {
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a time slot.')),
      );
      return;
    }
    Navigator.pushNamed(
      context,
      'lab_payment',
      arguments: {
        'lab': _lab,
        'selectedTests': _selectedTests,
        'visitType': _visitType,
        'date': _selectedDate,
        'time': _selectedTime,
        'total': _total,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: const Text(
          'Book Appointment',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selected tests summary
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected Tests',
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._selectedTests.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.water_drop,
                              size: 14, color: Color(secondaryColor)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t.testName,
                              style: const TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 13,
                                color: Color(primaryColor),
                              ),
                            ),
                          ),
                          Text(
                            '₹${t.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: Color(primaryColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Type of Visit
            _SectionLabel('Type of Visit'),
            const SizedBox(height: 8),
            _SectionCard(
              child: Row(
                children: [
                  _VisitToggle(
                    label: 'Home',
                    icon: Icons.home_outlined,
                    selected: _visitType == 'home',
                    onTap: () => setState(() => _visitType = 'home'),
                  ),
                  const SizedBox(width: 12),
                  _VisitToggle(
                    label: 'In-Person',
                    icon: Icons.local_hospital_outlined,
                    selected: _visitType == 'in_person',
                    onTap: () => setState(() => _visitType = 'in_person'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Address
            _SectionLabel('Address'),
            const SizedBox(height: 8),
            _SectionCard(
              child: Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color:
                          const Color(secondaryColor).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.science_outlined,
                        color: Color(secondaryColor), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _lab?.name ?? 'Lab',
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Color(primaryColor),
                          ),
                        ),
                        if (_lab?.fullAddress.isNotEmpty == true) ...[
                          const SizedBox(height: 2),
                          Text(
                            _lab!.fullAddress,
                            style: TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Select Date
            _SectionLabel('Select Date'),
            const SizedBox(height: 8),
            _SectionCard(
              child: _CalendarWidget(
                selectedDate: _selectedDate,
                onDateSelected: (d) => setState(() => _selectedDate = d),
              ),
            ),
            const SizedBox(height: 16),

            // Select Time
            _SectionLabel('Select Time'),
            const SizedBox(height: 8),
            _SectionCard(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: (MediaQuery.of(context).size.width - 80) / (3 * 44),
                ),
                itemCount: _timeSlots.length,
                itemBuilder: (ctx, i) {
                  final slot = _timeSlots[i];
                  final isSelected = slot == _selectedTime;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTime = slot),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(activeColor)
                            : const Color(0xFFF5F7F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? const Color(activeColor)
                              : Colors.transparent,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        slot,
                        style: TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : const Color(primaryColor),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Click to Pay button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _onClickToPay,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(secondaryColor),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Continue to Payment',
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'PoppinsRegular',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: Color(primaryColor),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(primaryColor).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _VisitToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _VisitToggle({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? const Color(secondaryColor)
                : const Color(0xFFF5F7F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : Colors.grey.shade500,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  color: selected ? Colors.white : const Color(primaryColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Custom Calendar ───────────────────────────────────────────────────────────

class _CalendarWidget extends StatefulWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const _CalendarWidget({
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  State<_CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<_CalendarWidget> {
  late DateTime _viewMonth;

  static const List<String> _weekDays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
  static const List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  void initState() {
    super.initState();
    _viewMonth =
        DateTime(widget.selectedDate.year, widget.selectedDate.month);
  }

  void _prevMonth() {
    setState(() {
      _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(_viewMonth.year, _viewMonth.month, 1);
    final daysInMonth =
        DateTime(_viewMonth.year, _viewMonth.month + 1, 0).day;
    final startWeekday = firstDay.weekday % 7; // 0=Sun
    final today = DateTime.now();

    return Column(
      children: [
        // Month navigation
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: _prevMonth,
              icon: const Icon(Icons.chevron_left, color: Color(primaryColor)),
            ),
            Text(
              '${_months[_viewMonth.month - 1]} ${_viewMonth.year}',
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(primaryColor),
              ),
            ),
            IconButton(
              onPressed: _nextMonth,
              icon: const Icon(Icons.chevron_right, color: Color(primaryColor)),
            ),
          ],
        ),
        // Day headers
        Row(
          children: _weekDays.map((d) {
            return Expanded(
              child: Center(
                child: Text(
                  d,
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade400,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        // Day grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1,
          ),
          itemCount: startWeekday + daysInMonth,
          itemBuilder: (ctx, index) {
            if (index < startWeekday) return const SizedBox.shrink();
            final day = index - startWeekday + 1;
            final date = DateTime(_viewMonth.year, _viewMonth.month, day);
            final isPast = date.isBefore(DateTime(today.year, today.month, today.day));
            final isSelected = date.year == widget.selectedDate.year &&
                date.month == widget.selectedDate.month &&
                date.day == widget.selectedDate.day;

            return GestureDetector(
              onTap: isPast ? null : () => widget.onDateSelected(date),
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? const Color(activeColor) : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$day',
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 13,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected
                        ? Colors.white
                        : isPast
                            ? Colors.grey.shade300
                            : const Color(primaryColor),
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
