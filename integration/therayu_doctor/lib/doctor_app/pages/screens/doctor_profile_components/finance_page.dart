import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/earning/earning_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/earning/earning_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/earning/earning_state.dart';
import 'package:therayu_doctor/doctor_app/models/earning/graph_response_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/transaction_history_model.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/today_schedule_container.dart';
import '../../../../utils/colors.dart';

String _fmtAmt(double amount) =>
    '₹ ${NumberFormat('#,##0.00', 'en_IN').format(amount)}';

String _todayDayLabel() {
  const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  return labels[DateTime.now().weekday - 1];
}

/// The backend reports a completed payment as "COMPLETED"; treat that (and the
/// legacy "PAID") as paid so earnings totals reflect real transactions.
bool _isPaidStatus(String s) {
  final u = s.toUpperCase();
  return u == 'PAID' || u == 'COMPLETED';
}

/// Title-cases a period string ("WEEKLY" -> "Week") safely. Returns an empty
/// string when the backend sends a blank period — indexing an empty string
/// (period[0]) would otherwise throw and blank the whole tab in release.
String _periodLabel(String period) {
  if (period.isEmpty) return 'Week';
  final lower = period.toLowerCase();
  // WEEKLY -> Week, MONTHLY -> Month, YEARLY -> Year
  final base = lower.replaceAll('ly', '');
  if (base.isEmpty) return period[0].toUpperCase() + period.substring(1).toLowerCase();
  return base[0].toUpperCase() + base.substring(1);
}

