import 'package:material_ui/material_ui.dart';

import 'package:finals_billeave/models/bill.dart';
import 'package:finals_billeave/models/category.dart';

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
  late Future<List<Bill>> _billsFuture; // the bills for _month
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

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
    _billsFuture = _billService.fetchBills(_month);

    // Small one-off loads: fetch, then setState to redraw with the result.
    ProfileService().fetchName().then((name) {
      if (mounted) setState(() => _name = name);
    });
    CategoryService().fetchCategories().then((categories) {
      if (mounted) setState(() => _categories = categories);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---- Month: this is the only filter that hits the database ----
  void _changeMonth(int delta) {
    setState(() {
      // DateTime rolls over correctly: month 13 becomes January next year
      _month = DateTime(_month.year, _month.month + delta, 1);
      _billsFuture = _billService.fetchBills(_month);
    });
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

  double _remainingDue(List<Bill> bills) {
    return bills
        .where((bill) => !bill.isPaid)
        .fold(0.0, (sum, bill) => sum + bill.amountDue);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_name.isEmpty ? 'Home' : 'Welcome, $_name'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().signOut(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildMonthSelector(),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              // redraw on every keystroke so the list re-filters
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search bills',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            _buildFilters(),
            const SizedBox(height: 12),
            Expanded(child: _buildBillList()),
          ],
        ),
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
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
      children: [
        Expanded(
          child: DropdownButton<BillStatus?>(
            isExpanded: true,
            value: _statusFilter,
            items: [
              const DropdownMenuItem(value: null, child: Text('All statuses')),
              for (final status in BillStatus.values)
                DropdownMenuItem(value: status, child: Text(status.name)),
            ],
            onChanged: (value) => setState(() => _statusFilter = value),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: DropdownButton<String?>(
            isExpanded: true,
            value: _categoryFilter,
            items: [
              const DropdownMenuItem(
                value: null,
                child: Text('All categories'),
              ),
              for (final category in _categories)
                DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name),
                ),
            ],
            onChanged: (value) => setState(() => _categoryFilter = value),
          ),
        ),
      ],
    );
  }

  Widget _buildBillList() {
    return FutureBuilder<List<Bill>>(
      future: _billsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('Could not load bills.\n${snapshot.error}'),
          );
        }

        final allBills = snapshot.data!;
        final shown = _applyFilters(allBills);

        return Column(
          children: [
            // total uses ALL of the month's bills, not just the filtered ones
            Text(
              'Remaining due: ${_remainingDue(allBills).toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: shown.isEmpty
                  ? const Center(child: Text('No bills found'))
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final bill = shown[index];
                        // Placeholder row: replace with your Figma BillCard later
                        return Card(
                          child: ListTile(
                            title: Text(bill.categoryName),
                            subtitle: Text(bill.notes ?? ''),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(bill.amountDue.toStringAsFixed(2)),
                                Text(bill.status.name),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
