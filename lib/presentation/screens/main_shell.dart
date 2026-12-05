import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/presentation/screens/bill_add/bill_add_screen.dart';
import 'package:finals_billeave/presentation/screens/home/home_screen.dart';
import 'package:finals_billeave/presentation/screens/profile/profile_screen.dart';
import 'package:finals_billeave/theme/app_theme.dart';
import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/utils/bills_changed_notif.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0; // 0 = Bills, 1 = Profile

  final _billsChanged = BillsChangedNotifier();

  @override
  void dispose() {
    _billsChanged.dispose();
    super.dispose();
  }

  Future<void> _openAddBill() async {
    // await Navigator.push<Object?>(
    //   context,
    //   MaterialPageRoute(builder: (_) => const AddBillScreen()),
    // );
    // _billsChanged.value++;
    final saved = await Navigator.push<Bill>(
      context,
      MaterialPageRoute(builder: (_) => const AddBillScreen()),
    );
    if (!mounted) return;
    if (saved != null) setState(() => _index = 0);
    _billsChanged.notify(month: saved?.billingMonth);
  }

  @override
  Widget build(BuildContext context) {
    // hide the + while typing: the keyboard would push it up over the page.
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(refresh: _billsChanged),
          _index == 1 ? const ProfileScreen() : const SizedBox.shrink(),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: keyboardOpen
          ? null
          : SizedBox(
              width: 64,
              height: 64,
              child: FloatingActionButton(
                onPressed: _openAddBill,
                shape: const CircleBorder(),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 3,
                child: const Icon(Icons.add, size: 36),
              ),
            ),

      // the notch cut out around +
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        height: 68,
        padding: EdgeInsets.zero,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          children: [
            Expanded(
              child: _NavItem(
                icon: Icons.receipt_long,
                label: 'Bills',
                selected: _index == 0,
                onTap: () => setState(() => _index = 0),
              ),
            ),
            const SizedBox(width: 88),
            Expanded(
              child: _NavItem(
                icon: Icons.account_circle,
                label: 'Profile',
                selected: _index == 1,
                onTap: () => setState(() => _index = 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 30,
            // unselected icon is a faded teal
            color: selected ? AppColors.primary : const Color(0x80157879),
          ),
          const SizedBox(height: 2),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: selected ? 1 : 0,
            // show text and icon when selected
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