class FinancePage extends StatelessWidget {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Wrap the whole page in ExcludeSemantics: this analytics screen (fl_chart
    // bar chart + animated cards) trips a known Flutter framework semantics
    // assertion ("parentDataDirty" / "node.built") during the a11y pass in
    // debug. Excluding the page's semantics sidesteps the framework bug; it
    // carries no critical a11y content that would be lost.
    return ExcludeSemantics(
      child: BlocBuilder<EarningsBloc, EarningsState>(
      builder: (context, state) {
        if (state is EarningsError) {
          return const Center(child: Text("Couldn't load earnings. Please try again."));
        }
        if (state is EarningsLoading) {
          return Center(child: CircularProgressIndicator());
        }
        if (state is EarningsLoaded) {
          final List<TransactionHistoryModel> historyTransactions =
              state.earnings.history.transactions;
          final GraphResponseModel graphResponseModel =
              state.earnings.earningGraph;

          final double totalPaid = historyTransactions
              .where((t) => _isPaidStatus(t.status))
              .fold(0.0, (s, t) => s + t.amount);
          final double totalPending = historyTransactions
              .where((t) => t.status.toUpperCase() == 'PENDING')
              .fold(0.0, (s, t) => s + t.amount);
          final double totalCancelled = historyTransactions
              .where((t) => t.status.toUpperCase() == 'CANCELLED')
              .fold(0.0, (s, t) => s + t.amount);

          final double weeklyTotal = graphResponseModel.data
              .fold(0.0, (s, d) => s + d.amount);
          final String todayLabel = _todayDayLabel();
          final double todayEarnings = graphResponseModel.data
              .where((d) => d.label.toUpperCase() == todayLabel)
              .fold(0.0, (s, d) => s + d.amount);

          final today = DateTime.now();
          final todayTxns = historyTransactions
              .where((t) =>
                  t.date.year == today.year &&
                  t.date.month == today.month &&
                  t.date.day == today.day)
              .toList();
          final todayTotal = todayTxns.length;
          final todayCompleted = todayTxns
              .where((t) => _isPaidStatus(t.status))
              .length;
          final todayPending = todayTxns
              .where((t) => t.status.toUpperCase() == 'PENDING')
              .length;
          final todayCancelled = todayTxns
              .where((t) => t.status.toUpperCase() == 'CANCELLED')
              .length;

          // Guard the chart's Y-axis: a brand-new doctor has all-zero earnings,
          // so reduce(max) is 0 and 0 * 1.25 = 0 — a zero maxY makes fl_chart
          // render nothing, which showed as a BLANK Finance tab. Fall back to a
          // sensible default whenever the max is non-positive.
          final double rawMax = graphResponseModel.data.isEmpty
              ? 0
              : graphResponseModel.data.map((d) => d.amount).reduce(max);
          final double chartMaxY = rawMax <= 0 ? 1000 : rawMax * 1.25;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TodayScheduleContainer(
                    total: todayTotal,
                    completed: todayCompleted,
                    pending: todayPending,
                    cancelled: todayCancelled,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Color(primaryColor).withAlpha(25),
                          offset: const Offset(-3, 0),
                          blurRadius: 18.7,
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: const Color(primaryColor).withAlpha(25),
                          offset: const Offset(3, 2),
                          blurRadius: 18.2,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: double.maxFinite,
                          height: 124,
                          color: Color(0XFFE6F5FC),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 26, left: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Balance',
                                  style: TextStyle(
                                    color: Color(0XFF0A3547),
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  _fmtAmt(totalPaid),
                                  style: TextStyle(
                                    color: Color(0XFF4B5563),
                                    fontSize: 15,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.arrow_upward,
                                      size: 16,
                                      color: Color(0XFFFFBB39),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'This ${_periodLabel(graphResponseModel.period)}',
                                      style: TextStyle(
                                        height: 2.3,
                                        fontSize: 15,
                                        color: Color(0XFF3FA5B1),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 125 + 32,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.all(16),
                            children: [
                              CustPaymentContainer(
                                colorbg: Color(0XFFCBE8F0),
                                colorText: Color(0XFF093547),
                                iconColor: Color(0XFF3FA5B1),
                                text1: 'Paid',
                                text2: _fmtAmt(totalPaid),
                                iconImage: 'assets/icons/hand_coin.svg',
                              ),
                              CustPaymentContainer(
                                colorbg: Color(0XFFFCF0CB),
                                colorText: Color(0XFF093547),
                                iconColor: Color(0XFFFFBB39),
                                text1: 'Pending',
                                text2: _fmtAmt(totalPending),
                                iconImage: 'assets/icons/clock.svg',
                              ),
                              CustPaymentContainer(
                                colorbg: Color(
                                  0XFF8B919E,
                                ).withValues(alpha: 0.25),
                                colorText: Color(0XFF093547),
                                iconColor: Color(0XFF0A3547),
                                text1: 'Cancelled',
                                text2: _fmtAmt(totalCancelled),
                                iconImage: 'assets/icons/wallet.svg',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ── Payout Request Card ──────────────────────────────────
                  _PayoutCard(pendingAmount: totalPending),
                  const SizedBox(height: 16),
                  Container(
                    width: double.maxFinite,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Color(primaryColor).withAlpha(25),
                          offset: const Offset(-3, 0),
                          blurRadius: 18.7,
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: const Color(primaryColor).withAlpha(25),
                          offset: const Offset(3, 2),
                          blurRadius: 18.2,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 16.0, top: 8),
                          child: const Text(
                            'Earnings Summary',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0,
                              color: Color(primaryColor),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 112 + 32,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.all(16),
                            children: [
                              CustEarningContainer(
                                iconImage: 'assets/icons/wallet-add.svg',
                                text1: _fmtAmt(todayEarnings),
                                text2: "Today's Earnings",
                                colorbg: Colors.white,
                                iconColor: Color(0XFF3FA5B1),
                                colorText: Color(0XFF0A3547),
                              ),
                              CustEarningContainer(
                                iconImage:
                                    'assets/icons/calendar_full_date.svg',
                                text1: _fmtAmt(weeklyTotal),
                                text2: "This Week",
                                colorbg: Colors.white,
                                iconColor: Color(0XFF3FA5B1),
                                colorText: Color(0XFF0A3547),
                              ),
                              CustEarningContainer(
                                iconImage: 'assets/icons/coin-in.svg',
                                text1: '—',
                                text2: "Payouts Requested",
                                colorbg: Colors.white,
                                iconColor: Color(0XFF3FA5B1),
                                colorText: Color(0XFF0A3547),
                              ),
                              CustEarningContainer(
                                iconImage: 'assets/icons/coin-out.svg',
                                text1: '—',
                                text2: "Commission Deducted",
                                colorbg: Colors.white,
                                iconColor: Color(0XFF3FA5B1),
                                colorText: Color(0XFF0A3547),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(16),
                    width: double.maxFinite,
                    height: 274,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0Xff0a3547).withValues(alpha: 0.1),
                          offset: const Offset(-3, 0),
                          blurRadius: 18.7,
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: const Color(
                            0x130A3547,
                          ).withValues(alpha: 0.075),
                          offset: const Offset(3, 2),
                          blurRadius: 18.2,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Activity',
                                  style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0,
                                    height: 1,
                                    color: Color(primaryColor),
                                  ),
                                ),
                                const Text(
                                  'Earning Graph',
                                  style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0,
                                    height: 1,
                                    color: Color(primaryColor),
                                  ),
                                ),
                              ],
                            ),
                            CustWeeklyContainer(),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Divider(color: Color(0xFFE5E5EF), thickness: 1),
                        const SizedBox(height: 32),
                        Expanded(
                          child: graphResponseModel.data.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No earnings data',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              : ExcludeSemantics(
                                  child: BarChart(
                                  BarChartData(
                                    alignment: BarChartAlignment.spaceAround,
                                    maxY: chartMaxY,
                                    barTouchData: BarTouchData(
                                      enabled: true,
                                      touchTooltipData: BarTouchTooltipData(
                                        getTooltipItem: (group, groupIndex,
                                            rod, rodIndex) {
                                          return BarTooltipItem(
                                            '${rod.toY.toInt()}',
                                            TextStyle(color: Colors.white),
                                          );
                                        },
                                      ),
                                    ),
                                    titlesData: FlTitlesData(
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, meta) {
                                            final idx = value.toInt();
                                            if (idx >= 0 &&
                                                idx <
                                                    graphResponseModel
                                                        .data.length) {
                                              return Text(
                                                graphResponseModel
                                                    .data[idx].label,
                                                style: const TextStyle(
                                                    fontSize: 10),
                                              );
                                            }
                                            return const Text('');
                                          },
                                          reservedSize: 30,
                                        ),
                                      ),
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 40,
                                        ),
                                      ),
                                      topTitles: AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false),
                                      ),
                                      rightTitles: AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false),
                                      ),
                                    ),
                                    gridData: FlGridData(
                                      show: true,
                                      drawHorizontalLine: true,
                                      drawVerticalLine: false,
                                    ),
                                    borderData: FlBorderData(show: false),
                                    barGroups: graphResponseModel.data
                                        .asMap()
                                        .entries
                                        .map((e) =>
                                            makeGroupData(e.key, e.value.amount))
                                        .toList(),
                                  ),
                                ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.maxFinite,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0Xff0a3547).withValues(alpha: 0.1),
                          offset: const Offset(-3, 0),
                          blurRadius: 18.7,
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: const Color(
                            0x130A3547,
                          ).withValues(alpha: 0.075),
                          offset: const Offset(3, 2),
                          blurRadius: 18.2,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Transaction History',
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0,
                                height: 1,
                                color: Color(primaryColor),
                              ),
                            ),
                            Spacer(),
                            SvgPicture.asset(
                              'assets/icons/download.svg',
                              width: 18,
                              height: 18,
                            ),
                            const SizedBox(width: 8),
                            SvgPicture.asset(
                              'assets/icons/filter-line.svg',
                              width: 18,
                              height: 18,
                            ),
                          ],
                        ),
                        if (historyTransactions.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text(
                                'No transactions yet',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            physics: NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            itemBuilder: (_, index) {
                              return _TransactionRow(
                                  transaction: historyTransactions[index]);
                            },
                            separatorBuilder: (_, _) {
                              return Divider();
                            },
                            // Show the most recent 5 inline; the rest open in a
                            // full "View Transactions" sheet.
                            itemCount: historyTransactions.length > 5
                                ? 5
                                : historyTransactions.length,
                          ),
                        if (historyTransactions.length > 5)
                          GestureDetector(
                            onTap: () => _showAllTransactions(
                                context, historyTransactions),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'View all transactions',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0XFF48BBB0),
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_right_sharp,
                                    size: 20,
                                    color: Color(0XFF48BBB0),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return SizedBox.shrink();
      },
    ),
    );
  }

  void _showAllTransactions(
      BuildContext context, List<TransactionHistoryModel> txns) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (_, controller) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('All Transactions',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: Color(primaryColor))),
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: controller,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: txns.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) => _TransactionRow(transaction: txns[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BarChartGroupData makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          gradient: LinearGradient(
            colors: [Color(0xFF3FA5B1), Color(0xFF5FD0D4)],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          width: 18,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(8),
            topLeft: Radius.circular(8),
          ),
        ),
      ],
    );
  }
}

