import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PaymentSummaryBox extends StatefulWidget {
  final PaymentSummaryModel? summary;
  final List<PaymentHistoryModel> history;

  const PaymentSummaryBox({
    super.key,
    required this.summary,
    required this.history,
  });

  @override
  State<PaymentSummaryBox> createState() => _PaymentSummaryBoxState();
}

class _PaymentSummaryBoxState extends State<PaymentSummaryBox> {
  String _filter = 'All';

  List<PaymentHistoryModel> get _filteredHistory {
    if (_filter == 'Paid') return widget.history.where((h) => h.isPaid).toList();
    if (_filter == 'Pending') return widget.history.where((h) => !h.isPaid).toList();
    return widget.history;
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              const Text('Filter Payment History',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600)),
              const Divider(),
              for (final option in ['All', 'Paid', 'Pending'])
                ListTile(
                  title: Text(option, style: const TextStyle(fontFamily: 'Poppins')),
                  trailing: _filter == option
                      ? const Icon(Icons.check, color: Color(0xFF3FA5B1))
                      : null,
                  onTap: () {
                    setState(() => _filter = option);
                    Navigator.of(context).pop();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSessions = widget.summary?.totalAppointments ?? 0;
    final paid = widget.summary?.totalPaidTransactions ?? 0;
    final due = widget.summary?.totalPendingTransactions ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          // Session counts row
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  label: "Total Session",
                  value: totalSessions.toString().padLeft(2, '0'),
                  bgColor: const Color(secondaryColor),
                  textColor: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatBox(
                  label: "Paid",
                  value: paid.toString().padLeft(2, '0'),
                  bgColor: const Color(0x1A0AB41E),
                  textColor: const Color(0xFF0AB41E),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatBox(
                  label: "Due",
                  value: due.toString().padLeft(2, '0'),
                  bgColor: const Color(0x1AFF2727),
                  textColor: const Color(0xFFFF2727),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          const Text(
            "Payment Summary",
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0A3547),
              letterSpacing: 1.0,
              decoration: TextDecoration.none,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 20, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x170A3547),
                  offset: Offset(2, -3),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRow("Total Amount", widget.summary?.totalAmountLabel ?? "—"),
                const SizedBox(height: 8),
                _buildRow("Paid", widget.summary?.paidLabel ?? "—"),
                const SizedBox(height: 8),
                _buildRow("Pending", widget.summary?.pendingLabel ?? "—"),
                const SizedBox(height: 8),
                _buildRow("Last Payment Date",
                    widget.summary?.lastPaymentLabel ?? "—"),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              const Text(
                "Payment History",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0A3547),
                  letterSpacing: 1.0,
                  decoration: TextDecoration.none,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _showFilterSheet,
                child: SvgPicture.asset(
                  Profile.editHistory,
                  width: 15,
                  height: 13.41,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          PaymentList(history: _filteredHistory),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Color(0xFF0A3547),
              letterSpacing: 1,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        const Text(
          ":",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: Color(0xFF0A3547),
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              fontSize: 14,
              color: Color(0xFF555454),
              letterSpacing: 1,
              decoration: TextDecoration.none,
            ),
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color bgColor;
  final Color textColor;

  const _StatBox({
    required this.label,
    required this.value,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 49,
      padding: const EdgeInsets.fromLTRB(11, 3, 11, 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: textColor,
              height: 1,
              decoration: TextDecoration.none,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w400,
              color: textColor,
              height: 1,
              decoration: TextDecoration.none,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class PaymentList extends StatelessWidget {
  final List<PaymentHistoryModel> history;

  const PaymentList({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            "No payment history",
            style: TextStyle(color: Colors.grey, fontFamily: "Poppins"),
          ),
        ),
      );
    }

    return Column(
      children: history.map((payment) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0A3547).withValues(alpha: 0.09),
                blurRadius: 18,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payment.dateLabel,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          letterSpacing: 1,
                          color: Color(0xFF0A3547),
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            payment.amountLabel,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                              fontSize: 12,
                              letterSpacing: 1,
                              color: Color(0xFF555454),
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            "•",
                            style: TextStyle(
                              color: Color(0xFF0A3547),
                              fontSize: 4,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          SvgPicture.asset(
                            payment.isPaid ? Profile.paid : Profile.unpaid,
                            width: 12,
                            height: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            payment.statusLabel,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                              fontSize: 12,
                              letterSpacing: 1,
                              color: Color(0xFF555454),
                              decoration: TextDecoration.none,
                            ),
                          ),
                          if (payment.paymentMethod.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            const Text("•",
                                style: TextStyle(
                                    color: Color(0xFF0A3547),
                                    fontSize: 4,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            Text(
                              payment.paymentMethod,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: Color(0xFF555454),
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (payment.isPaid)
                  InkWell(
                    onTap: () => _downloadReceipt(context, payment),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        children: [
                          SvgPicture.asset(
                            Profile.download,
                            width: 13.33,
                            height: 16.67,
                            colorFilter: const ColorFilter.mode(
                              Color(secondaryColor),
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            "DOWNLOAD",
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                              fontSize: 7,
                              letterSpacing: 1,
                              color: Color(secondaryColor),
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Build a simple receipt PDF for a paid transaction and open the system
  /// share/save sheet (the "download" the button never actually did).
  Future<void> _downloadReceipt(
      BuildContext context, PaymentHistoryModel payment) async {
    try {
      final doc = pw.Document();
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (ctx) => pw.Padding(
            padding: const pw.EdgeInsets.all(28),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Therayu',
                    style: pw.TextStyle(
                        fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text('Payment Receipt',
                    style: const pw.TextStyle(
                        fontSize: 14, color: PdfColors.grey700)),
                pw.Divider(height: 28),
                _receiptRow('Date', payment.dateLabel),
                _receiptRow('Amount', payment.amountLabel),
                _receiptRow('Status', payment.statusLabel),
                _receiptRow(
                    'Payment method',
                    payment.paymentMethod.isEmpty
                        ? '—'
                        : payment.paymentMethod),
                pw.Divider(height: 28),
                pw.Text(
                    'This is a system-generated receipt and does not require a signature.',
                    style: const pw.TextStyle(
                        fontSize: 9, color: PdfColors.grey600)),
              ],
            ),
          ),
        ),
      );
      final bytes = await doc.save();
      // Download (save to device) rather than open the share sheet.
      await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          data: bytes,
          fileName:
              'therayu_receipt_${payment.transactionDate?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch}.pdf',
          mimeTypesFilter: const ['application/pdf'],
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not generate receipt: $e')),
        );
      }
    }
  }

  static pw.Widget _receiptRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
          pw.Text(value,
              style:
                  pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
