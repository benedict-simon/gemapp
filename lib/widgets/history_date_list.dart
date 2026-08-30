import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../utils/helpers.dart';
import '../screens/history_day_screen.dart';

class HistoryDateList extends StatelessWidget {
  final Map<String, List<TransactionModel>> archivedByDate;
  final List<String> dates;
  final Color color;
  final String totalLabel;
  final double Function(List<TransactionModel>) computeTotal;
  final String emptyMessage;

  const HistoryDateList({
    super.key,
    required this.archivedByDate,
    required this.dates,
    required this.color,
    required this.totalLabel,
    required this.computeTotal,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (dates.isEmpty) {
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
      itemCount: dates.length,
      itemBuilder: (context, i) {
        final key = dates[i];
        final dayTx = archivedByDate[key]!;
        final dt = DateTime.parse(key);
        final total = computeTotal(dayTx);

        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HistoryDayScreen(
                  dateKey: key,
                  transactions: dayTx,
                  totalLabel: totalLabel,
                  color: color,
                  total: total,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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

                  // DAY AND COUNT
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
    );
  }

  String _monthAbbr(int month) {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return months[month - 1];
  }
}