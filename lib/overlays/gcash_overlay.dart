import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../utils/helpers.dart';

class GcashOverlay extends StatefulWidget {
  final GcashType? initialType;
  final TransactionModel? existing;
  const GcashOverlay({super.key, this.initialType, this.existing});

  @override
  State<GcashOverlay> createState() => _GcashOverlayState();
}

class _GcashOverlayState extends State<GcashOverlay> {
  late GcashType _gcashType;
  late TextEditingController _nameController;
  late TextEditingController _totalController;
  late TextEditingController _chargeController;
  bool _chargeEdited = false;
  late PaymentStatus _status;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _gcashType = e?.gcashType ?? widget.initialType ?? GcashType.cashIn;
    _nameController = TextEditingController(text: e?.customerName ?? '');
    _totalController = TextEditingController(
        text: e != null ? e.total.toStringAsFixed(0) : '');
    _chargeController = TextEditingController(
        text: e?.charge != null ? e!.charge!.toStringAsFixed(0) : '');
    _status = e?.status ?? PaymentStatus.paid;
    _totalController.addListener(_onTotalChanged);
  }

  void _onTotalChanged() {
    if (_chargeEdited) return;
    final val = double.tryParse(_totalController.text) ?? 0;
    final charge = computeCharge(val);
    _chargeController.text = charge.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _totalController.removeListener(_onTotalChanged);
    _nameController.dispose();
    _totalController.dispose();
    _chargeController.dispose();
    super.dispose();
  }

  void _onTypeChanged(GcashType type) {
    setState(() {
      _gcashType = type;
      if (type == GcashType.cashIn && _status == PaymentStatus.unclaimed) {
        _status = PaymentStatus.paid;
      }
    });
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

    final charge =
        double.tryParse(_chargeController.text) ?? computeCharge(total);
    final provider = context.read<TransactionProvider>();

    if (_isEdit) {
      // SAVE EDIT
      final updated = widget.existing!.copyWith(
        gcashType: _gcashType,
        customerName: _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
        total: total,
        charge: charge,
        status: _status,
        editedAt: DateTime.now(),
      );
      provider.updateTransaction(updated);
    } else {
      // NEW TRANSACTION
      final t = TransactionModel(
        type: TransactionType.gcash,
        gcashType: _gcashType,
        customerName: _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
        total: total,
        charge: charge,
        createdAt: DateTime.now(),
        status: _status,
      );
      provider.addTransaction(t);
    }

    Navigator.pop(context);
  }

  Color get _typeColor =>
      _gcashType == GcashType.cashIn ? kCashIn : kCashOut;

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
                  Container(width: 4, height: 24, color: _typeColor),
                  const SizedBox(width: 10),
                  Text(
                    _isEdit ? 'Edit GCash Transaction' : 'Add GCash Transaction',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // TYPE SELECTOR
              const Text('GCash Type',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _TypeButton(
                      label: 'CASH-IN',
                      selected: _gcashType == GcashType.cashIn,
                      color: kCashIn,
                      onTap: () => _onTypeChanged(GcashType.cashIn),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TypeButton(
                      label: 'CASH-OUT',
                      selected: _gcashType == GcashType.cashOut,
                      color: kCashOut,
                      onTap: () => _onTypeChanged(GcashType.cashOut),
                    ),
                  ),
                ],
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
                  labelText: 'Total Transaction (₱)',
                  border: OutlineInputBorder(),
                  prefixText: '₱ ',
                ),
              ),
              const SizedBox(height: 16),

              // CHARGE FIELD
              TextField(
                controller: _chargeController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() => _chargeEdited = true),
                decoration: InputDecoration(
                  labelText: 'Service Charge (₱)',
                  border: const OutlineInputBorder(),
                  prefixText: '₱ ',
                  helperText: '1% of total (minimum of ₱5)',
                  suffixIcon: _chargeEdited
                      ? IconButton(
                          icon: const Icon(Icons.refresh, size: 18),
                          tooltip: 'Recalculate',
                          onPressed: () {
                            setState(() => _chargeEdited = false);
                            _onTotalChanged();
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // STATUS
              const Text('Status',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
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
                    selectedColor: kUnpaid,
                    labelStyle: TextStyle(
                      color: _status == PaymentStatus.unpaid
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // UNCLAIMED CASH-OUT ONLY
                  if (_gcashType == GcashType.cashOut)
                    ChoiceChip(
                      label: const Text('Unclaimed'),
                      selected: _status == PaymentStatus.unclaimed,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _status = PaymentStatus.unclaimed),
                      selectedColor: kUnclaimed,
                      labelStyle: TextStyle(
                        color: _status == PaymentStatus.unclaimed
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
                    backgroundColor: _typeColor,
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

class _TypeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: selected ? Colors.white : color,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}