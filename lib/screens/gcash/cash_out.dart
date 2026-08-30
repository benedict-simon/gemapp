import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/transaction_tile.dart';
import '../../utils/helpers.dart';
import '../../models/transaction_model.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/history_date_list.dart';
import '../../widgets/history_month_list.dart';

class CashOutTab extends StatelessWidget {
  const CashOutTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();

    final todayCashOut = p.todayCashOut;
    final unpaidCashOut = p.unpaidTransactions
        .where((t) =>
            t.type == TransactionType.gcash &&
            t.gcashType == GcashType.cashOut)
        .toList();
    final unclaimedCashOut = p.unclaimedTransactions;

    final archivedByDate = p.archivedByDate;
    final archivedDates = archivedByDate.keys
        .where((k) => archivedByDate[k]!.any((t) =>
            t.type == TransactionType.gcash &&
            t.gcashType == GcashType.cashOut))
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final archivedCashOut = p.archivedTransactions
        .where((t) =>
            t.type == TransactionType.gcash &&
            t.gcashType == GcashType.cashOut)
        .toList();

    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Container(
            color: kCashOut,
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              tabs: [
                Tab(text: 'TODAY (${todayCashOut.length})'),
                Tab(text: 'UNPAID (${unpaidCashOut.length})'),
                Tab(text: 'UNCLAIMED (${unclaimedCashOut.length})'),
                const Tab(text: 'HISTORY'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                // TODAY
                _buildList(
                  transactions: todayCashOut,
                  emptyMessage: 'No Cash-Out today.',
                  header: todayCashOut.isEmpty
                      ? null
                      : TotalHeader(
                          label: 'Today Charge',
                          value: formatPeso(p.dailyCashOutCharge),
                          color: kCashOut,
                        ),
                ),

                // UNPAID
                _buildList(
                  transactions: unpaidCashOut,
                  emptyMessage: 'No unpaid Cash-Out.',
                  showDate: true,
                ),

                // UNCLAIMED
                _buildList(
                  transactions: unclaimedCashOut,
                  emptyMessage: 'No unclaimed Cash-Out.',
                  showDate: true,
                ),

                // HISTORY WITH DAILY/MONTHLY SUB-TABS
                DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      TabBar(
                        indicatorColor: kCashOut,
                        labelColor: kCashOut,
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
                                          t.gcashType == GcashType.cashOut)
                                      .toList(),
                              },
                              dates: archivedDates,
                              color: kCashOut,
                              totalLabel: 'Charge',
                              emptyMessage: 'No archived Cash-Out yet.',
                              computeTotal: (txList) => txList.fold(
                                  0.0, (sum, t) => sum + (t.charge ?? 0)),
                            ),
                            // MONTHLY
                            HistoryMonthList(
                              allTransactions: archivedCashOut,
                              color: kCashOut,
                              totalLabel: 'Charge',
                              emptyMessage: 'No archived Cash-Out yet.',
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