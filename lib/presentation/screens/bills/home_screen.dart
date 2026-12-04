import 'package:finals_billeave/presentation/screens/bills/bill_details.dart';
import 'package:material_ui/material_ui.dart';
import 'package:finals_billeave/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/models/category.dart';

import 'package:finals_billeave/presentation/screens/bills/bill_add_screen.dart';
import 'package:finals_billeave/presentation/widgets/bill_card.dart';
import 'package:finals_billeave/presentation/widgets/bill_dropdown.dart';
import 'package:finals_billeave/presentation/widgets/bill_status_sectionheader.dart';

import 'package:finals_billeave/services/auth_service.dart';
import 'package:finals_billeave/services/bill_service.dart';
import 'package:finals_billeave/services/category_service.dart';
import 'package:finals_billeave/services/profile_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _billService = BillService();
  final _searchController = TextEditingController();

  // ---- State: everything the screen needs to remember ----
  late DateTime _month; // always the 1st of the selected month
  List<Bill> _bills = []; // the loaded bills for _month
  bool _loading = true;
  String? _error;
  BillStatus? _statusFilter; // null = all statuses
  String? _categoryFilter; // null = all categories
  String _name = '';
  List<Category> _categories = [];

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _statusOrder = [
    BillStatus.overdue,
    BillStatus.upcoming,
    BillStatus.paid,
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
    _loadBills();

    ProfileService().fetchName().then((name) {
      if (mounted) setState(() => _name = name);
    });
    _loadCategories();
  }

  void _loadCategories() {
    CategoryService().fetchCategories().then((categories) {
      if (mounted) setState(() => _categories = categories);
    });
  }

  // placeholder add bill action
  Future<void> _openAddBill() async {
    final added = await Navigator.push<Bill>(
      context,
      MaterialPageRoute(builder: (_) => const AddBillScreen()),
    );
    // The add page may have created a new category even without a bill
    _loadCategories();
    if (added != null) _reload(); // a bill was added: refresh the list
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openDetails(Bill bill) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BillDetailsScreen(bill: bill)),
    );
    // true = the bill was edited
    if (changed == true) _reload();
  }

  // ---- Loading bills (the only call that depends on the month) ----
  Future<void> _loadBills() async {
    final requestedMonth = _month;
    try {
      final bills = await _billService.fetchBills(requestedMonth);
      // ignore the result if the user already moved to another month
      if (!mounted || requestedMonth != _month) return;
      setState(() {
        _bills = bills;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || requestedMonth != _month) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _reload() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _loadBills();
  }

  void _changeMonth(int delta) {
    // DateTime rolls over correctly: month 13 becomes January next year
    _month = DateTime(_month.year, _month.month + delta, 1);
    _reload();
  }

  // ---- Checkbox: mark a bill paid / unpaid ----
  Future<void> _togglePaid(Bill bill, bool isPaid) async {
    final index = _bills.indexWhere((b) => b.id == bill.id);
    if (index == -1) return;

    // update the screen immediately so the checkbox feels instant
    setState(() => _bills[index] = bill.copyWith(isPaid: isPaid));

    try {
      // save to Supabase in the background
      await _billService.setPaid(bill.id, isPaid);
    } catch (e) {
      // if saving failed, put the old value back and tell the user
      if (!mounted) return;
      final i = _bills.indexWhere((b) => b.id == bill.id);
      if (i != -1) setState(() => _bills[i] = bill);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update the bill. Try again.')),
      );
    }
  }

  // ---- Search, status, category: filtered in Dart on the loaded list ----
  List<Bill> _applyFilters(List<Bill> bills) {
    final query = _searchController.text.trim().toLowerCase();

    return bills.where((bill) {
      if (_statusFilter != null && bill.status != _statusFilter) return false;
      if (_categoryFilter != null && bill.categoryId != _categoryFilter) {
        return false;
      }
      if (query.isNotEmpty) {
        final text = '${bill.categoryName} ${bill.notes ?? ''}'.toLowerCase();
        if (!text.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // temporary add button (remove once navbar has one)
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddBill,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildMonthSelector(),
                  const SizedBox(height: 8),
                  _buildSearchBar(),
                  const SizedBox(height: 8),
                  _buildFilters(),
                  Expanded(child: _buildBillList()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(30, topInset + 16, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome,',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  _name.isEmpty ? ' ' : _name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.momoTrustDisplay(
                    fontSize: 36,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // temporary logout button: remove once the navbar has one.
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => AuthService().signOut(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(fontSize: 16),
      decoration: const InputDecoration(
        hintText: 'Search bills...',
        prefixIcon: Icon(Icons.search),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => _changeMonth(-1),
        ),
        Text(
          '${_monthNames[_month.month - 1]} ${_month.year}',
          style: GoogleFonts.momoTrustDisplay(fontSize: 22),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () => _changeMonth(1),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PillDropdown<BillStatus>(
          label: 'Status',
          value: _statusFilter,
          options: const {
            BillStatus.overdue: 'Overdue',
            BillStatus.upcoming: 'Upcoming',
            BillStatus.paid: 'Paid',
          },
          onChanged: (value) => setState(() => _statusFilter = value),
        ),
        PillDropdown<String>(
          label: 'Category',
          value: _categoryFilter,
          options: {for (final c in _categories) c.id: c.name},
          onChanged: (value) => setState(() => _categoryFilter = value),
        ),
      ],
    );
  }

  Widget _buildBillList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Could not load bills.\n$_error', textAlign: TextAlign.center),
            TextButton(onPressed: _reload, child: const Text('Retry')),
          ],
        ),
      );
    }

    final shown = _applyFilters(_bills);
    if (shown.isEmpty) {
      return const Center(child: Text('No bills found'));
    }

    // group into status sections
    final children = <Widget>[];
    for (final status in _statusOrder) {
      final group = shown.where((bill) => bill.status == status).toList();
      if (group.isEmpty) continue;

      children.add(StatusSectionHeader(status: status));
      for (final bill in group) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BillCard(
              bill: bill,
              onChanged: (value) => _togglePaid(bill, value),
              onTap: () => _openDetails(bill),
            ),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: children,
    );
  }
}
