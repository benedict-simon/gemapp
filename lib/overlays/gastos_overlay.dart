import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../utils/helpers.dart';

class GastosOverlay extends StatefulWidget {
  final TransactionModel? existing;
  const GastosOverlay({super.key, this.existing});

  @override
  State<GastosOverlay> createState() => _GastosOverlayState();
}

class _GastosOverlayState extends State<GastosOverlay> {
  late TextEditingController _totalController;
  late TextEditingController _descController;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _totalController = TextEditingController(
        text: e != null ? e.total.toStringAsFixed(0) : '');
    _descController = TextEditingController(text: e?.description ?? '');
  }

  @override
  void dispose() {
    _totalController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    final totalText = _totalController.text.trim();
    if (totalText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the amount.')),
      );
      return;
    }
    final total = double.tryParse(totalText);
    if (total == null || total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount.')),
      );
      return;
    }

    final provider = context.read<TransactionProvider>();

    if (_isEdit) {
      // SAVE EDIT
      final updated = widget.existing!.copyWith(
        total: total,
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        editedAt: DateTime.now(),
      );
      provider.updateTransaction(updated);
    } else {
      // NEW TRANSACTION
      final t = TransactionModel(
        type: TransactionType.gastos,
        total: total,
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        createdAt: DateTime.now(),
        status: PaymentStatus.paid,
      );
      provider.addTransaction(t);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HANDLE
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(width: 4, height: 24, color: kGastosColor),
                  const SizedBox(width: 10),
                  Text(
                    _isEdit ? 'Edit Gastos' : 'Add Gastos',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _totalController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount Spent (₱)',
                  border: OutlineInputBorder(),
                  prefixText: '₱ ',
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _descController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'What was it for? (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'e.g. coke sakto...',
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGastosColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    _isEdit ? 'Save Changes' : 'Save Gastos',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}