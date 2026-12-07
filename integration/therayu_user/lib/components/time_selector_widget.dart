import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class TimeSelectorWidget extends StatefulWidget {
  final ValueChanged<String>? onTimeSelected;
  const TimeSelectorWidget({super.key, this.onTimeSelected});

  @override
  State<TimeSelectorWidget> createState() => _TimeSelectorWidgetState();
}

class _TimeSelectorWidgetState extends State<TimeSelectorWidget> {
  final List<String> timeSlots = const [
    '09:00',
    '09:30',
    '10:00',
    '10:30',
    '11:00',
    '11:30',
  ];
  late String _selectedTime = timeSlots[0];
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.5,
          ),
          itemCount: timeSlots.length,
          itemBuilder: (context, index) {
            final time = timeSlots[index];
            final isSelected = _selectedTime == time;
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedTime = time;
                  widget.onTimeSelected?.call(
                    "$_selectedTime:00"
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
                    "$time AM",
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
