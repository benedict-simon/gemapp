import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../utils/helpers.dart';

class PrintOverlay extends StatefulWidget {
  final TransactionModel? existing;
  const PrintOverlay({super.key, this.existing});

  @override
  State<PrintOverlay> createState() => _PrintOverlayState();
}

class _PrintOverlayState extends State<PrintOverlay> {
  late PrintType _printType;
  late TextEditingController _nameController;
  late TextEditingController _totalController;
  late PaymentStatus _status;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _printType = e?.printType ?? PrintType.print;
    _nameController = TextEditingController(text: e?.customerName ?? '');
    _totalController = TextEditingController(
        text: e != null ? e.total.toStringAsFixed(0) : '');
    _status = e?.status ?? PaymentStatus.paid;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  void _submit() {
    final totalText = _totalController.text.trim();
    if (totalText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the total amount.')),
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
        printType: _printType,
        customerName: _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
        total: total,
        status: _status,
        editedAt: DateTime.now(),
      );
      provider.updateTransaction(updated);
    } else {
      // NEW TRANSACTION
      final t = TransactionModel(
        type: TransactionType.print,
        printType: _printType,
        customerName: _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
        total: total,
        createdAt: DateTime.now(),
        status: _status,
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
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(width: 4, height: 24, color: kPrintColor),
                  const SizedBox(width: 10),
                  Text(
                    _isEdit ? 'Edit Print Transaction' : 'Add Print Transaction',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // PRINT TYPE
              const Text('Type',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PrintType.values.map((pt) {
                  final selected = _printType == pt;
                  return ChoiceChip(
                    label: Text(printTypeLabel(pt)),
                    selected: selected,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _printType = pt),
                    selectedColor: kPrintColor,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Customer Name (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _totalController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Total (₱)',
                  border: OutlineInputBorder(),
                  prefixText: '₱ ',
                ),
              ),
              const SizedBox(height: 16),

              // STATUS
              const Text('Status',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Paid'),
                    selected: _status == PaymentStatus.paid,
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => _status = PaymentStatus.paid),
                    selectedColor: kCashIn,
                    labelStyle: TextStyle(
                      color: _status == PaymentStatus.paid
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Unpaid'),
                    selected: _status == PaymentStatus.unpaid,
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => _status = PaymentStatus.unpaid),
                    selectedColor: kCashOut,
                    labelStyle: TextStyle(
                      color: _status == PaymentStatus.unpaid
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrintColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    _isEdit ? 'Save Changes' : 'Save Transaction',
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