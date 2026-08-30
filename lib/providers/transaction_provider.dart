import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/transaction_model.dart';

class TransactionProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  List<TransactionModel> _todayTransactions = [];
  List<TransactionModel> _archivedTransactions = [];
  List<TransactionModel> _unpaidTransactions = [];
  List<TransactionModel> _unclaimedTransactions = [];
  Map<String, double> _monthlyTotals = {};

  List<TransactionModel> get todayTransactions => _todayTransactions;
  List<TransactionModel> get archivedTransactions => _archivedTransactions;
  List<TransactionModel> get unpaidTransactions => _unpaidTransactions;
  List<TransactionModel> get unclaimedTransactions => _unclaimedTransactions;
  Map<String, double> get monthlyTotals => _monthlyTotals;

  // TODAY BY TYPE
  List<TransactionModel> get todayPrint =>
      _todayTransactions.where((t) => t.type == TransactionType.print).toList();

  List<TransactionModel> get todayCashIn =>
      _todayTransactions.where((t) =>
          t.type == TransactionType.gcash &&
          t.gcashType == GcashType.cashIn).toList();

  List<TransactionModel> get todayCashOut =>
      _todayTransactions.where((t) =>
          t.type == TransactionType.gcash &&
          t.gcashType == GcashType.cashOut).toList();

  List<TransactionModel> get todayGastos =>
      _todayTransactions.where((t) => t.type == TransactionType.gastos).toList();

  // DAILY TOTALS
  double get dailyPrintTotal => todayPrint
      .where((t) => t.status == PaymentStatus.paid)
      .fold(0, (sum, t) => sum + t.total);

  double get dailyCashInCharge => todayCashIn
      .where((t) => t.status == PaymentStatus.paid)
      .fold(0, (sum, t) => sum + (t.charge ?? 0));

  double get dailyCashOutCharge => todayCashOut
      .where((t) =>
          t.status == PaymentStatus.paid ||
          t.status == PaymentStatus.unclaimed)
      .fold(0, (sum, t) => sum + (t.charge ?? 0));

  double get dailyCashInVolume => todayCashIn
      .where((t) => t.status == PaymentStatus.paid)
      .fold(0, (sum, t) => sum + t.total);

  double get dailyCashOutVolume => todayCashOut
      .where((t) =>
          t.status == PaymentStatus.paid ||
          t.status == PaymentStatus.unclaimed)
      .fold(0, (sum, t) => sum + t.total);

  double get dailyGastosTotal => todayGastos
      .where((t) => t.status == PaymentStatus.paid)
      .fold(0, (sum, t) => sum + t.total);

  Future<void> loadAll() async {
    _todayTransactions = await _db.getTodayTransactions();
    _archivedTransactions = await _db.getArchivedTransactions();
    _unpaidTransactions = await _db.getUnpaidTransactions();
    _unclaimedTransactions = await _db.getUnclaimedTransactions();
    _monthlyTotals = await _db.getMonthlyTotals();
    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel t) async {
    await _db.insertTransaction(t);
    await loadAll();
  }

  // MARK PAID — moves to today by updating created_at
  Future<void> markPaid(TransactionModel t) async {
    final now = DateTime.now();
    final updated = t.copyWith(
      status: PaymentStatus.paid,
      paidAt: now,
      createdAt: now,
    );
    await _db.updateTransaction(updated);
    await loadAll();
  }

  Future<void> markUnpaid(TransactionModel t) async {
    final updated = t.copyWith(
      status: PaymentStatus.unpaid,
      paidAt: null,
    );
    await _db.updateTransaction(updated);
    await loadAll();
  }

  Future<void> markUnclaimed(TransactionModel t) async {
    final updated = t.copyWith(
      status: PaymentStatus.unclaimed,
    );
    await _db.updateTransaction(updated);
    await loadAll();
  }

  // MARK CLAIMED — keeps created_at, just changes status to paid
  Future<void> markClaimed(TransactionModel t) async {
    final updated = t.copyWith(
      status: PaymentStatus.paid,
      claimedAt: DateTime.now(),
    );
    await _db.updateTransaction(updated);
    await loadAll();
  }

  Future<void> deleteTransaction(int id) async {
    await _db.deleteTransaction(id);
    await loadAll();
  }

  Future<void> updateTransaction(TransactionModel t) async {
    await _db.updateTransaction(t);
    await loadAll();
  }

  // GROUP ARCHIVE BY DATE
  Map<String, List<TransactionModel>> get archivedByDate {
    final Map<String, List<TransactionModel>> grouped = {};
    for (final t in _archivedTransactions) {
      final key = _dateKey(t.createdAt);
      grouped.putIfAbsent(key, () => []).add(t);
    }
    return grouped;
  }

  String _dateKey(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }
}