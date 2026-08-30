import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/transaction_tile.dart';
import '../../utils/helpers.dart';
import '../../models/transaction_model.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/history_date_list.dart';
import '../../widgets/history_month_list.dart';

class CashInTab extends StatelessWidget {
  const CashInTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();

    final todayCashIn = p.todayCashIn;
    final unpaidCashIn = p.unpaidTransactions
        .where((t) =>
            t.type == TransactionType.gcash &&
            t.gcashType == GcashType.cashIn)
        .toList();

    final archivedByDate = p.archivedByDate;
    final archivedDates = archivedByDate.keys
        .where((k) => archivedByDate[k]!.any((t) =>
            t.type == TransactionType.gcash &&
            t.gcashType == GcashType.cashIn))
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final archivedCashIn = p.archivedTransactions
        .where((t) =>
            t.type == TransactionType.gcash &&
            t.gcashType == GcashType.cashIn)
        .toList();

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: kCashIn,
            child: TabBar(
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              tabs: [
                Tab(text: 'TODAY (${todayCashIn.length})'),
                Tab(text: 'UNPAID (${unpaidCashIn.length})'),
                const Tab(text: 'HISTORY'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                // TODAY
                _buildList(
                  transactions: todayCashIn,
                  emptyMessage: 'No Cash-In today.',
                  header: todayCashIn.isEmpty
                      ? null
                      : TotalHeader(
                          label: 'Today Charge',
                          value: formatPeso(p.dailyCashInCharge),
                          color: kCashIn,
                        ),
                ),

                // UNPAID
                _buildList(
                  transactions: unpaidCashIn,
                  emptyMessage: 'No unpaid Cash-In.',
                  showDate: true,
                ),

                // HISTORY WITH DAILY/MONTHLY SUB-TABS
                DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      TabBar(
                        indicatorColor: kCashIn,
                        labelColor: kCashIn,
                        unselectedLabelColor: Colors.black45,
                        tabs: const [
                          Tab(text: 'DAILY'),
                          Tab(text: 'MONTHLY'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            // DAILY
                            HistoryDateList(
                              archivedByDate: {
                                for (final k in archivedDates)
                                  k: archivedByDate[k]!
                                      .where((t) =>
                                          t.type == TransactionType.gcash &&
                                          t.gcashType == GcashType.cashIn)
                                      .toList(),
                              },
                              dates: archivedDates,
                              color: kCashIn,
                              totalLabel: 'Charge',
                              emptyMessage: 'No archived Cash-In yet.',
                              computeTotal: (txList) => txList.fold(
                                  0.0, (sum, t) => sum + (t.charge ?? 0)),
                            ),
                            // MONTHLY
                            HistoryMonthList(
                              allTransactions: archivedCashIn,
                              color: kCashIn,
                              totalLabel: 'Charge',
                              emptyMessage: 'No archived Cash-In yet.',
                              computeTotal: (txList) => txList.fold(
                                  0.0, (sum, t) => sum + (t.charge ?? 0)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList({
    required List transactions,
    required String emptyMessage,
    Widget? header,
    bool showDate = false,
  }) {
    if (transactions.isEmpty) return EmptyState(message: emptyMessage);
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: transactions.length + (header != null ? 1 : 0),
      itemBuilder: (context, i) {
        if (header != null && i == 0) return header!;
        final t = transactions[header != null ? i - 1 : i];
        return TransactionTile(transaction: t, showDate: showDate);
      },
    );
  }
}