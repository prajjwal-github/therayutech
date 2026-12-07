import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:razorpay_web/razorpay_web.dart';
import 'package:therayu_user/blocs/home/home_bloc.dart';
import 'package:therayu_user/blocs/home/home_event.dart';
import 'package:therayu_user/components/textfields/credit_card_option_text_field.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/appointment/create_appointment_model.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/enums.dart';

class DoctorPaymentScreen extends StatefulWidget {
  final int doctorId;
  final String doctorName;
  final double doctorFee;
  final DateTime slotDateTime;
  final Consultation mode;
  final String dayOfWeek;

  /// In-person visits are paid at the clinic, so they skip the online payment
  /// step and book directly. Online consultations require payment up front.
  final bool requiresPayment;

  const DoctorPaymentScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.doctorFee,
    required this.slotDateTime,
    required this.mode,
    required this.dayOfWeek,
    this.requiresPayment = true,
  });

  @override
  State<DoctorPaymentScreen> createState() => _DoctorPaymentScreenState();
}

class _DoctorPaymentScreenState extends State<DoctorPaymentScreen> {
  static const double _taxRate = 0.075;
  static const bool _testMode = false;

  static const _storage = FlutterSecureStorage();

  final _cardController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _upiController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final Razorpay _razorpay;

  String _selectedPayment = 'card';
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    // In-person visits skip payment — book straight away.
    if (!widget.requiresPayment) {
      _isBooking = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _createAppointmentAndShowSuccess();
      });
    }
  }

  @override
  void dispose() {
    _razorpay.clear();
    _cardController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  double get _subtotal => widget.doctorFee;
  double get _tax => _subtotal * _taxRate;
  // In-person visits are settled at the clinic — nothing collected in-app.
  double get _total => widget.requiresPayment ? _subtotal + _tax : 0.0;

  String get _formattedDate =>
      DateFormat('EEE, dd MMM yyyy').format(widget.slotDateTime);
  String get _formattedTime =>
      DateFormat('hh:mm a').format(widget.slotDateTime);
  String _modeLabel(AppLocalizations t) =>
      widget.mode == Consultation.online ? t.modeOnline : t.modeInPerson;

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

  String? _validateUpi(String? v) {
    if (v == null || v.trim().isEmpty) return 'Enter UPI ID';
    if (!RegExp(r'^[\w.\-+]+@[\w]+$').hasMatch(v.trim())) {
      return 'Invalid UPI ID (e.g. name@upi)';
    }
    return null;
  }

  Future<void> _onConfirm() async {
    if (_isBooking) return;

    // In test mode we collect details in-app; in live mode Razorpay's own
    // secure sheet collects payment, so the in-app form is not validated.
    if (_testMode) {
      if (_selectedPayment == 'card') {
        if (!(_formKey.currentState?.validate() ?? false)) return;
      } else if (_selectedPayment == 'upi') {
        final upiError = _validateUpi(_upiController.text);
        if (upiError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(upiError), backgroundColor: Colors.red),
          );
          return;
        }
      }
      setState(() => _isBooking = true);
      _createAppointmentAndShowSuccess();
      return;
    }

    setState(() => _isBooking = true);
    final mobile = await _storage.read(key: 'mobile') ?? '';
    final options = {
      'key': AppConstant.razorpayKey,
      'amount': (_total * 100).toInt(),
      'currency': 'INR',
      'name': 'Therayu',
      'description': 'Consultation with Dr. ${widget.doctorName}',
      'prefill': {'contact': mobile, 'email': ''},
      'theme': {'color': '#3FA5B1'},
    };
    _razorpay.open(options);
  }

  CreateAppointmentModel _firstModel() => CreateAppointmentModel(
        mode: widget.mode,
        dayOfWeek: widget.dayOfWeek,
        startTime: widget.slotDateTime,
        amount: _total,
        appointmentDateTime: widget.slotDateTime,
      );

  /// Pay-per-session recurring: offer to book the same weekday/time for the
  /// next few weeks. Each extra week is booked as its own appointment (paid at
  /// the session, not now). Fully opt-in.
  Future<void> _offerRecurring(CreateAppointmentModel first) async {
    final t = AppLocalizations.of(context);
    final weeks = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(t.weeklyPlanTitle,
            style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Color(primaryColor))),
        content: Text(
          t.weeklyPlanBody,
          style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 13),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, 1),
              child: Text(t.noThanks)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, 4),
              child: Text(t.weeksCount('4'))),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(secondaryColor)),
            onPressed: () => Navigator.pop(ctx, 6),
            child: Text(t.weeksCount('6')),
          ),
        ],
      ),
    );
    if (weeks == null || weeks <= 1) return;
    try {
      final booked = await AppointmentService().createRecurringAppointments(
        drId: widget.doctorId,
        first: first,
        weeks: weeks,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(secondaryColor),
            content: Text(booked == weeks - 1
                ? t.bookedMoreSessions(booked.toString())
                : t.bookedSomeUnavailable(
                    booked.toString(), (weeks - 1).toString())),
          ),
        );
      }
    } catch (_) {
      // Non-fatal — the first appointment is already booked.
    }
  }

  Future<void> _createAppointmentAndShowSuccess() async {
    try {
      final model = _firstModel();
      await AppointmentService().createAppointment(
        drId: widget.doctorId,
        createAppointmentModel: model,
      );
      if (mounted) {
        await _offerRecurring(model);
        _showSuccess();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).bookingFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (mounted) setState(() => _isBooking = false);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _isBooking = false);
    if (response.code != Razorpay.PAYMENT_CANCELLED) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).paymentFailed),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (!mounted) return;
    try {
      final model = _firstModel();
      await AppointmentService().createAppointment(
        drId: widget.doctorId,
        createAppointmentModel: model,
      );
      if (mounted) {
        await _offerRecurring(model);
        _showSuccess();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(AppLocalizations.of(context).paymentReceivedBookingFailed),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    // In-person visit: no payment UI — just confirm the booking.
    if (!widget.requiresPayment) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F7F9),
        appBar: AppBar(
          title: Text(
            t.bookingTitle,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: Color(primaryColor),
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Color(secondaryColor)),
              const SizedBox(height: 16),
              Text(
                t.confirmingInPerson,
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular', color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text(
          t.paymentTitle,
          style: const TextStyle(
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
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: 16 + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Booking Summary ──────────────────────────────────
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.bookingSummary,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SummaryRow(
                      label: t.tabDoctor,
                      value: t.doctorNamed(widget.doctorName)),
                  _SummaryRow(label: t.reportFieldDate, value: _formattedDate),
                  _SummaryRow(label: t.summaryTime, value: _formattedTime),
                  _SummaryRow(label: t.summaryMode, value: _modeLabel(t)),
                  const Divider(height: 20),
                  _SummaryRow(
                    label: t.consultationFee,
                    value: '₹${_subtotal.toStringAsFixed(0)}',
                  ),
                  _SummaryRow(
                    label: t.taxLabel,
                    value: '₹${_tax.toStringAsFixed(0)}',
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        t.totalLabel,
                        style: const TextStyle(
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

            // ── Live mode: secure gateway notice (Razorpay collects payment) ──
            if (!_testMode)
              _Card(
                child: Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: const Color(secondaryColor).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.lock_outline_rounded,
                          color: Color(secondaryColor), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.securePayment,
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Color(primaryColor),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.securePaymentBody,
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // ── Payment Option (test mode only — in-app collection) ──
            if (_testMode) ...[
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
                        validator: _selectedPayment == 'card' ? _validateCard : null,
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
                              suffixIcon: const Icon(Icons.info_outlined, size: 20),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                        Icon(
                          _selectedPayment == 'upi'
                              ? Icons.keyboard_arrow_up
                              : Icons.navigate_next,
                          color: const Color(activeColor),
                          size: 24,
                        ),
                      ],
                    ),
                    if (_selectedPayment == 'upi') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _upiController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 14,
                          color: Color(primaryColor),
                        ),
                        decoration: InputDecoration(
                          hintText: 'yourname@upi',
                          hintStyle: const TextStyle(
                              color: Colors.grey, fontSize: 13),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Color(secondaryColor)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            ],
            const SizedBox(height: 24),

            // Confirm Booking button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _isBooking ? null : () => _onConfirm(),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(secondaryColor),
                  disabledBackgroundColor:
                      const Color(secondaryColor).withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isBooking
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(
                        _testMode
                            ? t.confirmBooking
                            : t.proceedToPay(_total.toStringAsFixed(0)),
                        style: const TextStyle(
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

  void _showSuccess() {
    final t = AppLocalizations.of(context);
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
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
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
                Text(
                  t.bookingConfirmed,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Color(primaryColor),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t.bookingConfirmedBody(widget.doctorName),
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
                      final homeBloc = context.read<HomeBloc>();
                      Navigator.of(ctx).pop();
                      homeBloc.add(LoadHomeData());
                      Navigator.of(context, rootNavigator: true)
                          .pushNamedAndRemoveUntil(
                              'home', (route) => false);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(secondaryColor),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(t.actionDone),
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
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(primaryColor)),
            ),
          ),
        ],
      ),
    );
  }
}
