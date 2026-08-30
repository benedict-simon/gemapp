import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/shared_widgets.dart';
import '../utils/helpers.dart';
import '../models/transaction_model.dart';
import '../widgets/history_date_list.dart';
import '../widgets/history_month_list.dart';

class GastosScreen extends StatefulWidget {
  const GastosScreen({super.key});

  @override
  State<GastosScreen> createState() => _GastosScreenState();
}

class _GastosScreenState extends State<GastosScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();

    final todayGastos = p.todayGastos;

    final archivedByDate = p.archivedByDate;
    final archivedDates = archivedByDate.keys
        .where((k) => archivedByDate[k]!
            .any((t) => t.type == TransactionType.gastos))
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final archivedGastos = p.archivedTransactions
        .where((t) => t.type == TransactionType.gastos)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'TODAY (${todayGastos.length})'),
            const Tab(text: 'HISTORY'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TODAY
          todayGastos.isEmpty
              ? const EmptyState(message: 'No gastos today.')
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: todayGastos.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return TotalHeader(
                        label: 'Today\'s Expenses',
                        value: formatPeso(p.dailyGastosTotal),
                        color: kGastosColor,
                      );
                    }
                    return TransactionTile(transaction: todayGastos[i - 1]);
                  },
                ),

          // HISTORY WITH DAILY/MONTHLY SUB-TABS
          DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  indicatorColor: kGastosColor,
                  labelColor: kGastosColor,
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
                                .where((t) => t.type == TransactionType.gastos)
                                .toList(),
                        },
                        dates: archivedDates,
                        color: kGastosColor,
                        totalLabel: 'Spent',
                        emptyMessage: 'No archived gastos yet.',
                        computeTotal: (txList) =>
                            txList.fold(0.0, (sum, t) => sum + t.total),
                      ),
                      // MONTHLY
                      HistoryMonthList(
                        allTransactions: archivedGastos,
                        color: kGastosColor,
                        totalLabel: 'Spent',
                        emptyMessage: 'No archived gastos yet.',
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
}