import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';
import 'package:therayu_doctor/utils/colors.dart';

class DateSelector extends StatelessWidget {
  final List<DateSlot> availableDates;
  final int selectedIndex;
  final Function(int) onDateSelected;

  const DateSelector({
    super.key,
    required this.availableDates,
    required this.selectedIndex,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(top: 10),
      child: SizedBox(
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: availableDates.length,
          itemBuilder: (context, index) {
            final dateSlot = availableDates[index];
            final isSelected = index == selectedIndex;

            return GestureDetector(
              onTap: () => onDateSelected(index),
              child: Container(
                decoration: isSelected
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(36),
                        border: Border.all(
                          color: Color(secondaryColor),
                          width: 1,
                        ),
                        color: Color.fromRGBO(63, 165, 177, 0.1),
                      )
                    : null,
                width: isSelected ? 46 : 40,
                height: isSelected ? 83 : 60,
                margin: EdgeInsets.only(
                  right: 14,
                  top: isSelected ? 7 : 13,
                  bottom: isSelected ? 7 : 13,
                ),
                child: Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: isSelected ? 3 : 0),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [
                                  Color(secondaryColor),
                                  Color(0xFF6BBBCD),
                                ],
                              )
                            : null,
                        color: isSelected
                            ? null
                            : Color.fromRGBO(63, 165, 177, 0.15),
                        shape: BoxShape.circle,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Color(0x4D26C6DA),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '${dateSlot.date.day}',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: isSelected ? 14 : 12,
                            fontWeight: FontWeight.w400,
                            color: isSelected
                                ? Color(0xFFF5FBFB)
                                : Color(primaryColor),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      dateSlot.dayName,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: isSelected ? 14 : 13,
                        fontWeight: FontWeight.w500,
                        color: Color(primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
