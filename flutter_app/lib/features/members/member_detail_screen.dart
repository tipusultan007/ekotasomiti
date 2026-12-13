import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/offline/hive_boxes.dart';
import '../../features/auth/auth_provider.dart';
import '../../core/models/member.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/connectivity_banner.dart';
import '../../shared/widgets/member_avatar.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import 'member_edit_screen.dart';
import '../savings/savings_create_screen.dart';
import '../loan_application/loan_application_screen.dart';
import '../../l10n/l10n.dart';
import '../../core/theme/app_palette.dart';

final memberDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, id) async {
  final api = ref.read(apiClientProvider);
  final box = Hive.box(HiveBoxes.members);
  try {
    final response = await api.dio.get('${ApiEndpoints.members}/$id');
    final data = Map<String, dynamic>.from(response.data as Map);
    await box.put('member_detail_$id', data);
    return data;
  } catch (e) {
    final cached = box.get('member_detail_$id');
    if (cached != null) return Map<String, dynamic>.from(cached as Map);
    rethrow;
  }
});

class MemberDetailScreen extends ConsumerWidget {
  final int memberId;
  const MemberDetailScreen({super.key, required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberAsync = ref.watch(memberDetailProvider(memberId));

    return Scaffold(
      backgroundColor: context.palette.slate50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          context.l10n.memberProfile,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        actions: [
          const ConnectivityBanner(compact: true),
          if (memberAsync.hasValue && memberAsync.value != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: context.l10n.editProfile,
              onPressed: () {
                final m = Member.fromJson(Map<String, dynamic>.from(memberAsync.value!['member'] as Map));
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MemberEditScreen(member: m)),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.l10n.refresh,
            onPressed: () => ref.invalidate(memberDetailProvider(memberId)),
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
      body: memberAsync.when(
        loading: () => AppLoadingIndicator(message: context.l10n.loadingMemberDetails),
        error: (e, _) => AppErrorWidget(
          message: context.l10n.couldNotLoadDetailsE2(e),
          onRetry: () => ref.invalidate(memberDetailProvider(memberId)),
        ),
        data: (data) {
          final m = Member.fromJson(Map<String, dynamic>.from(data['member'] as Map));
          final rawTxns = (data['recent_transactions'] as List?) ?? [];
          final transactions = rawTxns.map((t) => Map<String, dynamic>.from(t as Map)).toList();

          final totalSavings = m.savingsAccounts?.fold<double>(0, (sum, a) => sum + a.currentBalance) ?? 0.0;
          final totalLoanOutstanding = m.loans?.fold<double>(0, (sum, l) => sum + l.outstanding) ?? 0.0;

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(memberDetailProvider(memberId)),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                _buildHeroProfile(context, m),
                const SizedBox(height: 14),
                _buildFinancialSummary(context, totalSavings, totalLoanOutstanding),
                const SizedBox(height: 14),
                _buildMemberActionButtons(context, m),
                const SizedBox(height: 16),
                _buildPersonalInfoCard(context, m),
                const SizedBox(height: 16),
                _buildSavingsSection(context, m.id, m.savingsAccounts ?? []),
                const SizedBox(height: 16),
                _buildLoansSection(context, m.id, m.loans ?? []),
                if (transactions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildTransactionsSection(context, transactions),
                ],
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }

  Widget _buildHeroProfile(BuildContext context, Member m) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.palette.blue900.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              // Large Avatar with Member Image & Camera Badge
              MemberAvatar(
                name: m.name,
                photoUrl: m.photoUrl,
                radius: 29,
                fontSize: 22,
                backgroundColor: context.palette.blue600,
                border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 2.5),
                showCameraBadge: true,
                onCameraTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MemberEditScreen(member: m)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: context.palette.surface.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            m.accountNumbers,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        if (m.area != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            m.area!.name,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              StatusBadge(status: m.status),
            ],
          ),
          const Divider(color: Colors.white12, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (m.mobile != null && m.mobile!.isNotEmpty)
                Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 13, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      m.mobile!,
                      style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                )
              else
                const SizedBox.shrink(),
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MemberEditScreen(member: m)),
                ),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: context.palette.surface.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_outlined, size: 13, color: Colors.white),
                      SizedBox(width: 4),
                      Text(context.l10n.editProfile2, style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialSummary(BuildContext context, double totalSavings, double totalLoans) {
    return Row(
      children: [
        // Total Savings Box
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.palette.slate200),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: context.palette.emerald50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(Icons.savings_outlined, color: context.palette.emerald600, size: 16),
                    ),
                    const SizedBox(width: 6),
                    Text(context.l10n.totalSavings2, style: TextStyle(fontSize: 11, color: context.palette.grey600, fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.simple(totalSavings),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: context.palette.emerald600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Total Loans Box
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.palette.slate200),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: context.palette.teal50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(Icons.monetization_on_outlined, color: context.palette.teal600, size: 16),
                    ),
                    const SizedBox(width: 6),
                    Text(context.l10n.outstandingLoanBalance, style: TextStyle(fontSize: 11, color: context.palette.grey600, fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.simple(totalLoans),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: context.palette.teal600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoCard(BuildContext context, Member m) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.personalInformation,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MemberEditScreen(member: m)),
                ),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_outlined, size: 13, color: context.palette.blue600),
                      SizedBox(width: 3),
                      Text(
                        context.l10n.edit,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: context.palette.blue600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (m.nameBn != null && m.nameBn!.isNotEmpty) ...[
            _buildInfoRow(context, Icons.translate_rounded, context.l10n.nameInBangla2, m.nameBn!),
            Divider(height: 16, color: context.palette.slate100),
          ],
          _buildInfoRow(context, Icons.phone_outlined, context.l10n.mobileNumber2, m.mobile ?? context.l10n.notProvided, isPhone: true),
          Divider(height: 16, color: context.palette.slate100),
          _buildInfoRow(context, Icons.badge_outlined, context.l10n.nationalIdNid, m.nid ?? '-'),
          Divider(height: 16, color: context.palette.slate100),
          if (m.gender != null && m.gender!.isNotEmpty) ...[
            _buildInfoRow(context, Icons.wc_outlined, context.l10n.gender, m.gender == 'female' ? context.l10n.female : (m.gender == 'male' ? context.l10n.male : m.gender!)),
            Divider(height: 16, color: context.palette.slate100),
          ],
          if (m.dob != null && m.dob!.isNotEmpty) ...[
            _buildInfoRow(context, Icons.cake_outlined, context.l10n.dateOfBirth2, DateFormatter.display(m.dob!)),
            Divider(height: 16, color: context.palette.slate100),
          ],
          if (m.occupation != null && m.occupation!.isNotEmpty) ...[
            _buildInfoRow(context, Icons.work_outline_rounded, context.l10n.occupation, m.occupation!),
            Divider(height: 16, color: context.palette.slate100),
          ],
          if (m.fatherHusbandName != null && m.fatherHusbandName!.isNotEmpty) ...[
            _buildInfoRow(context, Icons.family_restroom_outlined, context.l10n.fatherSHusbandSName, m.fatherHusbandName!),
            Divider(height: 16, color: context.palette.slate100),
          ],
          _buildInfoRow(context, Icons.location_on_outlined, context.l10n.address2, m.address ?? '-'),
          Divider(height: 16, color: context.palette.slate100),
          _buildInfoRow(context, Icons.map_outlined, context.l10n.somitiArea, m.area?.name ?? '-'),
          Divider(height: 16, color: context.palette.slate100),
          _buildInfoRow(context, Icons.person_pin_outlined, context.l10n.assignedOfficer, m.fieldOfficer?.name ?? '-'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value, {bool isPhone = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: context.palette.slate500),
        const SizedBox(width: 10),
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: context.palette.slate500, fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isPhone ? context.palette.blue700 : context.palette.slate900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberActionButtons(BuildContext context, Member m) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.savings_rounded, size: 16),
            label: Text(context.l10n.openSavingsAccount3, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.palette.blue600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 1,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SavingsCreateScreen(initialMemberId: m.id)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.monetization_on_rounded, size: 16),
            label: Text(context.l10n.loanApplication, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.palette.teal600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 1,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LoanApplicationScreen(initialMemberId: m.id)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSavingsSection(BuildContext context, int memberId, List<SavingsAccountInfo> accounts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.savingsAccounts2,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: context.palette.slate900),
            ),
            Row(
              children: [
                if (accounts.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: context.palette.blue50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      context.l10n.lengthActive(accounts.length),
                      style: TextStyle(color: context.palette.blue600, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SavingsCreateScreen(initialMemberId: memberId)),
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.palette.blue50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: context.palette.blue200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 14, color: context.palette.blue600),
                        SizedBox(width: 2),
                        Text(
                          context.l10n.newAccount2,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.palette.blue600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (accounts.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.palette.slate200),
            ),
            child: Column(
              children: [
                Icon(Icons.account_balance_wallet_outlined, size: 36, color: context.palette.grey400),
                const SizedBox(height: 8),
                Text(
                  context.l10n.noSavingsAccounts,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: context.palette.slate600),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.openANewSavingsAccountFor,
                  style: TextStyle(fontSize: 11, color: context.palette.grey500),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(context.l10n.openAccount),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.palette.blue600,
                    side: BorderSide(color: context.palette.blue600),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SavingsCreateScreen(initialMemberId: memberId)),
                  ),
                ),
              ],
            ),
          )
        else
          ...accounts.map((a) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.palette.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.palette.slate200),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.palette.blue50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.account_balance_wallet_rounded, color: context.palette.blue600, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.accountNo,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.blue700),
                          ),
                          Text(
                            a.programName ?? context.l10n.savingsScheme2,
                            style: TextStyle(fontSize: 11, color: context.palette.grey600),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.simple(a.currentBalance),
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.emerald600),
                        ),
                        Text(context.l10n.balance2, style: TextStyle(fontSize: 10, color: context.palette.grey500)),
                      ],
                    ),
                  ],
                ),
              )),
      ],
    );
  }

  Widget _buildLoansSection(BuildContext context, int memberId, List<LoanInfo> loans) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.loanAccounts2,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: context.palette.slate900),
            ),
            Row(
              children: [
                if (loans.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: context.palette.teal50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      context.l10n.lengthLoans(loans.length),
                      style: TextStyle(color: context.palette.teal600, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => LoanApplicationScreen(initialMemberId: memberId)),
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.palette.teal50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: context.palette.teal200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 14, color: context.palette.teal600),
                        SizedBox(width: 2),
                        Text(
                          context.l10n.newLoan,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.palette.teal600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (loans.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.palette.slate200),
            ),
            child: Column(
              children: [
                Icon(Icons.monetization_on_outlined, size: 36, color: context.palette.grey400),
                const SizedBox(height: 8),
                Text(
                  context.l10n.noActiveLoans,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: context.palette.slate600),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.applyForANewLoanFor,
                  style: TextStyle(fontSize: 11, color: context.palette.grey500),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.post_add_rounded, size: 16),
                  label: Text(context.l10n.applyForLoan2),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.palette.teal600,
                    side: BorderSide(color: context.palette.teal600),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => LoanApplicationScreen(initialMemberId: memberId)),
                  ),
                ),
              ],
            ),
          )
        else
          ...loans.map((l) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.palette.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.palette.slate200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: context.palette.teal50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.monetization_on_rounded, color: context.palette.teal600, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.accountNo,
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.teal700),
                              ),
                              Text(
                                l.productName ?? context.l10n.loanProduct2,
                                style: TextStyle(fontSize: 11, color: context.palette.grey600),
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(status: l.status, isSmall: true),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.palette.slate50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildLoanSubStat(context, context.l10n.principal, CurrencyFormatter.simple(l.principalAmount)),
                          _buildLoanSubStat(context, context.l10n.installmentAmount2, CurrencyFormatter.simple(l.installmentAmount)),
                          _buildLoanSubStat(context, context.l10n.outstanding2, CurrencyFormatter.simple(l.outstanding), isPrimary: true),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
      ],
    );
  }

  Widget _buildLoanSubStat(BuildContext context, String label, String value, {bool isPrimary = false}) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: context.palette.grey500)),
        const SizedBox(height: 1),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isPrimary ? context.palette.teal600 : context.palette.slate900,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsSection(BuildContext context, List<Map<String, dynamic>> transactions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.recentTransactions,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: context.palette.slate900),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: context.palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.palette.slate200),
          ),
          child: Column(
            children: transactions.asMap().entries.map((entry) {
              final idx = entry.key;
              final t = entry.value;
              final isDepositOrRepay = t['type'] == 'deposit' || t['type'] == 'repayment';
              final amount = double.tryParse('${t['amount'] ?? 0}') ?? 0;
              final typeName = t['type'] == 'deposit'
                  ? context.l10n.savingsDeposit2
                  : (t['type'] == 'repayment' ? context.l10n.loanInstallment : (t['type'] == 'withdraw' ? context.l10n.savingsWithdrawal : t['type']));

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: isDepositOrRepay ? context.palette.emerald50 : context.palette.red50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            isDepositOrRepay ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                            color: isDepositOrRepay ? context.palette.emerald600 : context.palette.red600,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${t['txn_no'] ?? ''} • $typeName',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: context.palette.slate900),
                              ),
                              Text(
                                DateFormatter.human(t['date'] ?? t['txn_date'] ?? t['created_at'], showTime: true),
                                style: TextStyle(fontSize: 10, color: context.palette.grey500),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${isDepositOrRepay ? '+' : '-'}${CurrencyFormatter.simple(amount)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: isDepositOrRepay ? context.palette.emerald600 : context.palette.red600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (idx < transactions.length - 1)
                    Divider(height: 1, indent: 48, color: context.palette.slate100),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
