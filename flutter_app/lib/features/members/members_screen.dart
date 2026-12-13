import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/offline/hive_boxes.dart';
import '../../features/auth/auth_provider.dart';
import '../../shared/helpers/app_strings.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/helpers/error_handler.dart';
import '../../shared/widgets/connectivity_banner.dart';
import '../../shared/widgets/member_avatar.dart';
import '../../shared/widgets/app_drawer.dart';
import 'member_detail_screen.dart';
import 'member_create_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../../core/theme/app_palette.dart';

final membersProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, search) async {
  final api = ref.read(apiClientProvider);
  final box = Hive.box(HiveBoxes.members);
  final params = <String, dynamic>{'per_page': '100'};
  if (search.isNotEmpty) params['search'] = search;
  try {
    final response = await api.dio.get(ApiEndpoints.members, queryParameters: params);
    final data = Map<String, dynamic>.from(response.data as Map);
    if (search.isEmpty) {
      await box.put('all_members', data);
    }
    return data;
  } catch (e) {
    final cached = box.get('all_members');
    if (cached != null) {
      final cachedMap = Map<String, dynamic>.from(cached as Map);
      if (search.isNotEmpty) {
        final rawList = (cachedMap['data'] as List?) ?? [];
        final list = rawList.map((m) => Map<String, dynamic>.from(m as Map)).toList();
        final q = search.toLowerCase();
        final filtered = list.where((m) {
          final name = (m['name'] ?? '').toString().toLowerCase();
          final no = (m['account_numbers'] ?? '').toString().toLowerCase();
          final mobile = (m['mobile'] ?? '').toString().toLowerCase();
          return name.contains(q) || no.contains(q) || mobile.contains(q);
        }).toList();
        return {'data': filtered, 'total': filtered.length};
      }
      return cachedMap;
    }
    rethrow;
  }
});

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  String _statusFilter = 'all'; // 'all', 'active', 'inactive'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(membersProvider(_search));
  }

  @override
  Widget build(BuildContext context) {
    final isBn = context.isBn;
    final membersAsync = ref.watch(membersProvider(_search));

    return Scaffold(
      backgroundColor: context.palette.slate50,
      appBar: AppBar(
        title: Text(
          context.l10n.members,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        actions: [
          const ConnectivityBanner(compact: true),
          IconButton(
            icon: const Icon(Icons.how_to_reg_rounded),
            tooltip: context.l10n.memberOnboarding,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OnboardingScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person_add_rounded),
            tooltip: context.l10n.createMember,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MemberCreateScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.l10n.refresh,
            onPressed: _refresh,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          const ConnectivityBanner(),
          Container(
            color: context.palette.surface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: context.palette.slate100,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: context.palette.slate200),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _search = v.trim()),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: context.l10n.searchByNameMemberNoOr,
                      hintStyle: TextStyle(color: context.palette.grey400, fontSize: 13),
                      prefixIcon: Icon(Icons.search_rounded, size: 18, color: context.palette.grey500),
                      suffixIcon: _search.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 16),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _search = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildFilterChip('all', context.l10n.allMembers),
                    const SizedBox(width: 6),
                    _buildFilterChip('active', context.l10n.active2),
                    const SizedBox(width: 6),
                    _buildFilterChip('inactive', context.l10n.inactive),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: membersAsync.when(
                loading: () => AppLoadingIndicator(
                  message: context.l10n.loadingMemberList,
                ),
                error: (e, _) => AppErrorWidget(
                  message: AppErrorHandler.getMessage(e, isBn: isBn),
                  onRetry: _refresh,
                ),
                data: (data) {
                  final rawData = (data['data'] as List?) ?? [];
                  final allMembers = rawData.map((m) => Map<String, dynamic>.from(m as Map)).toList();
                  if (allMembers.isEmpty) {
                    return EmptyState(message: context.l10n.noMembersFound);
                  }

                  final members = allMembers.where((m) {
                    final status = (m['status'] ?? 'active').toString().toLowerCase();
                    if (_statusFilter == 'active' && status != 'active') return false;
                    if (_statusFilter == 'inactive' && status == 'active') return false;
                    return true;
                  }).toList();

                  if (members.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(32),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_search_rounded, size: 48, color: context.palette.grey400),
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.noMembersMatchYourSearchCriteria,
                            style: TextStyle(color: context.palette.grey600),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    itemCount: members.length,
                    itemBuilder: (context, index) {
                      final m = members[index];
                      return _buildMemberCard(context, m, isBn);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded, size: 20),
        label: Text(
          context.l10n.newMember2,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MemberCreateScreen()),
        ),
      ),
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
          color: isSelected ? context.palette.slate900 : context.palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? context.palette.slate900 : context.palette.grey300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : context.palette.slate600,
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCard(BuildContext context, Map<String, dynamic> m, bool isBn) {
    final name = m['name'] ?? (context.l10n.unknown);
    final accountNumbers = (m['account_numbers'] ?? '').toString();
    final mobile = (m['mobile'] ?? '').toString();
    final areaName = m['area']?['name'] ?? '';
    final status = (m['status'] ?? 'active').toString();
    final isActive = status.toLowerCase() == 'active';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(14),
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
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MemberDetailScreen(memberId: m['id'])),
          ),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                MemberAvatar(
                  name: name,
                  photoUrl: m['photo_url'] ?? m['photo_path'],
                  radius: 22,
                  fontSize: 16,
                  backgroundColor: isActive ? context.palette.blue50 : context.palette.slate100,
                  textColor: isActive ? context.palette.blue600 : context.palette.slate500,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: context.palette.slate900,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          StatusBadge(status: status, isSmall: true),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            accountNumbers.isEmpty ? '' : '${context.l10n.acShort} $accountNumbers',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: context.palette.blue700,
                            ),
                          ),
                          if (mobile.isNotEmpty) ...[
                            if (accountNumbers.isNotEmpty) Text(' • ', style: TextStyle(fontSize: 12, color: context.palette.slate400)),
                            Icon(Icons.phone_outlined, size: 12, color: context.palette.grey600),
                            const SizedBox(width: 3),
                            Text(
                              mobile,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: context.palette.grey700,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (areaName.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 12, color: context.palette.grey500),
                            const SizedBox(width: 3),
                            Text(
                              areaName,
                              style: TextStyle(fontSize: 11, color: context.palette.grey500),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: context.palette.slate300, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