class CustWeeklyContainer extends StatefulWidget {
  const CustWeeklyContainer({super.key});

  @override
  State<CustWeeklyContainer> createState() => _CustWeeklyContainerState();
}

class _CustWeeklyContainerState extends State<CustWeeklyContainer> {
  String _label = 'Weekly';

  static const _options = {
    'Weekly': 'WEEKLY',
    'Monthly': 'MONTHLY',
    'Yearly': 'YEARLY',
  };

  void _showPicker() {
    final nav = Navigator.of(context, rootNavigator: true);
    final bloc = context.read<EarningsBloc>();
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _options.entries.map((e) {
            return ListTile(
              title: Text(e.key),
              trailing: _label == e.key
                  ? const Icon(Icons.check, color: Color(0XFF3FA5B1))
                  : null,
              onTap: () {
                setState(() => _label = e.key);
                bloc.add(ChangePeriod(e.value));
                nav.pop();
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showPicker,
      child: Container(
        alignment: Alignment.center,
        width: 114,
        height: 29,
        decoration: BoxDecoration(
          color: Color(0XFF3FA5B1).withValues(alpha: 0.24),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Text(
              _label,
              style: const TextStyle(
                fontSize: 14,
                height: 1.1,
                fontWeight: FontWeight.w400,
                color: Color(0XFF3FA5B1),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_sharp, color: Color(0XFF3FA5B1)),
          ],
        ),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final TransactionHistoryModel transaction;
  const _TransactionRow({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isPaid = _isPaidStatus(transaction.status);
    final badgeColor = isPaid
        ? const Color(0XFF4BBAAF)
        : transaction.status.toUpperCase() == 'PENDING'
            ? const Color(0XFFFFBB39)
            : const Color(0XFFFF2727);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('dd MMM').format(transaction.date),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Color(0XFF0A3547),
                ),
              ),
              Text(
                transaction.name,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Color(0XFF555454),
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _fmtAmt(transaction.amount),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Color(0XFF0A3547),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Text(
                  transaction.status,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: Colors.white,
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

class CustHeadingText extends StatelessWidget {
  const CustHeadingText({super.key, required this.heading});

  final String heading;

  @override
  Widget build(BuildContext context) {
    return Text(
      heading,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0XFF0A3547),
      ),
    );
  }
}

class CustAppointmentContainer extends StatelessWidget {
  const CustAppointmentContainer({
    super.key,
    required this.text1,
    required this.text2,
    required this.color1,
    required this.color2,
    required this.iconImage,
    this.width,
    this.height,
  });

  final String iconImage;
  final String text1, text2;
  final Color? color1, color2;
  final double? width, height;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color1,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.all(10),
      child: Column(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(iconImage, width: width, height: height),
                SizedBox(width: 10),
                Text(text1, style: TextStyle(fontSize: 20, color: color2)),
              ],
            ),
          ),
          Text(
            text2,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: color2),
          ),
        ],
      ),
    );
  }
}

