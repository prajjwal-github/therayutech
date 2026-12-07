import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/components/dialogs/appointment_book_success_dialog.dart';
import 'package:therayu_user/components/selected_date_time_price_widget.dart';
import 'package:therayu_user/components/textfields/credit_card_option_text_field.dart';
import 'package:therayu_user/utils/colors.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expirationController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expirationController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _onPay() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => isLoading = true);
      await Future.delayed(Duration(seconds: 3));
      if (!mounted) return;
      showAnimatedSuccessDialog(context);
      setState(() => isLoading = false);
    }
  }

  String? validateCardNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Required";
    }

    final number = value.replaceAll(" ", "");

    if (number.length < 12) return "Too short";

    // Luhn algorithm
    int sum = 0;
    bool alt = false;

    for (int i = number.length - 1; i >= 0; i--) {
      int digit = int.parse(number[i]);

      if (alt) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }

      sum += digit;
      alt = !alt;
    }

    if (sum % 10 != 0) return "Invalid number";

    return null;
  }

  String? validateExpiry(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Required";
    }

    if (!RegExp(r"^(0[1-9]|1[0-2])\/\d{2}$").hasMatch(value)) {
      return "MM/YY";
    }

    final parts = value.split("/");
    final month = int.parse(parts[0]);
    final year = int.parse("20${parts[1]}");

    final now = DateTime.now();
    final expiry = DateTime(year, month + 1);

    if (expiry.isBefore(DateTime(now.year, now.month))) {
      return "Expired";
    }

    return null;
  }

  String? validateCVV(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Required";
    }

    if (!RegExp(r"^\d{3,4}$").hasMatch(value)) {
      return "Invalid";
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Book Appointment",
          style: TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontWeight: FontWeight.w700,
            fontSize: 16,
            letterSpacing: -0.32,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectedDateTimePriceWidget(
                selectedDate: DateTime.now(),
                selectedTime: DateTime.now(),
                price: 200.00,
              ),
              const SizedBox(height: 16),
              const Text(
                "Payment Option",
                style: TextStyle(
                  fontFamily: "PoppinsRegular",
                  color: Color(primaryColor),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  letterSpacing: -0.32,
                ),
              ),
              const SizedBox(height: 8),
              _buildCustomCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Suggested for you',
                            style: TextStyle(
                              fontFamily: "PoppinsRegular",
                              color: Color(primaryColor),
                              fontWeight: FontWeight.w400,
                              fontSize: 12,
                              letterSpacing: 0,
                            ),
                          ),
                          Image.asset(
                            'assets/images/visa_image.png',
                            height: 12,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      CreditCardOptionTextField(
                        label: "Credit Card",
                        hintText: '**** **** **** 6483',
                        controller: _cardNumberController,
                        keyboardType: TextInputType.number,
                        validator: validateCardNumber,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: CreditCardOptionTextField(
                              label: 'Expiration',
                              hintText: 'MM/YY',
                              controller: _expirationController,
                              keyboardType: TextInputType.datetime,
                              validator: validateExpiry,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: CreditCardOptionTextField(
                              label: 'CVV / CVC',
                              hintText: 'CVV / CVC',
                              controller: _cvvController,
                              suffixIcon: const Icon(
                                Icons.info_outlined,
                                size: 20,
                              ),
                              validator: validateCVV,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'More Payment Options',
                style: TextStyle(
                  fontFamily: "PoppinsRegular",
                  color: Color(primaryColor),
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 8),
              _buildCustomCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 40,
                          width: 40,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9D9D9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Image.asset('assets/images/gpay_image.png'),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'UPI',
                          style: TextStyle(
                            fontFamily: "PoppinsRegular",
                            color: Color(primaryColor),
                            fontWeight: FontWeight.w400,
                            fontSize: 16,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.navigate_next_outlined,
                      color: const Color(activeColor),
                      size: 24,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _buildCustomCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 40,
                          width: 40,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9D9D9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: SvgPicture.asset('assets/icons/card_icon.svg'),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Credit / Debit Card',
                          style: TextStyle(
                            fontFamily: "PoppinsRegular",
                            color: Color(primaryColor),
                            fontWeight: FontWeight.w400,
                            fontSize: 16,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.navigate_next_outlined,
                      color: const Color(activeColor),
                      size: 24,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: isLoading ? null : _onPay,
                  style: FilledButton.styleFrom(
                    foregroundColor: const Color(0xFFFFFFFF),
                    backgroundColor: const Color(secondaryColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    minimumSize: Size(0, 48),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    isLoading ? "Processing..." : "Pay Now",
                    style: TextStyle(
                      fontFamily: "PoppinsRegular",
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 18,
            spreadRadius: 0,
            color: const Color(primaryColor).withAlpha(23),
          ),
        ],
      ),
      child: child,
    );
  }

  void showAnimatedSuccessDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Success Dialog',
      barrierColor: const Color(0xFFD9D9D9).withAlpha(175),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim1, curve: Curves.easeOut)),
          child: FadeTransition(
            opacity: anim1,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SuccessDialogContent(animation: anim1),
            ),
          ),
        );
      },
    );
  }
}
