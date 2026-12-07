import 'package:flutter/material.dart';

class FinanceTab extends StatelessWidget {
  final Map<String, dynamic> financeData;

  const FinanceTab({super.key, required this.financeData});

  @override
  Widget build(BuildContext context) {
    final overview = financeData['overview'];
    final transactions = financeData['transactions'] as List;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Overview",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Text(
                      'Weekly',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF3FA5B1),
                        fontFamily: 'Poppins',
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF3FA5B1)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildOverviewCard('Total Sessions', overview['total_sessions'].toString(), const Color(0xFFE0F7FA), const Color(0xFF3FA5B1), Icons.calendar_today),
              _buildOverviewCard('Pending', overview['pending'].toString(), const Color(0xFFFFF3E0), const Color(0xFFFF9800), Icons.access_time),
              _buildOverviewCard('Completed', overview['completed'].toString(), const Color(0xFFE8F5E9), const Color(0xFF4CAF50), Icons.check_circle_outline),
              _buildOverviewCard('Canceled', overview['canceled'].toString(), const Color(0xFFFFEBEE), const Color(0xFFF44336), Icons.cancel_outlined),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Transaction History',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.download, color: Color(0xFF3FA5B1)),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.filter_list, color: Color(0xFF3FA5B1)),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...transactions.map((tx) => _buildTransactionItem(tx)).toList(),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () {},
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View All Transactions',
                    style: TextStyle(
                      color: Color(0xFF3FA5B1),
                      fontFamily: 'Poppins',
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Color(0xFF3FA5B1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(String title, String value, Color bgColor, Color iconColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: iconColor,
              fontFamily: 'Poppins',
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: iconColor,
              fontFamily: 'Poppins',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> tx) {
    Color statusColor;
    Color statusBgColor;

    switch ((tx['status'] as String?)?.toUpperCase()) {
      case 'COMPLETED':
        statusColor = const Color(0xFF4CAF50);
        statusBgColor = const Color(0xFFE8F5E9);
        break;
      case 'PENDING':
        statusColor = const Color(0xFFFF9800);
        statusBgColor = const Color(0xFFFFF3E0);
        break;
      case 'CANCELLED':
      case 'FAILED':
        statusColor = const Color(0xFFF44336);
        statusBgColor = const Color(0xFFFFEBEE);
        break;
      default:
        statusColor = Colors.grey;
        statusBgColor = Colors.grey[200]!;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tx['date'],
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontFamily: 'Poppins',
                ),
              ),
              Text(
                tx['name'],
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tx['amount'].toString(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tx['status'],
                  style: TextStyle(
                    fontSize: 10,
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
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
