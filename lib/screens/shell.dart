import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state.dart';
import 'dashboard.dart';
import 'print.dart';
import 'gcash/gcash.dart';
import 'gastos.dart';
import '../overlays/print_overlay.dart';
import '../overlays/gcash_overlay.dart';
import '../overlays/gastos_overlay.dart';
import '../utils/helpers.dart';


import 'package:flutter/material.dart';
import '../services/pin_service.dart';
import 'login.dart';

class AppShellWrapper extends StatefulWidget {
  const AppShellWrapper({super.key});

  @override
  State<AppShellWrapper> createState() => _AppShellWrapperState();
}

class _AppShellWrapperState extends State<AppShellWrapper>
    with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PinService.updateLastActive();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      final expired = await PinService.isSessionExpired();
      if (expired && mounted) {
        await PinService.clearLastActive();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      } else {
        PinService.updateLastActive();
      }
    } else if (state == AppLifecycleState.paused) {
      // Timestamp is already saved, nothing extra needed
    }
  }

  @override
  Widget build(BuildContext context) => const AppShell();
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const _screens = [
    DashboardScreen(),
    PrintScreen(),
    GcashScreen(),
    GastosScreen(),
  ];

  static const _labels = ['Dashboard', 'Print', 'GCash', 'Gastos'];

  static const _icons = [
    Icons.dashboard_outlined,
    Icons.print_outlined,
    Icons.account_balance_wallet_outlined,
    Icons.receipt_long_outlined,
  ];

  static const _activeIcons = [
    Icons.dashboard,
    Icons.print,
    Icons.account_balance_wallet,
    Icons.receipt_long,
  ];

  void _showAddOverlay(BuildContext context, int tabIndex) {
    Widget overlay;
    switch (tabIndex) {
      case 1:
        overlay = const PrintOverlay();
        break;
      case 2:
        overlay = const GcashOverlay();
        break;
      case 3:
        overlay = const GastosOverlay();
        break;
      default:
        // Dashboard: show type picker first
        _showTypePicker(context);
        return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => overlay,
    );
  }

  void _showTypePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Add Transaction', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _PickerTile(
                  icon: Icons.print,
                  label: 'Print / Xerox',
                  color: kPrintColor,
                  onTap: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (_) => const PrintOverlay(),
                    );
                  },
                ),
                _PickerTile(
                  icon: Icons.account_balance_wallet,
                  label: 'GCash',
                  color: kAccent,
                  onTap: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (_) => const GcashOverlay(),
                    );
                  },
                ),
                _PickerTile(
                  icon: Icons.receipt_long,
                  label: 'Gastos',
                  color: kGastosColor,
                  onTap: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (_) => const GastosOverlay(),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavState>();

    return Scaffold(
      body: IndexedStack(
        index: nav.currentIndex,
        children: _screens,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOverlay(context, nav.currentIndex),
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              // Left 2 tabs
              ...List.generate(2, (i) => Expanded(
                child: _NavItem(
                  icon: _icons[i],
                  activeIcon: _activeIcons[i],
                  label: _labels[i],
                  selected: nav.currentIndex == i,
                  onTap: () => nav.setIndex(i),
                ),
              )),
              // FAB space
              const SizedBox(width: 72),
              // Right 2 tabs
              ...List.generate(2, (i) => Expanded(
                child: _NavItem(
                  icon: _icons[i + 2],
                  activeIcon: _activeIcons[i + 2],
                  label: _labels[i + 2],
                  selected: nav.currentIndex == i + 2,
                  onTap: () => nav.setIndex(i + 2),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            selected ? activeIcon : icon,
            color: selected ? kPrimary : Colors.grey,
            size: 22,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: selected ? kPrimary : Colors.grey,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.12),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}