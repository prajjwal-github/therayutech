import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/utils/colors.dart';

class SelectedDateTimePriceWidget extends StatelessWidget {
  final DateTime selectedDate;
  final DateTime selectedTime;
  final double price;

  const SelectedDateTimePriceWidget({
    super.key,
    required this.selectedDate,
    required this.selectedTime,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildCommonCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Selected Date",
                    style: TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(0xFF5A5A5A),
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      letterSpacing: -0.32,
                    ),
                  ),
                  Text(
                    DateFormat('MMMM dd, yyyy').format(selectedDate),
                    style: const TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(primaryColor),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      letterSpacing: -0.32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Selected Time",
                    style: TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(0xFF5A5A5A),
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      letterSpacing: -0.32,
                    ),
                  ),
                  Text(
                    DateFormat('hh : mm a').format(selectedTime),
                    style: const TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(primaryColor),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      letterSpacing: -0.32,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildCommonCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Subtotal",
                    style: TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(0xFF5A5A5A),
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      letterSpacing: -0.32,
                    ),
                  ),
                  Text(
                    "₹ $price",
                    style: const TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(primaryColor),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      letterSpacing: -0.32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Tax",
                    style: TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(0xFF5A5A5A),
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      letterSpacing: -0.32,
                    ),
                  ),
                  Text(
                    "₹15.00",
                    style: const TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(primaryColor),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      letterSpacing: -0.32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Divider(color: Color(0xFFD9D9D9), thickness: 1),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total",
                    style: TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(0xFF5A5A5A),
                      fontWeight: FontWeight.w500,
                      fontSize: 18,
                      letterSpacing: -0.32,
                    ),
                  ),
                  Text(
                    "₹${price + 15}",
                    style: const TextStyle(
                      fontFamily: "PoppinsRegular",
                      color: Color(primaryColor),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      letterSpacing: -0.32,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommonCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 18,
            spreadRadius: 0,
            color: const Color(0xFF000000).withAlpha(25),
          ),
        ],
      ),
      child: child,
    );
  }
}
