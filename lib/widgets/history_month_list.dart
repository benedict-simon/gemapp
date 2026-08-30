import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../utils/helpers.dart';
import '../screens/history_day_screen.dart';

class HistoryMonthList extends StatelessWidget {
  final List<TransactionModel> allTransactions;
  final Color color;
  final String totalLabel;
  final String emptyMessage;
  final double Function(List<TransactionModel>) computeTotal;

  const HistoryMonthList({
    super.key,
    required this.allTransactions,
    required this.color,
    required this.totalLabel,
    required this.emptyMessage,
    required this.computeTotal,
  });

  // GROUP BY MONTH KEY
  Map<String, List<TransactionModel>> get _byMonth {
    final Map<String, List<TransactionModel>> grouped = {};
    for (final t in allTransactions) {
      final key =
          '${t.createdAt.year}-${t.createdAt.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(t);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _byMonth;
    final months = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    if (months.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox_outlined, size: 48, color: Colors.black26),
            const SizedBox(height: 12),
            Text(emptyMessage,
                style: const TextStyle(color: Colors.black38, fontSize: 14)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      itemCount: months.length,
      itemBuilder: (context, i) {
        final key = months[i];
        final parts = key.split('-');
        final dt = DateTime(int.parse(parts[0]), int.parse(parts[1]));
        final txList = grouped[key]!;
        final total = computeTotal(txList);

        return Card(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _MonthDatesScreen(
                  monthKey: key,
                  transactions: txList,
                  totalLabel: totalLabel,
                  color: color,
                  computeTotal: computeTotal,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // MONTH BLOCK
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _monthAbbr(dt.month),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: color,
                            ),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            dt.year.toString(),
                            style: TextStyle(
                              fontSize: 10,
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),

                  // MONTH NAME AND COUNT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_monthFull(dt.month)} ${dt.year}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${txList.length} transaction${txList.length == 1 ? '' : 's'}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black45),
                        ),
                      ],
                    ),
                  ),

                  // TOTAL
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatPeso(total),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        totalLabel,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.black45),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right, color: color, size: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _monthAbbr(int month) {
    const m = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return m[month - 1];
  }

  String _monthFull(int month) {
    const m = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];
    return m[month - 1];
  }
}

// MONTH > DATES SCREEN
class _MonthDatesScreen extends StatelessWidget {
  final String monthKey;
  final List<TransactionModel> transactions;
  final String totalLabel;
  final Color color;
  final double Function(List<TransactionModel>) computeTotal;

  const _MonthDatesScreen({
    required this.monthKey,
    required this.transactions,
    required this.totalLabel,
    required this.color,
    required this.computeTotal,
  });

  // GROUP BY DATE KEY
  Map<String, List<TransactionModel>> get _byDate {
    final Map<String, List<TransactionModel>> grouped = {};
    for (final t in transactions) {
      final key =
          '${t.createdAt.year}-${t.createdAt.month.toString().padLeft(2, '0')}-${t.createdAt.day.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(t);
    }
    return grouped;
  }

  String _monthTitle() {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];
    final parts = monthKey.split('-');
    final month = int.parse(parts[1]);
    final year = parts[0];
    return '${months[month - 1]} $year';
  }

  @override
  Widget build(BuildContext context) {
    final byDate = _byDate;
    final dates = byDate.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: Text(_monthTitle()),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        itemCount: dates.length,
        itemBuilder: (context, i) {
          final dateKey = dates[i];
          final dayTx = byDate[dateKey]!;
          final dt = DateTime.parse(dateKey);
          final total = computeTotal(dayTx);

          return Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoryDayScreen(
                    dateKey: dateKey,
                    transactions: dayTx,
                    totalLabel: totalLabel,
                    color: color,
                    total: total,
                  ),
                ),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    // DATE BLOCK
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              dt.day.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: color,
                              ),
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _monthAbbr(dt.month),
                              style: TextStyle(
                                fontSize: 10,
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),

                    // DATE LABEL AND COUNT
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatDay(dt),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${dayTx.length} transaction${dayTx.length == 1 ? '' : 's'}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black45),
                          ),
                        ],
                      ),
                    ),

                    // TOTAL
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatPeso(total),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          totalLabel,
                          style: const TextStyle(
                              fontSize: 10, color: Colors.black45),
                        ),
                      ],
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.chevron_right, color: color, size: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _monthAbbr(int month) {
    const m = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return m[month - 1];
  }
}