import 'package:flutter/material.dart';
import 'package:razorpay_web/razorpay_web.dart';
import 'package:therayu_user/models/yoga_models.dart';
import 'package:therayu_user/services/yoga_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// Route expects arguments:
///   {'sessionId': int, 'userId': int, 'selectedDate': DateTime?, 'selectedSlot': String?}
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // Replace with your Razorpay test key from https://dashboard.razorpay.com/
  // static const String _razorpayTestKey = 'rzp_test_RzquguNmt2Rnbv';
    static const String _razorpayTestKey = 'rzp_live_TgaEktA2y1zKQr';


  final _api = YogaApiService();
  late final Razorpay _razorpay;

  SessionDetailsModel? _session;
  bool _isLoadingDetails = true;
  bool _isEnrolling = false;

  late int _sessionId;
  late int _userId;
  DateTime? _selectedDate;
  String? _selectedSlot;

  // Payment method: 0=UPI, 1=Credit/Debit, 2=Net Banking
  int _paymentMethod = 0;
  int _upiOption = 0; // 0=PhonePe, 1=GPay, 2=Paytm

  String? _appliedCoupon;
  double _discount = 0;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _showCouponSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CouponSheet(
        onApply: (code, discount) {
          setState(() {
            _appliedCoupon = code;
            _discount = discount;
          });
        },
      ),
    );
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _sessionId = args?['sessionId'] as int? ?? 0;
    _userId = args?['userId'] as int? ?? 0;
    _selectedDate = args?['selectedDate'] as DateTime?;
    _selectedSlot = args?['selectedSlot'] as String?;
    _loadSessionDetails();
  }

  Future<void> _loadSessionDetails() async {
    setState(() {
      _isLoadingDetails = true;
    });
    try {
      final data = await _api.getSessionDetails(_sessionId);
      if (mounted) setState(() => _session = data);
    } catch (_) {
      // error shown via _buildError widget
    } finally {
      if (mounted) setState(() => _isLoadingDetails = false);
    }
  }

  void _onPayPressed() {
    if (_isEnrolling || _session == null) return;
    setState(() => _isEnrolling = true);
    final payableAmount = (_session!.price - _discount).clamp(0, _session!.price);
    final options = {
      'key': _razorpayTestKey,
      'amount': (payableAmount * 100).toInt(), // Razorpay expects amount in paise
      'name': 'Therayu',
      'description': _session!.sessionTitle,
      'prefill': {'contact': '', 'email': ''},
    };
    _razorpay.open(options);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (mounted) setState(() => _isEnrolling = false);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _isEnrolling = false);
    if (response.code != Razorpay.PAYMENT_CANCELLED) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Payment failed. Please try again.'),
        backgroundColor: Colors.red,
      ));
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (!mounted) return;
    try {
      final result = await _api.enrollToSession(
        _userId,
        _sessionId,
        razorpayPayload: {
          'razorpay_payment_id': response.paymentId ?? '',
          'razorpay_order_id': response.orderId ?? '',
          'razorpay_signature': response.signature ?? '',
        },
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        'enrollment_success',
        (route) => route.settings.name == 'yoga_main',
        arguments: {
          'message': result.message,
          'transactionId': result.transactionId,
          'sessionId': result.sessionId,
          'sessionTitle': _session?.sessionTitle ?? '',
          'selectedDate': _selectedDate,
          'selectedSlot': _selectedSlot,
        },
      );
    } on YogaApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.message),
        backgroundColor: e.message.toLowerCase().contains('already enrolled')
            ? Colors.orange
            : Colors.red,
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Payment received but enrollment failed. Please contact support."),
        backgroundColor: Colors.orange,
      ));
    } finally {
      if (mounted) setState(() => _isEnrolling = false);
    }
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
      body: _isLoadingDetails
          ? const Center(child: CircularProgressIndicator())
          : _session == null
              ? _buildError()
              : _buildContent(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 40),
          const SizedBox(height: 12),
          const Text("Couldn't load session details. Please try again.",
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton(
              onPressed: _loadSessionDetails, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final session = _session!;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Booking summary card
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: const Color(secondaryColor)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.self_improvement_rounded,
                                color: Color(secondaryColor), size: 26),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  session.sessionTitle,
                                  style: const TextStyle(
                                    fontFamily: 'PoppinsRegular',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: Color(primaryColor),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'By ${session.instructorFullName ?? "Instructor"}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      if (_selectedDate != null || _selectedSlot != null) ...[
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                size: 14, color: Color(secondaryColor)),
                            const SizedBox(width: 6),
                            Text(
                              _selectedDate != null
                                  ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                      '${_selectedSlot != null ? '  •  $_selectedSlot' : ''}'
                                  : (_selectedSlot ?? ''),
                              style: const TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(primaryColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Tag(session.difficultyLevel),
                          _Tag(session.sessionType),
                          _Tag(session.readableDuration),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Payment method
                const Text(
                  'Payment Method',
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Color(primaryColor),
                  ),
                ),
                const SizedBox(height: 10),

                _PaymentMethodTile(
                  icon: Icons.phone_android_rounded,
                  iconColor: Colors.deepPurple,
                  title: 'UPI',
                  subtitle: 'PhonePe, Google Pay, Paytm',
                  selected: _paymentMethod == 0,
                  onTap: () => setState(() => _paymentMethod = 0),
                  expandedChild: _paymentMethod == 0
                      ? _buildUpiOptions()
                      : null,
                ),
                const SizedBox(height: 10),
                _PaymentMethodTile(
                  icon: Icons.credit_card_rounded,
                  iconColor: const Color(activeColor),
                  title: 'Credit / Debit Card',
                  subtitle: 'Visa, Mastercard, RuPay',
                  selected: _paymentMethod == 1,
                  onTap: () => setState(() => _paymentMethod = 1),
                  expandedChild: _paymentMethod == 1
                      ? _buildCardForm()
                      : null,
                ),
                const SizedBox(height: 10),
                _PaymentMethodTile(
                  icon: Icons.account_balance_outlined,
                  iconColor: Colors.teal,
                  title: 'Net Banking',
                  subtitle: 'All major banks supported',
                  selected: _paymentMethod == 2,
                  onTap: () => setState(() => _paymentMethod = 2),
                ),
                const SizedBox(height: 16),

                // Promo / coupon
                GestureDetector(
                  onTap: _showCouponSheet,
                  child: _SectionCard(
                    child: Row(
                      children: [
                        const Icon(Icons.local_offer_outlined,
                            color: Color(secondaryColor), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _appliedCoupon != null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _appliedCoupon!,
                                      style: const TextStyle(
                                        fontFamily: 'PoppinsRegular',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: Color(secondaryColor),
                                      ),
                                    ),
                                    Text(
                                      '₹${_discount.toStringAsFixed(0)} discount applied',
                                      style: TextStyle(
                                        fontFamily: 'PoppinsRegular',
                                        fontSize: 11,
                                        color: Colors.green.shade600,
                                      ),
                                    ),
                                  ],
                                )
                              : const Text(
                                  'Apply Coupon',
                                  style: TextStyle(
                                    fontFamily: 'PoppinsRegular',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Color(primaryColor),
                                  ),
                                ),
                        ),
                        if (_appliedCoupon != null)
                          GestureDetector(
                            onTap: () => setState(() {
                              _appliedCoupon = null;
                              _discount = 0;
                            }),
                            child: const Icon(Icons.close,
                                color: Colors.red, size: 18),
                          )
                        else
                          Icon(Icons.chevron_right,
                              color: Colors.grey.shade400, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),

        // Price + pay button bottom bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Total Amount',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                  if (_discount > 0)
                    Text(
                      '₹${session.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  Text(
                    '₹${(session.price - _discount).clamp(0, session.price).toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: Color(primaryColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: _isEnrolling ? null : () => _onPayPressed(),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(secondaryColor),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: _isEnrolling
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text(
                            'Pay & Enroll',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUpiOptions() {
    const options = [
      {'label': 'PhonePe', 'icon': Icons.phone_android},
      {'label': 'Google Pay', 'icon': Icons.g_mobiledata},
      {'label': 'Paytm', 'icon': Icons.payment},
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: List.generate(options.length, (i) {
          final selected = _upiOption == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _upiOption = i),
              child: Container(
                margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(secondaryColor).withValues(alpha: 0.1)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected
                        ? const Color(secondaryColor)
                        : const Color(0xFFE0E0E0),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(options[i]['icon'] as IconData,
                        size: 22, color: const Color(secondaryColor)),
                    const SizedBox(height: 4),
                    Text(
                      options[i]['label'] as String,
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? const Color(secondaryColor)
                            : const Color(primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCardForm() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          _CardField(hint: 'Card Number', icon: Icons.credit_card),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _CardField(hint: 'MM / YY', icon: null)),
              const SizedBox(width: 10),
              Expanded(child: _CardField(hint: 'CVV', icon: null)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Reusable widgets ──────────────────────────────────────────────────────────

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
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'PoppinsRegular',
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Color(primaryColor),
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? expandedChild;

  const _PaymentMethodTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.expandedChild,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(secondaryColor) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(primaryColor),
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected
                      ? const Color(secondaryColor)
                      : Colors.grey.shade400,
                  size: 20,
                ),
              ],
            ),
            ?expandedChild,
          ],
        ),
      ),
    );
  }
}

// ── Coupon Bottom Sheet ───────────────────────────────────────────────────────

class _CouponSheet extends StatefulWidget {
  final void Function(String code, double discount) onApply;
  const _CouponSheet({required this.onApply});

  @override
  State<_CouponSheet> createState() => _CouponSheetState();
}

class _CouponSheetState extends State<_CouponSheet> {
  final _controller = TextEditingController();
  String? _error;

  static const Map<String, double> _validCoupons = {
    'YOGA10': 180,
    'FIRST20': 360,
    'THERAYU': 250,
  };

  void _apply() {
    final code = _controller.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _error = 'Please enter a coupon code');
      return;
    }
    final discount = _validCoupons[code];
    if (discount == null) {
      setState(() => _error = 'Invalid coupon code');
    } else {
      widget.onApply(code, discount);
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Apply Coupon',
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try: YOGA10 • FIRST20 • THERAYU',
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 11,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: InputDecoration(
                    hintText: 'Enter coupon code',
                    errorText: _error,
                    filled: true,
                    fillColor: const Color(0xFFF5F7F9),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: _apply,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(secondaryColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  child: const Text(
                    'Apply',
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardField extends StatelessWidget {
  final String hint;
  final IconData? icon;
  const _CardField({required this.hint, required this.icon});

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        prefixIcon:
            icon != null ? Icon(icon, size: 18, color: Colors.grey) : null,
        filled: true,
        fillColor: const Color(0xFFF5F7F9),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
