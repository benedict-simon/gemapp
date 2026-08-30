import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

// COLORS
const kPrimary = Color(0xFF1565C0);
const kAccent = Color(0xFF00897B);
const kCashIn = Color(0xFF2E7D32);
const kCashOut = Color(0xFFC62828);
const kPrintColor = Color(0xFF6A1B9A);
const kGastosColor = Color(0xFFE65100);
const kUnpaid = Color(0xFFF9A825);
const kUnclaimed = Color(0xFF0277BD);
const kSurface = Color(0xFFF5F5F5);

// FORMATTERS
final _peso = NumberFormat('#,##0.00', 'en_PH');
final _dateF = DateFormat('MMM d, yyyy');
final _timeF = DateFormat('h:mm a');
final _dayF = DateFormat('EEEE, MMM d, yyyy');

String formatPeso(double amount) => '₱${_peso.format(amount)}';
String formatDate(DateTime dt) => _dateF.format(dt);
String formatTime(DateTime dt) => _timeF.format(dt);
String formatDay(DateTime dt) => _dayF.format(dt);
String formatDateTime(DateTime dt) => '${_dateF.format(dt)} ${_timeF.format(dt)}';

// CHARGE CALCULATOR
double computeCharge(double amount) {
  final raw = amount * 0.01;
  if (raw < 5.0) return 5.0;
  return raw.floorToDouble();
}

// TYPE LABELS
String transactionTypeLabel(TransactionModel t) {
  switch (t.type) {
    case TransactionType.print:
      return t.printType != null ? printTypeLabel(t.printType!) : 'PRINT';
    case TransactionType.gcash:
      return t.gcashType == GcashType.cashIn ? 'CASH-IN' : 'CASH-OUT';
    case TransactionType.gastos:
      return 'GASTOS';
  }
}

String printTypeLabel(PrintType pt) {
  switch (pt) {
    case PrintType.print:
      return 'PRINT';
    case PrintType.xerox:
      return 'XEROX';
    case PrintType.both:
      return 'PRINT + XEROX';
  }
}

Color transactionColor(TransactionModel t) {
  switch (t.type) {
    case TransactionType.print:
      return kPrintColor;
    case TransactionType.gcash:
      return t.gcashType == GcashType.cashIn ? kCashIn : kCashOut;
    case TransactionType.gastos:
      return kGastosColor;
  }
}