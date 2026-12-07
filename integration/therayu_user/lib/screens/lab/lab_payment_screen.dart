import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/lab/lab_bloc.dart';
import 'package:therayu_user/blocs/lab/lab_event.dart';
import 'package:therayu_user/blocs/lab/lab_state.dart';
import 'package:therayu_user/components/textfields/credit_card_option_text_field.dart';
import 'package:therayu_user/models/lab/lab_model.dart';
import 'package:therayu_user/models/lab/lab_test_model.dart';
import 'package:therayu_user/utils/colors.dart';

class LabPaymentScreen extends StatefulWidget {
  const LabPaymentScreen({super.key});

  @override
  State<LabPaymentScreen> createState() => _LabPaymentScreenState();
}

class _LabPaymentScreenState extends State<LabPaymentScreen> {
  LabModel? _lab;
  List<LabTestModel> _selectedTests = [];
  String _visitType = 'home';
  DateTime? _date;
  String? _time;
  double _subtotal = 0;

  static const double _taxRate = 0.075; // 7.5% tax

  final _cardController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _selectedPayment = 'card'; // 'card' | 'upi'

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _lab = args?['lab'] as LabModel?;
    _selectedTests =
        List<LabTestModel>.from(args?['selectedTests'] as List? ?? []);
    _visitType = args?['visitType'] as String? ?? 'home';
    _date = args?['date'] as DateTime?;
    _time = args?['time'] as String?;
    _subtotal = (args?['total'] as double?) ?? 0;
  }

  @override
  void dispose() {
    _cardController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  double get _tax => _subtotal * _taxRate;
  double get _total => _subtotal + _tax;

  String _formatDate(DateTime? d) {
    if (d == null) return '—';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  String? _validateCard(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = v.replaceAll(' ', '');
    if (n.length < 12) return 'Too short';
    int sum = 0;
    bool alt = false;
    for (int i = n.length - 1; i >= 0; i--) {
      int d = int.parse(n[i]);
      if (alt) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      alt = !alt;
    }
    return sum % 10 != 0 ? 'Invalid number' : null;
  }

  String? _validateExpiry(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (!RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(v)) return 'MM/YY';
    final parts = v.split('/');
    final year = int.parse('20${parts[1]}');
    final month = int.parse(parts[0]);
    if (DateTime(year, month + 1).isBefore(DateTime.now())) return 'Expired';
    return null;
  }

  String? _validateCvv(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (!RegExp(r'^\d{3,4}$').hasMatch(v)) return 'Invalid';
    return null;
  }

  void _onConfirm(BuildContext context) {
    if (_selectedPayment == 'card') {
      if (!(_formKey.currentState?.validate() ?? false)) return;
    }

    if (_lab == null || _date == null || _time == null) return;

    // Parse time string into DateTime
    DateTime visitTime = _date!;
    try {
      final timeStr = _time!;
      final isPM = timeStr.contains('PM');
      final parts = timeStr
          .replaceAll(' AM', '')
          .replaceAll(' PM', '')
          .split(':');
      int hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      if (isPM && hour != 12) hour += 12;
      if (!isPM && hour == 12) hour = 0;
      visitTime = DateTime(
          _date!.year, _date!.month, _date!.day, hour, minute);
    } catch (e) {
      debugPrint('Time parse error: $e');
    }

    final testNames =
        _selectedTests.map((t) => t.testName).join(', ');
    final description =
        _selectedTests.map((t) => t.description ?? '').join('; ');

    context.read<LabBloc>().add(
          BookLabAppointment(
            labId: _lab!.id,
            testName: testNames,
            description: description.isEmpty ? null : description,
            mode: _visitType == 'home' ? 'HOME' : 'IN_PERSON',
            visitTime: visitTime,
            amount: _total,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LabBloc, LabState>(
      listener: (context, state) {
        if (state is LabBooked) {
          _showSuccess();
        } else if (state is LabBookingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Couldn't complete the booking. Please try again."),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7F9),
        appBar: AppBar(
          title: const Text(
            'Payment',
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
              // ── Summary ──────────────────────────────────────
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Summary',
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SummaryRow(
                      label: 'Select Date',
                      value: _formatDate(_date),
                    ),
                    _SummaryRow(label: 'Select Time', value: _time ?? '—'),
                    _SummaryRow(
                      label: 'Visit Type',
                      value: _visitType == 'home' ? 'Home' : 'In-Person',
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: 'Subtotal',
                      value: '₹${_subtotal.toStringAsFixed(0)}',
                    ),
                    _SummaryRow(
                      label: 'Tax (7.5%)',
                      value: '₹${_tax.toStringAsFixed(0)}',
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(primaryColor),
                          ),
                        ),
                        Text(
                          '₹${_total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(secondaryColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Payment Option ────────────────────────────────
              const Text(
                'Payment Option',
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: Color(primaryColor),
                ),
              ),
              const SizedBox(height: 10),

              // Credit card
              GestureDetector(
                onTap: () => setState(() => _selectedPayment = 'card'),
                child: _Card(
                  highlight: _selectedPayment == 'card',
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
                                fontFamily: 'PoppinsRegular',
                                fontSize: 12,
                                color: Color(primaryColor),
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
                          label: 'Credit Card',
                          hintText: '**** **** **** 6483',
                          controller: _cardController,
                          keyboardType: TextInputType.number,
                          validator:
                              _selectedPayment == 'card' ? _validateCard : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: CreditCardOptionTextField(
                                label: 'Expiration',
                                hintText: 'MM/YY',
                                controller: _expiryController,
                                keyboardType: TextInputType.datetime,
                                validator: _selectedPayment == 'card'
                                    ? _validateExpiry
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CreditCardOptionTextField(
                                label: 'CVV / CVC',
                                hintText: 'CVV / CVC',
                                controller: _cvvController,
                                suffixIcon: const Icon(
                                    Icons.info_outlined,
                                    size: 20),
                                validator: _selectedPayment == 'card'
                                    ? _validateCvv
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // More payment options label
              const Text(
                'More Payment Options',
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 12,
                  color: Color(primaryColor),
                ),
              ),
              const SizedBox(height: 8),

              // UPI
              GestureDetector(
                onTap: () => setState(() => _selectedPayment = 'upi'),
                child: _Card(
                  highlight: _selectedPayment == 'upi',
                  child: Row(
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
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'UPI',
                          style: TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontWeight: FontWeight.w400,
                            fontSize: 15,
                            color: Color(primaryColor),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.navigate_next,
                        color: Color(activeColor),
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Confirm Booking button
              BlocBuilder<LabBloc, LabState>(
                builder: (context, state) {
                  final isLoading = state is LabBookingInProgress;
                  return SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: isLoading ? null : () => _onConfirm(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(secondaryColor),
                        disabledBackgroundColor:
                            const Color(secondaryColor).withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Text(
                              'Confirm Booking',
                              style: TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccess() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Success',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (ctx, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOut),
          child: AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  height: 72,
                  width: 72,
                  decoration: BoxDecoration(
                    color: const Color(secondaryColor).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle,
                      color: Color(secondaryColor), size: 44),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Booking Confirmed!',
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Color(primaryColor),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your lab appointment has been booked successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      // Pop back to category screen
                      Navigator.of(context)
                          .popUntil((r) => r.settings.name == 'lab_category' || r.isFirst);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(secondaryColor),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  final bool highlight;

  const _Card({required this.child, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: highlight
            ? Border.all(color: const Color(secondaryColor), width: 1.5)
            : null,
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13, color: Colors.grey)),
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(primaryColor))),
        ],
      ),
    );
  }
}
