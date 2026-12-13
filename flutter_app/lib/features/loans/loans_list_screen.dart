import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/offline/hive_boxes.dart';
import '../../features/auth/auth_provider.dart';
import '../../shared/helpers/app_strings.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/helpers/error_handler.dart';
import '../../shared/widgets/connectivity_banner.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import 'loan_detail_screen.dart';
import '../loan_application/loan_application_screen.dart';

import '../../core/theme/app_palette.dart';

final loansProvider = FutureProvider.family<Map<String, dynamic>, String>((
  ref,
  frequency,
) async {
  final api = ref.read(apiClientProvider);
  final box = Hive.box(HiveBoxes.loans);
  try {
    final response = await api.dio.get(
      ApiEndpoints.loans,
      queryParameters: {'frequency': frequency, 'per_page': '100'},
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    await box.put('loans_list_$frequency', data);
    return data;
  } catch (e) {
    final cached = box.get('loans_list_$frequency');
    if (cached != null) return Map<String, dynamic>.from(cached as Map);
    rethrow;
  }
});

class LoansListScreen extends ConsumerStatefulWidget {
  const LoansListScreen({super.key});

  @override
  ConsumerState<LoansListScreen> createState() => _LoansListScreenState();
}

class _LoansListScreenState extends ConsumerState<LoansListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBn = context.isBn;

    return Scaffold(
      backgroundColor: context.palette.slate50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          context.l10n.loanAccounts,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.post_add_rounded),
            tooltip: context.l10n.createLoan,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoanApplicationScreen()),
            ),
          ),
          const ConnectivityBanner(compact: true),
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              tooltip: context.l10n.menu,
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.palette.slate200),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: context.palette.slate500,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              dividerColor: Colors.transparent,
              tabs: [
                Tab(text: context.l10n.daily2),
                Tab(text: context.l10n.weekly2),
                Tab(text: context.l10n.monthly2),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          const ConnectivityBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: context.palette.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.palette.slate200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _search = v.trim()),
                    decoration: InputDecoration(
                      hintText: context.l10n.searchByLoanNoMemberName,
                      hintStyle: TextStyle(
                        color: context.palette.grey400,
                        fontSize: 13,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: context.palette.grey500,
                        size: 20,
                      ),
                      suffixIcon: _search.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _search = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', context.l10n.allLoans),
                      const SizedBox(width: 8),
                      _buildFilterChip('active', context.l10n.active),
                      const SizedBox(width: 8),
                      _buildFilterChip('overdue', context.l10n.overdue),
                      const SizedBox(width: 8),
                      _buildFilterChip('completed', context.l10n.closedSettled),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildList('daily', isBn),
                _buildList('weekly', isBn),
                _buildList('monthly', isBn),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.monetization_on_rounded, size: 20),
        label: Text(
          context.l10n.applyLoan2,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LoanApplicationScreen()),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _statusFilter == key;
    return InkWell(
      onTap: () => setState(() => _statusFilter = key),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : context.palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : context.palette.grey300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected
                ? Theme.of(context).colorScheme.onPrimary
                : context.palette.slate600,
          ),
        ),
      ),
    );
  }

  Widget _buildList(String frequency, bool isBn) {
    final loansAsync = ref.watch(loansProvider(frequency));

    return loansAsync.when(
      loading: () =>
          AppLoadingIndicator(message: context.l10n.loadingLoanDetails),
      error: (e, _) => AppErrorWidget(
        message: AppErrorHandler.getMessage(e, isBn: isBn),
        onRetry: () => ref.invalidate(loansProvider(frequency)),
      ),
      data: (data) {
        final rawLoans = (data['data'] as List?) ?? [];
        var loans = rawLoans
            .map((l) => Map<String, dynamic>.from(l as Map))
            .toList();

        if (_search.isNotEmpty) {
          loans = loans.where((l) {
            final search = _search.toLowerCase();
            final accountNo = (l['account_no'] ?? '').toLowerCase();
            final memberName = (l['member']?['name'] ?? '').toLowerCase();
            final accountNumbers = (l['member']?['account_numbers'] ?? '').toLowerCase();
            return accountNo.contains(search) ||
                memberName.contains(search) ||
                accountNumbers.contains(search);
          }).toList();
        }

        if (_statusFilter != 'all') {
          loans = loans.where((l) {
            final status = (l['status'] ?? 'active').toString().toLowerCase();
            if (_statusFilter == 'active')
              return status == 'active' || status == 'disbursed';
            if (_statusFilter == 'overdue')
              return status == 'overdue';
            if (_statusFilter == 'completed')
              return status == 'closed' || status == 'completed' || status == 'paid';
            return true;
          }).toList();
        }

        if (loans.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(loansProvider(frequency)),
            child: ListView(
              children: [
                const SizedBox(height: 60),
                EmptyState(
                  message: _search.isNotEmpty
                      ? (context.l10n.noLoansMatchingSearch(_search))
                      : (context.l10n.noLoanRecordsFound),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(loansProvider(frequency)),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: loans.length,
            itemBuilder: (context, index) => _buildLoanCard(loans[index], isBn),
          ),
        );
      },
    );
  }

  Widget _buildLoanCard(Map<String, dynamic> l, bool isBn) {
    final memberName = l['member']?['name'] ?? (context.l10n.member);
    final accountNumbers = l['member']?['account_numbers'] ?? '';
    final accountNo = l['account_no'] ?? '';
    final productName = l['product']?['name'] ?? (context.l10n.generalLoan);
    final outstanding = double.tryParse('${l['outstanding'] ?? 0}') ?? 0.0;
    final installment =
        double.tryParse('${l['installment_amount'] ?? 0}') ?? 0.0;
    final status = l['status'] ?? 'active';

    final latestRepayment = l['latest_repayment'] != null
        ? Map<String, dynamic>.from(l['latest_repayment'] as Map)
        : null;
    final lastPaymentDate =
        latestRepayment?['txn_date'] ??
        l['last_payment_date'] ??
        l['last_payment']?['txn_date'] ??
        l['last_payment_at'];
    final rawLastAmt = latestRepayment?['amount'] ?? l['last_payment_amount'];
    final lastPaymentAmount = rawLastAmt != null
        ? double.tryParse('$rawLastAmt')
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LoanDetailScreen(loanId: l['id']),
            ),
          ),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.palette.teal50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.monetization_on_rounded,
                        color: context.palette.teal600,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            memberName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: context.palette.slate900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$accountNo ${accountNumbers.isNotEmpty ? '• $accountNumbers' : ''}',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.palette.teal600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(status: status, isSmall: true),
                  ],
                ),

                Divider(height: 20, color: context.palette.slate100),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          productName,
                          style: TextStyle(
                            fontSize: 11,
                            color: context.palette.grey600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${context.l10n.installment2}: ${CurrencyFormatter.simple(installment)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.palette.slate600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.simple(outstanding),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: context.palette.teal600,
                          ),
                        ),
                        Text(
                          context.l10n.outstandingBalance,
                          style: TextStyle(
                            fontSize: 10,
                            color: context.palette.slate500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Last Payment Date strip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.palette.slate50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: context.palette.slate100),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 13,
                            color: lastPaymentDate != null
                                ? context.palette.teal600
                                : context.palette.slate400,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            context.l10n.lastPayment,
                            style: TextStyle(
                              fontSize: 11,
                              color: context.palette.grey600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        lastPaymentDate != null
                            ? '${DateFormatter.display(lastPaymentDate)}${lastPaymentAmount != null && lastPaymentAmount > 0 ? ' (${CurrencyFormatter.simple(lastPaymentAmount)})' : ''}'
                            : (context.l10n.noPaymentYet),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: lastPaymentDate != null
                              ? context.palette.slate900
                              : context.palette.slate400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
