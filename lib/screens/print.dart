import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/shared_widgets.dart';
import '../utils/helpers.dart';
import '../widgets/history_date_list.dart';
import '../widgets/history_month_list.dart';

class PrintScreen extends StatefulWidget {
  const PrintScreen({super.key});

  @override
  State<PrintScreen> createState() => _PrintScreenState();
}

class _PrintScreenState extends State<PrintScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();

    final todayPrint = p.todayPrint;
    final unpaidPrint = p.unpaidTransactions
        .where((t) => t.type.index == 0)
        .toList();
    final archivedByDate = p.archivedByDate;
    final archivedPrintDates = archivedByDate.keys
        .where((k) => archivedByDate[k]!.any((t) => t.type.index == 0))
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final archivedPrint = p.archivedTransactions
        .where((t) => t.type.index == 0)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Print'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'TODAY (${todayPrint.length})'),
            Tab(text: 'UNPAID (${unpaidPrint.length})'),
            const Tab(text: 'HISTORY'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TODAY
          _buildList(
            transactions: todayPrint,
            emptyMessage: 'No print transactions today.',
            header: todayPrint.isEmpty
                ? null
                : TotalHeader(
                    label: 'Today\'s Revenue',
                    value: formatPeso(p.dailyPrintTotal),
                    color: kPrintColor,
                  ),
          ),

          // UNPAID
          _buildList(
            transactions: unpaidPrint,
            emptyMessage: 'No unpaid print transactions.',
            showDate: true,
          ),

          // HISTORY WITH DAILY/MONTHLY SUB-TABS
          DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  indicatorColor: kPrintColor,
                  labelColor: kPrintColor,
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
                          for (final k in archivedPrintDates)
                            k: archivedByDate[k]!
                                .where((t) => t.type.index == 0)
                                .toList(),
                        },
                        dates: archivedPrintDates,
                        color: kPrintColor,
                        totalLabel: 'Revenue',
                        emptyMessage: 'No archived print transactions yet.',
                        computeTotal: (txList) =>
                            txList.fold(0.0, (sum, t) => sum + t.total),
                      ),
                      // MONTHLY
                      HistoryMonthList(
                        allTransactions: archivedPrint,
                        color: kPrintColor,
                        totalLabel: 'Revenue',
                        emptyMessage: 'No archived print transactions yet.',
                        computeTotal: (txList) =>
                            txList.fold(0.0, (sum, t) => sum + t.total),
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