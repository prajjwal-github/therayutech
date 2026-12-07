import 'package:flutter/material.dart';

class ScheduleScreenChoiceChip extends StatefulWidget {
  const ScheduleScreenChoiceChip({super.key});

  @override
  State<ScheduleScreenChoiceChip> createState() =>
      _ScheduleScreenChoiceChipState();
}

class _ScheduleScreenChoiceChipState extends State<ScheduleScreenChoiceChip> {
  final _choiceButtons = ["Online", "Offline", "Holiday"];
  int? _value = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(
              width: double.maxFinite,
              height: 800,
              child: ListView.builder(
                padding: EdgeInsets.only(right: 8),
                scrollDirection: Axis.horizontal,
                itemCount: _choiceButtons.length,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return Container(
                    width: 115,
                    height: 27,
                    // decoration: BoxDecoration(),
                    child: ChoiceChip(
                      showCheckmark: false,
                      label: Text(
                        _choiceButtons[index],
                        style: TextStyle(color: Colors.black),
                      ),
                      selected: _value == index,
                      onSelected: (isSelected){
                        setState(() {
                          _value = isSelected ? index : 0;
                        });
                      },
                      selectedColor: Color(0XFF3FA5B1),
                      // elevation: 8,
                      // pressElevation: 16,
                      backgroundColor: const Color(0xFFE0F7FA),
                    ),
                  );
                },
              ),
            ),
            Text('Hello')
          ],
        ),
      ),
    );
  }
}
