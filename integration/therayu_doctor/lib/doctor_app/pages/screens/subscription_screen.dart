import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:therayu_doctor/doctor_app/models/subscription_status.dart';
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/services/subscription_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Lets a doctor subscribe (auto-renewing, via Razorpay) to skip the
/// per-appointment platform commission, see their current status, and cancel
/// (takes effect at the end of the paid period, not immediately).
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final _service = SubscriptionService();
  late final Razorpay _razorpay;

  int? _doctorId;
  SubscriptionStatus? _status;
  bool _loading = true;
  bool _processing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    _load();
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final doctorId = await SessionService.instance.ensureDoctorId();
      if (doctorId == null) throw Exception('Not signed in');
      final status = await _service.getStatus(doctorId);
      if (!mounted) return;
      setState(() {
        _doctorId = doctorId;
        _status = status;
      });
    } catch (_) {
      if (mounted) setState(() => _error = "Couldn't load subscription status.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _subscribe() async {
    if (_doctorId == null || _processing) return;
    setState(() => _processing = true);
    try {
      final checkout = await _service.createCheckout(_doctorId!);
      _razorpay.open({
        'key': checkout.razorpayKeyId,
        'subscription_id': checkout.razorpaySubscriptionId,
        'name': checkout.name,
        'description': checkout.description,
        'notes': {'doctorId': _doctorId.toString()},
      });
      // _processing stays true until Razorpay calls back (success/error) —
      // it clears there.
    } catch (e) {
      if (!mounted) return;
      setState(() => _processing = false);
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  Future<void> _onPaymentSuccess(PaymentSuccessResponse response) async {
    try {
      // The subscription id isn't a named field on PaymentSuccessResponse —
      // it comes back inside the raw native callback map.
      final subscriptionId =
          response.data?['razorpay_subscription_id']?.toString() ?? '';
      final status = await _service.verify(
        doctorId: _doctorId!,
        paymentId: response.paymentId ?? '',
        subscriptionId: subscriptionId,
        signature: response.signature ?? '',
      );
      if (!mounted) return;
      setState(() => _status = status);
      _showSnack("You're subscribed — no commission on new appointments.");
    } catch (_) {
      if (!mounted) return;
      _showSnack(
        'Payment received, but we could not confirm it yet. Pull to refresh in a moment.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  void _onPaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _processing = false);
    if (response.code != Razorpay.PAYMENT_CANCELLED) {
      _showSnack('Payment failed. Please try again.', isError: true);
    }
  }

  Future<void> _cancel() async {
    if (_doctorId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel subscription?'),
        content: const Text(
          "You'll keep the benefit (no commission) until the end of the "
          "period you've already paid for. After that, the standard "
          "per-appointment commission applies again.",
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep subscription')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Cancel it')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _processing = true);
    try {
      await _service.cancel(_doctorId!);
      await _load();
      if (mounted) _showSnack('Subscription will end at the end of this period.');
    } catch (_) {
      if (mounted) _showSnack('Could not cancel. Please try again.', isError: true);
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red : Colors.green.shade600,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text('Subscription',
            style: TextStyle(
                fontWeight: FontWeight.w700, color: Color(primaryColor))),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : RefreshIndicator(onRefresh: _load, child: _buildContent()),
    );
  }

  Widget _buildError() {
    return ListView(
      children: [
        const SizedBox(height: 120),
        const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey),
        const SizedBox(height: 12),
        Center(child: Text(_error!, style: const TextStyle(color: Colors.grey))),
        const SizedBox(height: 16),
        Center(child: OutlinedButton(onPressed: _load, child: const Text('Retry'))),
      ],
    );
  }

  Widget _buildContent() {
    final status = _status!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildStatusCard(status),
        const SizedBox(height: 16),
        if (status.subscribed)
          _buildActiveCard(status)
        else if (!status.checkoutAvailable)
          _buildComingSoonCard()
        else
          _buildOfferCard(status),
      ],
    );
  }

  Widget _buildStatusCard(SubscriptionStatus status) {
    final active = status.subscribed;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF0AB41E) : const Color(primaryColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(active ? Icons.verified_rounded : Icons.info_outline_rounded,
              color: Colors.white, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(active ? 'Subscription active' : 'Not subscribed',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
                const SizedBox(height: 2),
                Text(
                  active
                      ? 'No commission on new appointments'
                      : 'You pay ${status.commissionPercent.toStringAsFixed(0)}% commission per appointment',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCard(SubscriptionStatus status) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (status.currentPeriodEnd != null)
            _row(
              Icons.event_repeat_rounded,
              status.cancelRequested ? 'Ends on' : 'Renews on',
              DateFormat('d MMM yyyy').format(status.currentPeriodEnd!),
            ),
          if (status.cancelRequested) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                "Cancellation scheduled — you'll keep the benefit until the date above.",
                style: TextStyle(fontSize: 12, color: Colors.orange),
              ),
            ),
          ] else ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _processing ? null : _cancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _processing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Cancel subscription'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOfferCard(SubscriptionStatus status) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '₹${status.subscriptionAmountRupees.toStringAsFixed(0)} '
            '/ ${status.subscriptionIntervalMonths == 1 ? "month" : "${status.subscriptionIntervalMonths} months"}',
            style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(primaryColor)),
          ),
          const SizedBox(height: 4),
          const Text('Auto-renews until you cancel',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 16),
          _benefit('0% commission on every appointment'),
          _benefit('Cancel anytime — keeps working till period end'),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _processing ? null : _subscribe,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(secondaryColor),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: _processing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Subscribe',
                      style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoonCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.hourglass_top_rounded, color: Colors.grey),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Subscriptions aren't open yet — check back soon.",
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _benefit(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            const Icon(Icons.check_circle, size: 16, color: Color(0xFF0AB41E)),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );

  Widget _row(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(secondaryColor)),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(primaryColor))),
      ],
    );
  }
}
