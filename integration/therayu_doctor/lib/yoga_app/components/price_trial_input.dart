import 'package:flutter/material.dart';

class PriceAndTrialInput extends StatefulWidget {
  final bool showTrialField; // true for Group courses

  const PriceAndTrialInput({super.key, this.showTrialField = true});

  @override
  State<PriceAndTrialInput> createState() => _PriceAndTrialInputState();
}

class _PriceAndTrialInputState extends State<PriceAndTrialInput> {
  String selectedCurrency = "USD";
  String selectedTrialPeriod = "1";
  final TextEditingController priceController = TextEditingController();
  final TextEditingController trialController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Price (₹)",
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            fontFamily: "Poppins",
            color: Color(0xfb646464),
          ),
        ),
        const SizedBox(height: 8),

        // Price Row
        Row(
          children: [
            // Currency dropdown
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(6),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCurrency,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  items: const [
                    DropdownMenuItem(value: "USD", child: Text("USD")),
                    DropdownMenuItem(value: "INR", child: Text("INR")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedCurrency = value!;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(width: 24),

            // Price input
            Expanded(
              child: TextField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: "500.00",
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: Color(0xfb8D75754D)),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Free Trial Session Field (only if showTrialField == true)
        if (widget.showTrialField) ...[
          const Text(
            "No. of free trial Session",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              fontFamily: "Poppins",
              color: Color(0xfb646464),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedTrialPeriod,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    items: const [
                      DropdownMenuItem(value: "1", child: Text("1")),
                      DropdownMenuItem(value: "2", child: Text("2")),
                      DropdownMenuItem(value: "3", child: Text("3")),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedTrialPeriod = value!;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
