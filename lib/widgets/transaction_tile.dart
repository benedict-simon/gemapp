import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../utils/helpers.dart';
import '../overlays/print_overlay.dart';
import '../overlays/gcash_overlay.dart';
import '../overlays/gastos_overlay.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final bool showDate;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.showDate = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final color = transactionColor(t);
    final isUnpaid = t.status == PaymentStatus.unpaid;
    final isUnclaimed = t.status == PaymentStatus.unclaimed;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onLongPress: () => _showOptions(context, t),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // COLOR BAR
              Container(
                width: 4,
                height: 52,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _TypeChip(label: transactionTypeLabel(t), color: color),
                        const SizedBox(width: 6),
                        if (isUnpaid)
                          const _TypeChip(label: 'UNPAID', color: kUnpaid),
                        if (isUnclaimed)
                          const _TypeChip(label: 'UNCLAIMED', color: kUnclaimed),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (t.customerName != null && t.customerName!.isNotEmpty)
                      Text(
                        t.customerName!,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    if (t.description != null && t.description!.isNotEmpty)
                      Text(
                        t.description!,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54),
                      ),
                    Text(
                      showDate
                          ? formatDateTime(t.createdAt)
                          : formatTime(t.createdAt),
                      style: const TextStyle(fontSize: 11, color: Colors.black45),
                    ),
                    // EDITED TIMESTAMP
                    if (t.editedAt != null)
                      Text(
                        'Edited ${formatDateTime(t.editedAt!)}',
                        style: const TextStyle(
                            fontSize: 10,
                            color: Colors.black38,
                            fontStyle: FontStyle.italic),
                      ),
                    // CLAIMED TIMESTAMP
                    if (t.claimedAt != null)
                      Text(
                        'Claimed ${formatDateTime(t.claimedAt!)}',
                        style: TextStyle(
                            fontSize: 10,
                            color: kUnclaimed,
                            fontStyle: FontStyle.italic),
                      ),
                  ],
                ),
              ),

              // AMOUNTS
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatPeso(t.total),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: color,
                    ),
                  ),
                  if (t.charge != null)
                    Text(
                      'Charge: ${formatPeso(t.charge!)}',
                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOptions(BuildContext context, TransactionModel t) {
    final provider = context.read<TransactionProvider>();
    final isCashOut = t.type == TransactionType.gcash &&
        t.gcashType == GcashType.cashOut;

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
              // EDIT
              ListTile(
                leading: const Icon(Icons.edit_outlined,
                    color: Color(0xFF1565C0)),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(context);
                  _openEditOverlay(context, t);
                },
              ),

              // MARK PAID
              if (t.status != PaymentStatus.paid && t.status != PaymentStatus.unclaimed)
                ListTile(
                  leading: const Icon(Icons.check_circle_outline,
                      color: Color(0xFF2E7D32)),
                  title: const Text('Mark as Paid'),
                  onTap: () {
                    Navigator.pop(context);
                    provider.markPaid(t);
                  },
                ),

              // MARK UNPAID
              if (t.status != PaymentStatus.unpaid)
                ListTile(
                  leading: const Icon(Icons.unpublished_outlined,
                      color: kUnpaid),
                  title: const Text('Mark as Unpaid'),
                  onTap: () {
                    Navigator.pop(context);
                    provider.markUnpaid(t);
                  },
                ),

              // MARK UNCLAIMED — CASH-OUT ONLY
              if (isCashOut && t.status != PaymentStatus.unclaimed)
                ListTile(
                  leading: const Icon(Icons.hourglass_empty_outlined,
                      color: kUnclaimed),
                  title: const Text('Mark as Unclaimed'),
                  onTap: () {
                    Navigator.pop(context);
                    provider.markUnclaimed(t);
                  },
                ),

              // MARK CLAIMED — UNCLAIMED CASH-OUT ONLY
              if (isCashOut && t.status == PaymentStatus.unclaimed)
                ListTile(
                  leading: const Icon(Icons.check_circle_outline,
                      color: kUnclaimed),
                  title: const Text('Mark as Claimed'),
                  onTap: () {
                    Navigator.pop(context);
                    provider.markClaimed(t);
                  },
                ),

              // DELETE
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Delete',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(context, provider, t.id!);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _openEditOverlay(BuildContext context, TransactionModel t) {
    Widget overlay;
    switch (t.type) {
      case TransactionType.print:
        overlay = PrintOverlay(existing: t);
        break;
      case TransactionType.gcash:
        overlay = GcashOverlay(existing: t);
        break;
      case TransactionType.gastos:
        overlay = GastosOverlay(existing: t);
        break;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => overlay,
    );
  }

  void _confirmDelete(
      BuildContext context, TransactionProvider provider, int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.deleteTransaction(id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final Color color;

  const _TypeChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}