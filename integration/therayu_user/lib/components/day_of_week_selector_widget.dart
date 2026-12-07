import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';



class DayOfWeekSelector extends StatefulWidget {
  final int initialSelectedIndex;
  final ValueChanged<String>? onDaySelected;

  const DayOfWeekSelector({
    super.key,
    this.initialSelectedIndex = 0,
    this.onDaySelected,
  });

  @override
  State<DayOfWeekSelector> createState() => _DayOfWeekSelectorState();
}

class _DayOfWeekSelectorState extends State<DayOfWeekSelector> {
  late int _selectedIndex;

  static const _days = [
    _Day(number: 1, label: 'SUN'),
    _Day(number: 2, label: 'MON'),
    _Day(number: 3, label: 'TUE'),
    _Day(number: 4, label: 'WED'),
    _Day(number: 5, label: 'THU'),
    _Day(number: 6, label: 'FRI'),
    _Day(number: 7, label: 'SAT'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialSelectedIndex;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_days.length, (index) {
          return _DayTile(
            day: _days[index],
            isSelected: index == _selectedIndex,
            onTap: () {
              setState(() => _selectedIndex = index);
              widget.onDaySelected?.call(_days[_selectedIndex].label);
            },
          );
        }),
      ),
    );
  }
}

class _Day {
  final int number;
  final String label;
  const _Day({required this.number, required this.label});
}

class _DayTile extends StatelessWidget {
  final _Day day;
  final bool isSelected;
  final VoidCallback onTap;

  static const _activeColor = Color(0xFFFFBB39);
  static final _inactiveBg = const Color(0xFFFFBB39).withAlpha(38);

  const _DayTile({
    required this.day,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          border: BoxBorder.all(
            color: isSelected ? _activeColor : Colors.transparent,
          ),
          color: isSelected ? _inactiveBg : Colors.transparent,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? _activeColor : _inactiveBg,
              ),
              alignment: Alignment.center,
              child: Text(
                '${day.number}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF3A3A3A),
                ),
              ),
            ),

            const SizedBox(height: 6),

            Text(
              day.label,
              style: const TextStyle(
                fontFamily: "Poppins",
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.68,
                color: Color(primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
