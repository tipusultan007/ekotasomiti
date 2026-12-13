import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_endpoints.dart';
import '../../features/auth/auth_provider.dart';
import '../../shared/helpers/app_strings.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../core/theme/app_palette.dart';

final settlementsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final api = ref.read(apiClientProvider);
  try {
    final response = await api.dio.get(ApiEndpoints.settlements);
    final rawData = (response.data['data'] as List?) ?? [];
    return rawData.map((s) => Map<String, dynamic>.from(s as Map)).toList();
  } catch (e) {
    debugPrint('settlementsProvider error: $e');
    return [];
  }
});

double _parseAmount(dynamic val) {
  if (val == null) return 0.0;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString()) ?? 0.0;
}

class SettlementScreen extends ConsumerStatefulWidget {
  const SettlementScreen({super.key});

  @override
  ConsumerState<SettlementScreen> createState() => _SettlementScreenState();
}

class _SettlementScreenState extends ConsumerState<SettlementScreen> {
  String _selectedStatus = 'all'; // 'all', 'submitted', 'received', 'rejected'

  @override
  Widget build(BuildContext context) {
    final isBn = context.isBn;
    final settlementsAsync = ref.watch(settlementsProvider);

    return Scaffold(
      backgroundColor: context.palette.slate50,
      appBar: AppBar(
        leading: Navigator.canPop(context) ? const BackButton() : null,
        title: Text(
          context.l10n.cashSettlementClosing,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.l10n.refresh,
            onPressed: () => ref.invalidate(settlementsProvider),
          ),
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              tooltip: context.l10n.menu,
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          _buildStatusBar(isBn),
          Expanded(
            child: settlementsAsync.when(
              loading: () => Center(
                child: AppLoadingIndicator(message: context.l10n.loadingSettlements),
              ),
              error: (e, _) => Center(
                child: AppErrorWidget(
                  message: context.l10n.failedToLoadSettlementsE(e),
                  onRetry: () => ref.invalidate(settlementsProvider),
                ),
              ),
              data: (settlements) {
                final filtered = _selectedStatus == 'all'
                    ? settlements
                    : settlements.where((s) => (s['status'] ?? '').toString().toLowerCase() == _selectedStatus).toList();

                if (filtered.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(settlementsProvider),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 80),
                          child: EmptyState(
                            icon: Icons.account_balance_wallet_outlined,
                            message: context.l10n.noCashSettlementsFoundForThis,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(settlementsProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _buildSettlementCard(filtered[index], isBn),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateSettlementModal(context),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: Text(context.l10n.newSettlement, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        elevation: 3,
      ),
      bottomNavigationBar: Navigator.canPop(context) ? const AppBottomNav(currentIndex: 4) : null,
    );
  }

  Widget _buildStatusBar(bool isBn) {
    return Container(
      color: context.palette.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Row(
        children: [
          _buildFilterChip('all', context.l10n.all),
          const SizedBox(width: 8),
          _buildFilterChip('submitted', context.l10n.pending),
          const SizedBox(width: 8),
          _buildFilterChip('received', context.l10n.receivedClosed),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String status, String label) {
    final isSelected = _selectedStatus == status;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedStatus = status),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? context.palette.slate900 : context.palette.slate100,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? Colors.white : context.palette.slate600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettlementCard(Map<String, dynamic> s, bool isBn) {
    final total = _parseAmount(s['total_collection']);
    final submitted = _parseAmount(s['cash_submitted']);
    final remaining = _parseAmount(s['remaining_cash']);
    final savings = _parseAmount(s['savings_collection']);
    final loans = _parseAmount(s['loan_collection']);
    final status = (s['status'] ?? 'submitted').toString();
    final isReceived = status == 'received';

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
          onTap: () => _showSettlementDetailSheet(s, isBn),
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
                        color: isReceived ? context.palette.emerald50 : context.palette.amber50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isReceived ? Icons.verified_outlined : Icons.pending_actions_outlined,
                        color: isReceived ? context.palette.emerald600 : context.palette.amber600,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s['settlement_no'] ?? 'STL-UNKNOWN',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.calendar_today_outlined, size: 12, color: context.palette.slate500),
                              const SizedBox(width: 4),
                              Text(
                                DateFormatter.human(s['settlement_date']),
                                style: TextStyle(fontSize: 11, color: context.palette.slate500, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(status: status),
                  ],
                ),

                Divider(height: 24, color: context.palette.slate100),

                Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        label: context.l10n.totalCollection2,
                        amount: total,
                        color: context.palette.slate900,
                      ),
                    ),
                    Container(width: 1, height: 32, color: context.palette.slate200),
                    Expanded(
                      child: _buildMetricTile(
                        label: context.l10n.submitted,
                        amount: submitted,
                        color: context.palette.emerald600,
                        isBold: true,
                      ),
                    ),
                    if (remaining > 0) ...[
                      Container(width: 1, height: 32, color: context.palette.slate200),
                      Expanded(
                        child: _buildMetricTile(
                          label: context.l10n.remaining,
                          amount: remaining,
                          color: context.palette.red600,
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _buildSubPill(context.l10n.savings, savings, context.palette.blue600),
                          _buildSubPill(context.l10n.navLoans, loans, context.palette.teal600),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: isReceived && s['receiver'] != null
                          ? Text(
                              context.l10n.receivedByName(s['receiver']['name'] ?? context.l10n.cashier),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: TextStyle(fontSize: 10, color: context.palette.emerald600, fontWeight: FontWeight.bold),
                            )
                          : Text(
                              context.l10n.awaitingVerification,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: TextStyle(fontSize: 10, color: context.palette.amber600, fontWeight: FontWeight.w500),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTile({required String label, required double amount, required Color color, bool isBold = false}) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: context.palette.slate500, fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(
          CurrencyFormatter.simple(amount),
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildSubPill(String label, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: ${CurrencyFormatter.simple(amount)}',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  void _showSettlementDetailSheet(Map<String, dynamic> s, bool isBn) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: context.palette.grey300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s['settlement_no'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(DateFormatter.human(s['settlement_date']), style: TextStyle(fontSize: 12, color: context.palette.grey600)),
                  ],
                ),
                StatusBadge(status: s['status'] ?? ''),
              ],
            ),
            const Divider(height: 24),
            _detailRow(context.l10n.savingsCollection, CurrencyFormatter.simple(_parseAmount(s['savings_collection']))),
            _detailRow(context.l10n.loanInstallments, CurrencyFormatter.simple(_parseAmount(s['loan_collection']))),
            _detailRow(context.l10n.otherCollection, CurrencyFormatter.simple(_parseAmount(s['other_collection']))),
            const Divider(height: 16),
            _detailRow(context.l10n.totalCollection, CurrencyFormatter.simple(_parseAmount(s['total_collection'])), bold: true),
            _detailRow(context.l10n.cashSubmitted, CurrencyFormatter.simple(_parseAmount(s['cash_submitted'])), bold: true, color: context.palette.emerald600),
            _detailRow(context.l10n.remainingVariance, CurrencyFormatter.simple(_parseAmount(s['remaining_cash'])), color: context.palette.red600),
            if (s['notes'] != null && s['notes'].toString().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: context.palette.slate50, borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.notes2, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.palette.slate600)),
                    const SizedBox(height: 4),
                    Text(s['notes'].toString(), style: TextStyle(fontSize: 12, color: context.palette.slate900)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(context.l10n.close),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: context.palette.slate600, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.w900 : FontWeight.bold, color: color ?? context.palette.slate900)),
        ],
      ),
    );
  }

  void _openCreateSettlementModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _CreateSettlementSheet(),
    );
  }
}

class _CreateSettlementSheet extends ConsumerStatefulWidget {
  const _CreateSettlementSheet();

