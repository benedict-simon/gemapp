import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/helpers.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_tile.dart';
import 'settings/settings_screen.dart';
import 'notes/notes_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final monthly = p.monthlyTotals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.note_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotesScreen()),
            ),
            tooltip: 'Notes',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => p.loadAll(),
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // ── Today label ──────────────────────────────────────────
            _SectionHeader(
              label: 'TODAY',
              subtitle: formatDay(DateTime.now()),
            ),
            const SizedBox(height: 8),

            // ── Print card ───────────────────────────────────────────
            _SummaryCard(
              title: 'PRINT',
              icon: Icons.print,
              color: kPrintColor,
              rows: [
                _Row('Today\'s Revenue', formatPeso(p.dailyPrintTotal)),
                _Row('Revenue for this Month', formatPeso(monthly['print'] ?? 0)),
                _Row('Transactions Today', '${p.todayPrint.length}'),
              ],
            ),
            const SizedBox(height: 10),

            // ── GCash card ───────────────────────────────────────────
            _SummaryCard(
              title: 'GCASH',
              icon: Icons.account_balance_wallet,
              color: kAccent,
              rows: [
                _Row('Today\'s Total Charge',
                    formatPeso(p.dailyCashInCharge + p.dailyCashOutCharge)),
                _Row('Monthly Total Charge',
                    formatPeso((monthly['cashIn'] ?? 0) + (monthly['cashOut'] ?? 0))),
              ],
              children: [
                const Divider(height: 20),
                _SubRow(
                  label: 'Cash-In',
                  color: kCashIn,
                  rows: [
                    _Row('Today\'s Charge', formatPeso(p.dailyCashInCharge)),
                    _Row('Today\'s Volume', formatPeso(p.dailyCashInVolume)),
                    _Row('Monthly Charge', formatPeso(monthly['cashIn'] ?? 0)),
                  ],
                ),
                const SizedBox(height: 8),
                _SubRow(
                  label: 'Cash-Out',
                  color: kCashOut,
                  rows: [
                    _Row('Today\'s Charge', formatPeso(p.dailyCashOutCharge)),
                    _Row('Today\'s Volume', formatPeso(p.dailyCashOutVolume)),
                    _Row('Monthly Charge', formatPeso(monthly['cashOut'] ?? 0)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // ── Gastos card ──────────────────────────────────────────
            _SummaryCard(
              title: 'GASTOS',
              icon: Icons.receipt_long,
              color: kGastosColor,
              rows: [
                _Row('Today\'s Expenses', formatPeso(p.dailyGastosTotal)),
                _Row('Transactions Today', '${p.todayGastos.length}'),
              ],
            ),
            const SizedBox(height: 10),

            // ── Unpaid summary ───────────────────────────────────────
            if (p.unpaidTransactions.isNotEmpty) ...[
              _SummaryCard(
                title: 'UNPAID',
                icon: Icons.warning_amber_rounded,
                color: kUnpaid,
                rows: [
                  _Row('Pending Transactions', '${p.unpaidTransactions.length}'),
                  _Row(
                    'Total Unpaid',
                    formatPeso(p.unpaidTransactions.fold(
                        0.0,
                        (sum, t) => sum +
                            (t.type == TransactionType.gcash
                                ? (t.charge ?? 0)
                                : t.total))),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],

            // ── Recent transactions ──────────────────────────────────
            _SectionHeader(label: 'RECENT TODAY'),
            const SizedBox(height: 4),
            if (p.todayTransactions.isEmpty)
              const _EmptyHint(message: 'No transactions yet today.')
            else
              ...p.todayTransactions
                  .take(5)
                  .map((t) => TransactionTile(transaction: t)),

            if (p.todayTransactions.length > 5)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: Text(
                    '+ ${p.todayTransactions.length - 5} more — go to each tab to see all',
                    style: const TextStyle(color: Colors.black45, fontSize: 12),
                  ),
                ),
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────

class _Row {
  final String label;
  final String value;
  const _Row(this.label, this.value);
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final String? subtitle;
  const _SectionHeader({required this.label, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black45,
                  letterSpacing: 1.2)),
          if (subtitle != null) ...[
            const SizedBox(width: 8),
            Text(subtitle!,
                style: const TextStyle(fontSize: 11, color: Colors.black38)),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<_Row> rows;
  final List<Widget> children;

  const _SummaryCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.rows,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 6),
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: color,
                        letterSpacing: 0.8)),
              ],
            ),
            const SizedBox(height: 10),
            ...rows.map((r) => _DataRow(label: r.label, value: r.value)),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final String label;
  final String value;

  const _DataRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
          Text(value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SubRow extends StatelessWidget {
  final String label;
  final Color color;
  final List<_Row> rows;

  const _SubRow({
    required this.label,
    required this.color,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: color,
                  letterSpacing: 0.8)),
          const SizedBox(height: 6),
          ...rows.map((r) => _DataRow(label: r.label, value: r.value)),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String message;
  const _EmptyHint({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Text(message,
            style: const TextStyle(color: Colors.black38, fontSize: 13)),
      ),
    );
  }
}