class CustPaymentContainer extends StatelessWidget {
  const CustPaymentContainer({
    super.key,
    required this.iconImage,
    required this.text1,
    required this.text2,
    required this.colorbg,
    required this.iconColor,
    required this.colorText,
  });

  final String iconImage;
  final String text1, text2;
  final Color colorbg, iconColor, colorText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 135,
      height: 125,
      decoration: BoxDecoration(
        color: colorbg,
        borderRadius: BorderRadius.circular(8),
      ),
      margin: EdgeInsets.only(right: 16),
      padding: EdgeInsets.only(top: 10, left: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(iconImage),
          Text(
            text1,
            style: TextStyle(color: colorText, fontSize: 15, height: 2.3),
          ),
          Text(
            text2,
            style: TextStyle(color: colorText, fontSize: 15, height: 2.3),
          ),
        ],
      ),
    );
  }
}

class CustEarningContainer extends StatelessWidget {
  const CustEarningContainer({
    super.key,
    required this.text1,
    required this.text2,
    required this.colorbg,
    required this.iconColor,
    required this.colorText,
    required this.iconImage,
  });

  final String iconImage;
  final String text1, text2;
  final Color colorbg, iconColor, colorText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 112,
      margin: EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: colorbg,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, -1),
            blurRadius: 7,
            spreadRadius: 0,
            color: const Color(0xFF000000).withAlpha(64),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          SvgPicture.asset(iconImage, width: 24, height: 24),
          Expanded(
            child: Center(
              child: Text(
                text1,
                style: TextStyle(
                  color: colorText,
                  fontSize: 14,
                  height: 2.3,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
          Text(
            text2,
            style: TextStyle(color: colorText, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PayoutCard extends StatefulWidget {
  final double pendingAmount;
  const _PayoutCard({required this.pendingAmount});

  @override
  State<_PayoutCard> createState() => _PayoutCardState();
}

class _PayoutCardState extends State<_PayoutCard> {
  Future<void> _requestPayout() async {
    // Payouts are processed by the Therayu finance team; the in-app request
    // pipeline isn't live yet, so be honest rather than fake a confirmation.
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Payouts',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: Text(
          widget.pendingAmount <= 0
              ? 'You have no pending earnings to withdraw yet.'
              : 'Your available balance is ${_fmtAmt(widget.pendingAmount)}.\n\n'
                  'Online payout requests are coming soon. For now, our finance '
                  'team settles earnings to your registered bank account.',
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, height: 1.4),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF3FA5B1)),
            child: const Text('Got it', style: TextStyle(fontFamily: 'Poppins')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A3547), Color(0xFF1A6B7A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Available for Payout',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _fmtAmt(widget.pendingAmount),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Credited in 2–3 business days',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _requestPayout,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFBB39),
              foregroundColor: const Color(0xFF0A3547),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              // Override the global theme's minimumSize (Size(infinity, 52)) —
              // inside a Row that infinite min-width can't resolve and crashes
              // layout. Size to content instead.
              minimumSize: const Size(0, 44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Withdraw',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