  @override
  ConsumerState<_CreateSettlementSheet> createState() => _CreateSettlementSheetState();
}

class _CreateSettlementSheetState extends ConsumerState<_CreateSettlementSheet> {
  final _formKey = GlobalKey<FormState>();

  DateTime _settlementDate = DateTime.now();

  final _savingsController = TextEditingController(text: '0.00');
  final _loanController = TextEditingController(text: '0.00');
  final _otherController = TextEditingController(text: '0.00');
  final _cashSubmittedController = TextEditingController(text: '0.00');
  final _notesController = TextEditingController();

  bool _loadingPreview = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _fetchLivePreview();
    _cashSubmittedController.addListener(() => setState(() {}));
    _otherController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _savingsController.dispose();
    _loanController.dispose();
    _otherController.dispose();
    _cashSubmittedController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchLivePreview() async {
    setState(() => _loadingPreview = true);
    try {
      final api = ref.read(apiClientProvider);
      final dateStr = DateFormatter.api(_settlementDate);
      final res = await api.dio.get(ApiEndpoints.settlementPreview, queryParameters: {'date': dateStr});
      final data = Map<String, dynamic>.from(res.data as Map);

      final savings = _parseAmount(data['savings_collection']);
      final loans = _parseAmount(data['loan_collection']);
      final total = _parseAmount(data['total_collection']);

      if (mounted) {
        setState(() {
          _savingsController.text = savings.toStringAsFixed(2);
          _loanController.text = loans.toStringAsFixed(2);
          _cashSubmittedController.text = total.toStringAsFixed(2);
        });
      }
    } catch (e) {
      debugPrint('Failed to load settlement preview: $e');
    } finally {
      if (mounted) setState(() => _loadingPreview = false);
    }
  }

  double get _computedTotal {
    final s = double.tryParse(_savingsController.text) ?? 0.0;
    final l = double.tryParse(_loanController.text) ?? 0.0;
    final o = double.tryParse(_otherController.text) ?? 0.0;
    return s + l + o;
  }

  double get _cashSubmitted => double.tryParse(_cashSubmittedController.text) ?? 0.0;
  double get _remainingVariance => _computedTotal - _cashSubmitted;

