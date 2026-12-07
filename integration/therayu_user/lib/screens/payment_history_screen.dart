import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/transaction_model.dart';
import 'package:therayu_user/services/transaction_service.dart';
import 'package:therayu_user/utils/colors.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  late Future<List<TransactionModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = TransactionService().getUserTransactions();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text(
          t.rowPaymentHistory,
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
      body: FutureBuilder<List<TransactionModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey, fontFamily: 'PoppinsRegular'),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => setState(() {
                        _future = TransactionService().getUserTransactions();
                      }),
                      style: FilledButton.styleFrom(backgroundColor: const Color(secondaryColor)),
                      child: Text(t.actionRetry),
                    ),
                  ],
                ),
              ),
            );
          }

          final transactions = snapshot.data ?? [];

          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    t.noTransactions,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t.noTransactionsBody,
                    style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: transactions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return _TransactionCard(transaction: transactions[index]);
            },
          );
        },
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  const _TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showInvoice(context, transaction),
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(primaryColor).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _categoryColor(transaction.category).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _categoryIcon(transaction.category),
              color: _categoryColor(transaction.category),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Color(primaryColor),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.paymentDateTime != null
                      ? DateFormat('d MMM yyyy, hh:mm a').format(transaction.paymentDateTime!)
                      : '—',
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${transaction.amount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: Color(primaryColor),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _statusColor(transaction.paymentStatus).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  transaction.paymentStatus ?? '—',
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _statusColor(transaction.paymentStatus),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  void _showInvoice(BuildContext context, TransactionModel txn) {
    final loc = AppLocalizations.of(context);
    final dateStr = txn.paymentDateTime != null
        ? DateFormat('d MMM yyyy, hh:mm a').format(txn.paymentDateTime!)
        : '—';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.receipt_long_rounded,
                    color: Color(secondaryColor)),
                const SizedBox(width: 8),
                Text(loc.receipt,
                    style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                        color: Color(primaryColor))),
                const Spacer(),
                Text('₹${txn.amount.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: Color(primaryColor))),
              ],
            ),
            const SizedBox(height: 16),
            _invoiceRow(loc.invDescription, txn.description),
            _invoiceRow(loc.invStatus, txn.paymentStatus ?? '—',
                valueColor: _statusColor(txn.paymentStatus)),
            _invoiceRow(loc.reportFieldDate, dateStr),
            _invoiceRow(loc.invCategory, txn.category),
            if ((txn.paymentMethod ?? '').isNotEmpty)
              _invoiceRow(loc.invMethod, txn.paymentMethod!),
            if ((txn.paymentReceiver ?? '').isNotEmpty)
              _invoiceRow(loc.invPaidTo, txn.paymentReceiver!),
            if ((txn.transactionRef ?? '').isNotEmpty)
              _invoiceRow(loc.invReference, txn.transactionRef!),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(
                      ClipboardData(text: _receiptText(txn, dateStr)));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(loc.receiptCopied)),
                  );
                },
                icon: const Icon(Icons.copy, size: 18,
                    color: Color(secondaryColor)),
                label: Text(loc.copyReceipt,
                    style: const TextStyle(color: Color(secondaryColor))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(secondaryColor)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _receiptText(TransactionModel t, String dateStr) => '''
Therayu — Payment Receipt
Amount: ₹${t.amount.toStringAsFixed(0)}
Status: ${t.paymentStatus ?? '—'}
Description: ${t.description}
Date: $dateStr
Category: ${t.category}
${(t.paymentMethod ?? '').isNotEmpty ? 'Method: ${t.paymentMethod}\n' : ''}${(t.paymentReceiver ?? '').isNotEmpty ? 'Paid to: ${t.paymentReceiver}\n' : ''}${(t.transactionRef ?? '').isNotEmpty ? 'Reference: ${t.transactionRef}' : ''}''';

  Widget _invoiceRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 13,
                    color: Colors.grey)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? const Color(primaryColor))),
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category.toUpperCase()) {
      case 'YOGA':
        return Icons.self_improvement_rounded;
      case 'LAB':
        return Icons.biotech_rounded;
      default:
        return Icons.medical_services_rounded;
    }
  }

  Color _categoryColor(String category) {
    switch (category.toUpperCase()) {
      case 'YOGA':
        return const Color(0xFF7B1FA2);
      case 'LAB':
        return const Color(0xFF00897B);
      default:
        return const Color(secondaryColor);
    }
  }

  Color _statusColor(String? status) {
    switch ((status ?? '').toUpperCase()) {
      case 'SUCCESS':
        return const Color(0xFF0AB41E);
      case 'PENDING':
        return const Color(0xFFF9A825);
      case 'REFUNDED':
      case 'REFUND':
        return const Color(0xFF1976D2);
      default:
        return const Color(0xFFD32F2F);
    }
  }
}
