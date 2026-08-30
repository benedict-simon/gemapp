import 'package:flutter/material.dart';
import '../../utils/helpers.dart';
import 'cash_in.dart';
import 'cash_out.dart';

class GcashScreen extends StatefulWidget {
  const GcashScreen({super.key});

  @override
  State<GcashScreen> createState() => _GcashScreenState();
}

class _GcashScreenState extends State<GcashScreen>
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('GCash'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(
              icon: Icon(Icons.arrow_downward, size: 16),
              text: 'CASH-IN',
            ),
            Tab(
              icon: Icon(Icons.arrow_upward, size: 16),
              text: 'CASH-OUT',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          CashInTab(),
          CashOutTab(),
        ],
      ),
    );
  }
}