  Future<void> _submitSettlement() async {
    if (!_formKey.currentState!.validate()) return;

    if (_cashSubmitted <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.cashSubmittedMustBeGreaterThan),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    try {
      final api = ref.read(apiClientProvider);
      final res = await api.dio.post(ApiEndpoints.settlements, data: {
        'settlement_date': DateFormatter.api(_settlementDate),
        'savings_collection': double.tryParse(_savingsController.text) ?? 0.0,
        'loan_collection': double.tryParse(_loanController.text) ?? 0.0,
        'other_collection': double.tryParse(_otherController.text) ?? 0.0,
        'cash_submitted': _cashSubmitted,
        'notes': _notesController.text.trim(),
      });

      ref.invalidate(settlementsProvider);

      if (mounted) {
        nav.pop();
        final stlNo = res.data['settlement']?['settlement_no'] ?? '';
        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.settlementStlnoSubmittedSuccessfullyToBranch(stlNo),
                  ),
                ),
              ],
            ),
            backgroundColor: context.palette.emerald600,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.failedToSubmitSettlementE(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 16,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: context.palette.grey300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Icon(Icons.account_balance_wallet_rounded, color: context.palette.blue600, size: 22),
                const SizedBox(width: 8),
                Text(
                  context.l10n.cashSettlement,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: context.palette.slate900),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.depositCollectedCashToBranchCashier,
              style: TextStyle(fontSize: 12, color: context.palette.grey600),
            ),
            const SizedBox(height: 16),

            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _settlementDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => _settlementDate = picked);
                  _fetchLivePreview();
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: context.palette.slate50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.palette.slate200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.event_note_outlined, size: 20, color: context.palette.blue600),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.l10n.settlementDate, style: TextStyle(fontSize: 10, color: context.palette.slate500)),
                          const SizedBox(height: 2),
                          Text(
                            DateFormatter.display(_settlementDate),
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: context.palette.slate900),
                          ),
                        ],
                      ),
                    ),
                    Text(context.l10n.changeDate, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: context.palette.blue600)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.totalCollectionsAutoCalculated,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_loadingPreview)
                        const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      else
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white70),
                          onPressed: _fetchLivePreview,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: context.l10n.recalculate,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.simple(_computedTotal),
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                  const Divider(color: Colors.white12, height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.savings3, style: const TextStyle(color: Colors.white60, fontSize: 10)),
                            const SizedBox(height: 2),
                            Text(
                              CurrencyFormatter.simple(double.tryParse(_savingsController.text) ?? 0),
                              style: TextStyle(color: context.palette.blue300, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 24, color: Colors.white12),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.loanInstallments2, style: const TextStyle(color: Colors.white60, fontSize: 10)),
                            const SizedBox(height: 2),
                            Text(
                              CurrencyFormatter.simple(double.tryParse(_loanController.text) ?? 0),
                              style: TextStyle(color: context.palette.emerald300, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _cashSubmittedController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.palette.slate900),
              decoration: InputDecoration(
                labelText: context.l10n.cashSubmittedToVault,
                prefixText: '৳ ',
                hintText: '0.00',
                filled: true,
                fillColor: context.palette.slate50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue600, width: 1.5)),
                suffixIcon: TextButton(
                  onPressed: () => setState(() => _cashSubmittedController.text = _computedTotal.toStringAsFixed(2)),
                  child: Text(context.l10n.exactAmount, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return context.l10n.pleaseEnterAmount;
                final val = double.tryParse(v);
                if (val == null || val <= 0) return context.l10n.enterAValidAmount;
                return null;
              },
            ),

            const SizedBox(height: 10),

            if (_remainingVariance == 0)
              _buildVarianceCard(
                icon: Icons.check_circle_rounded,
                color: context.palette.emerald600,
                bgColor: context.palette.emerald50,
                title: context.l10n.balancedExactMatch,
                subtitle: context.l10n.submittedCashMatchesCollectionAmountPerfectly,
              )
            else if (_remainingVariance > 0)
              _buildVarianceCard(
                icon: Icons.info_outline_rounded,
                color: context.palette.amber600,
                bgColor: context.palette.amber50,
                title: context.l10n.remainingCashValue(CurrencyFormatter.simple(_remainingVariance)),
                subtitle: context.l10n.thisBalanceWillRemainInYour,
              )
            else
              _buildVarianceCard(
                icon: Icons.add_circle_outline_rounded,
                color: context.palette.blue600,
                bgColor: context.palette.blue50,
                title: context.l10n.surplusCashValue(CurrencyFormatter.simple(-_remainingVariance)),
                subtitle: context.l10n.submittingMoreCashThanCollectionsRecorded,
              ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _notesController,
              maxLines: 2,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: context.l10n.notesOptional,
                hintText: context.l10n.eGHandedOverCenterCollection,
                hintStyle: TextStyle(color: context.palette.grey400, fontSize: 12),
                filled: true,
                fillColor: context.palette.slate50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _submitting ? null : _submitSettlement,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 2,
              ),
              child: _submitting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(context.l10n.submitSettlementToVault, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildVarianceCard({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
                const SizedBox(height: 1),
                Text(subtitle, style: TextStyle(fontSize: 11, color: color.withValues(alpha: 0.85))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
