import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/shared_widgets.dart';
import '../utils/helpers.dart';

class HistoryDayScreen extends StatelessWidget {
  final String dateKey;
  final List<TransactionModel> transactions;
  final String totalLabel;
  final Color color;
  final double total;

  const HistoryDayScreen({
    super.key,
    required this.dateKey,
    required this.transactions,
    required this.totalLabel,
    required this.color,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final dt = DateTime.parse(dateKey);

    return Scaffold(
      appBar: AppBar(
        title: Text(formatDay(dt)),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 80),
        itemCount: transactions.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return TotalHeader(
              label: totalLabel,
              value: formatPeso(total),
              color: color,
            );
          }
          return TransactionTile(transaction: transactions[i - 1]);
        },
      ),
    );
  }
}