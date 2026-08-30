import 'package:flutter/material.dart';
import '../utils/helpers.dart';
import '../widgets/transaction_tile.dart';

class TotalHeader extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const TotalHeader({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13, color: color)),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16, color: color)),
        ],
      ),
    );
  }
}

class DayGroup extends StatelessWidget {
  final String dateKey;
  final List transactions;
  final double total;
  final String totalLabel;
  final Color color;

  const DayGroup({
    super.key,
    required this.dateKey,
    required this.transactions,
    required this.total,
    required this.totalLabel,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final dt = DateTime.parse(dateKey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatDay(dt),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black54)),
              Text('$totalLabel: ${formatPeso(total)}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: color)),
            ],
          ),
        ),
        ...transactions.map((t) => TransactionTile(transaction: t)),
        const Divider(height: 1, indent: 16, endIndent: 16),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final String message;
  const EmptyState({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 48, color: Colors.black26),
          const SizedBox(height: 12),
          Text(message,
              style: const TextStyle(color: Colors.black38, fontSize: 14)),
        ],
      ),
    );
  }
}