import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_endpoints.dart';
import '../../core/theme/app_palette.dart';
import '../../features/auth/auth_provider.dart';
import '../../l10n/l10n.dart';

/// Picks the member account (passbook) a new savings account or loan goes into.
///
/// `null` means "open a new account". Savings and loans can share one account
/// number; a loan prefers an account without an active loan (one loan per account).
class AccountPicker extends ConsumerStatefulWidget {
  const AccountPicker({
    super.key,
    required this.memberId,
    required this.value,
    required this.onChanged,
    this.forLoan = false,
  });

  final int? memberId;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool forLoan;

  @override
  ConsumerState<AccountPicker> createState() => _AccountPickerState();
}

class _AccountPickerState extends ConsumerState<AccountPicker> {
  List<Map<String, dynamic>> _accounts = [];
  String _nextNo = '';
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant AccountPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.memberId != widget.memberId) _load();
  }

  Future<void> _load() async {
    final memberId = widget.memberId;
    if (memberId == null) {
      setState(() => _accounts = []);
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final api = ref.read(apiClientProvider);
      final res = await api.dio.get('${ApiEndpoints.members}/$memberId/accounts');
      final data = Map<String, dynamic>.from(res.data['data'] as Map);
      final accounts = (data['accounts'] as List).map((a) => Map<String, dynamic>.from(a as Map)).toList();
      if (!mounted || memberId != widget.memberId) return;
      setState(() {
        _accounts = accounts;
        _nextNo = data['next_no']?.toString() ?? '';
        _loading = false;
      });
      // Default: the latest account that can take this product, else a new account.
      final usable = accounts.where((a) => !(widget.forLoan && a['has_active_loan'] == true)).toList();
      widget.onChanged(usable.isNotEmpty ? usable.last['id'] as int : null);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
      widget.onChanged(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (widget.memberId == null) return const SizedBox.shrink();

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LinearProgressIndicator(minHeight: 2),
      );
    }

    final items = <DropdownMenuItem<int?>>[
      for (final a in _accounts)
        DropdownMenuItem<int?>(
          value: a['id'] as int,
          child: Text(
            [
              '${l10n.acShort} ${a['account_no']}',
              if ((a['products'] ?? '').toString().isNotEmpty) a['products'],
              if (widget.forLoan && a['has_active_loan'] == true) l10n.accountHasActiveLoan,
            ].join(' • '),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      DropdownMenuItem<int?>(
        value: null,
        child: Text(
          _nextNo.isEmpty ? l10n.newAccountOption : l10n.newAccountNextNo(_nextNo),
          style: TextStyle(color: context.palette.blue700, fontWeight: FontWeight.w600),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int?>(
          key: ValueKey('account-picker-${widget.memberId}-${_accounts.length}'),
          initialValue: widget.value,
          isExpanded: true,
          items: items,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            labelText: l10n.memberNo,
            prefixIcon: const Icon(Icons.menu_book_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _failed ? l10n.accountListLoadFailed : l10n.sharedAccountHint,
          style: TextStyle(fontSize: 12, color: _failed ? context.palette.red600 : context.palette.slate500),
        ),
      ],
    );
  }
}
