import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/offline/hive_boxes.dart';
import '../../features/auth/auth_provider.dart';
import '../../core/models/loan.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/connectivity_banner.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../l10n/l10n.dart';
import '../../core/theme/app_palette.dart';

final loanDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, id) async {
  final api = ref.read(apiClientProvider);
  final box = Hive.box(HiveBoxes.loans);
  try {
    final response = await api.dio.get('${ApiEndpoints.loans}/$id');
    final data = Map<String, dynamic>.from(response.data as Map);
    await box.put('loan_detail_$id', data);
    return data;
  } catch (e) {
    final cached = box.get('loan_detail_$id');
    if (cached != null) return Map<String, dynamic>.from(cached as Map);
    rethrow;
  }
});

class LoanDetailScreen extends ConsumerWidget {
  final int loanId;
  const LoanDetailScreen({super.key, required this.loanId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loanAsync = ref.watch(loanDetailProvider(loanId));

    return Scaffold(
      backgroundColor: context.palette.slate50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          context.l10n.loanDetails,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        actions: [
          const ConnectivityBanner(compact: true),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.l10n.refresh,
            onPressed: () => ref.invalidate(loanDetailProvider(loanId)),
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
      body: loanAsync.when(
        loading: () => AppLoadingIndicator(message: context.l10n.loadingLoanDetails2),
        error: (e, _) => AppErrorWidget(
          message: context.l10n.couldNotLoadDetailsE(e),
          onRetry: () => ref.invalidate(loanDetailProvider(loanId)),
        ),
        data: (data) {
          final loan = Loan.fromJson(data);
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(loanDetailProvider(loanId)),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                _buildHeroCard(context, loan),
                const SizedBox(height: 16),
                _buildSummaryCard(context, loan),
                if (loan.schedules != null && loan.schedules!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildSchedule(context, loan.schedules!),
                ],
                if (loan.transactions != null && loan.transactions!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildTransactions(context, loan.transactions!),
                ],
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  Widget _buildHeroCard(BuildContext context, Loan loan) {
    final memberName = loan.memberName ?? context.l10n.member;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF0F766E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.palette.teal700.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: context.palette.surface.withValues(alpha: 0.15),
                child: Text(
                  memberName.isNotEmpty ? memberName[0].toUpperCase() : 'ল',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      memberName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.loanNoLoanno(loan.accountNo),
                      style: TextStyle(
                        color: context.palette.teal200,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: loan.status, isSmall: true),
            ],
          ),

          const Divider(color: Colors.white12, height: 28),

          Text(
            context.l10n.outstandingBalanceCollectable,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyFormatter.simple(loan.outstanding),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: context.palette.surface.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildHeroStat(context.l10n.principal, CurrencyFormatter.simple(loan.principalAmount)),
                Container(width: 1, height: 24, color: Colors.white12),
                _buildHeroStat(context.l10n.installment4, CurrencyFormatter.simple(loan.installmentAmount)),
                Container(width: 1, height: 24, color: Colors.white12),
                _buildHeroStat(context.l10n.totalPaid, CurrencyFormatter.simple(loan.totalPaid)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, Loan loan) {
    final progress = loan.principalAmount > 0 ? loan.totalPaid / loan.principalAmount : 0.0;
    return Container(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.slate200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.repaymentProgress,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 10,
              backgroundColor: context.palette.slate200,
              valueColor: AlwaysStoppedAnimation<Color>(context.palette.teal600),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.valueRepaid((progress * 100).toStringAsFixed(1)),
                style: TextStyle(color: context.palette.teal600, fontWeight: FontWeight.bold, fontSize: 12),
              ),
              Text(
                context.l10n.productValue(loan.productName ?? '-'),
                style: TextStyle(color: context.palette.grey600, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSchedule(BuildContext context, List<LoanSchedule> schedules) {
    return Container(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.slate200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.repaymentSchedule,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
          ),
          const SizedBox(height: 12),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(0.8),
              1: FlexColumnWidth(1.6),
              2: FlexColumnWidth(1.2),
              3: FlexColumnWidth(1.2),
              4: FlexColumnWidth(1.2),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: context.palette.slate300)),
                ),
                children: [
                  _tableHeader(context, context.l10n.no2),
                  _tableHeader(context, context.l10n.date),
                  _tableHeader(context, context.l10n.installment2),
                  _tableHeader(context, context.l10n.paid2),
                  _tableHeader(context, context.l10n.status),
                ],
              ),
              ...schedules.map((s) => TableRow(
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: context.palette.slate100)),
                    ),
                    children: [
                      _tableCell(context, '${s.installmentNo}'),
                      _tableCell(context, DateFormatter.display(s.dueDate)),
                      _tableCell(context, CurrencyFormatter.simple(s.total)),
                      _tableCell(context, CurrencyFormatter.simple(s.paid)),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: StatusBadge(status: s.status, isSmall: true),
                      ),
                    ],
                  )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactions(BuildContext context, List<LoanTransaction> txns) {
    return Container(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.slate200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.loanTransactionsLength(txns.length),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
          ),
          const SizedBox(height: 10),
          ...txns.map((t) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: t.type == 'repayment' ? context.palette.emerald50 : context.palette.blue50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        t.type == 'repayment' ? Icons.check_circle_outline_rounded : Icons.monetization_on_outlined,
                        color: t.type == 'repayment' ? context.palette.emerald600 : context.palette.blue600,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${t.txnNo} • ${t.type == 'repayment' ? 'কিস্তি আদায়' : 'ঋণ বিতরণ'}',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.slate900),
                          ),
                          Text(
                            DateFormatter.human(t.date, showTime: true),
                            style: TextStyle(fontSize: 10, color: context.palette.grey500),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.simple(t.amount),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: t.type == 'repayment' ? context.palette.emerald600 : context.palette.blue600,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _tableHeader(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Text(text, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: context.palette.slate600)),
      );

  Widget _tableCell(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Text(text, style: TextStyle(fontSize: 11, color: context.palette.slate900)),
      );
}
