import 'dart:async';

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
    this.onNewNumberChanged,
  });

  final int? memberId;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool forLoan;

  /// Called with the number for a new account (pre-filled, or typed by hand).
  final ValueChanged<NewAccountNumber>? onNewNumberChanged;

  @override
  ConsumerState<AccountPicker> createState() => _AccountPickerState();
}

class _AccountPickerState extends ConsumerState<AccountPicker> {
  List<Map<String, dynamic>> _accounts = [];
  String _nextNo = '';
  int? _memberAreaId;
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
        _memberAreaId = data['member_area_id'] as int?;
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
        if (widget.value == null && widget.onNewNumberChanged != null && !_loading && _memberAreaId != null) ...[
          const SizedBox(height: 14),
          NewAccountNumberField(
            key: ValueKey('new-account-no-${widget.memberId}'),
            areaId: _memberAreaId,
            onChanged: widget.onNewNumberChanged!,
          ),
        ],
      ],
    );
  }
}

/// The number for a new account: [number] as typed (null if empty), [suggested]
/// is the pre-filled next free number, [taken] is true if the typed number is used.
class NewAccountNumber {
  const NewAccountNumber({this.number, this.suggested, this.taken = false});

  final int? number;
  final int? suggested;
  final bool taken;

  /// Fields to send with the create request.
  Map<String, String> get formFields => {
        if (number != null) 'new_account_no': '$number',
        if (suggested != null) 'suggested_account_no': '$suggested',
      };
}

/// Number field for a new account: pre-filled with the next free number in the
/// area, editable for paper-passbook numbers, checked live against existing accounts.
class NewAccountNumberField extends ConsumerStatefulWidget {
  const NewAccountNumberField({super.key, required this.areaId, required this.onChanged});

  final int? areaId;
  final ValueChanged<NewAccountNumber> onChanged;

  @override
  ConsumerState<NewAccountNumberField> createState() => _NewAccountNumberFieldState();
}

class _NewAccountNumberFieldState extends ConsumerState<NewAccountNumberField> {
  final _controller = TextEditingController();
  Timer? _debounce;
  int? _suggested;
  bool? _available;
  bool _checking = false;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _loadSuggestion();
  }

  @override
  void didUpdateWidget(covariant NewAccountNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.areaId != widget.areaId) _loadSuggestion();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _query({int? no}) async {
    final api = ref.read(apiClientProvider);
    final res = await api.dio.get('/accounts/check-number', queryParameters: {
      'area_id': ?widget.areaId,
      if (no != null) 'no': no,
    });
    return Map<String, dynamic>.from(res.data['data'] as Map);
  }

  Future<void> _loadSuggestion() async {
    try {
      final data = await _query();
      if (!mounted) return;
      final next = int.tryParse('${data['next_no']}');
      final typedByHand = _controller.text.isNotEmpty && int.tryParse(_controller.text) != _suggested;
      setState(() => _suggested = next);
      if (!typedByHand && next != null) _controller.text = '$next';
      _check();
    } catch (_) {
      // Offline or server error: leave the field empty; the server picks the next number.
    }
  }

  void _onTyped(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _check);
  }

  Future<void> _check() async {
    final n = int.tryParse(_controller.text.trim());
    if (n == null || n == _suggested) {
      setState(() {
        _available = n == null ? null : true;
        _checking = false;
      });
      _report(n, taken: false);
      return;
    }
    final mine = ++_seq;
    setState(() => _checking = true);
    try {
      final data = await _query(no: n);
      if (!mounted || mine != _seq) return;
      final available = data['available'] == true;
      setState(() {
        _available = available;
        _checking = false;
      });
      _report(n, taken: !available);
    } catch (_) {
      if (!mounted || mine != _seq) return;
      setState(() {
        _available = null;
        _checking = false;
      });
      _report(n, taken: false);
    }
  }

  void _report(int? n, {required bool taken}) =>
      widget.onChanged(NewAccountNumber(number: n, suggested: _suggested, taken: taken));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final n = int.tryParse(_controller.text.trim());
    final padded = n == null ? '' : '$n'.padLeft(5, '0');

    String? helper;
    String? error;
    if (_checking) {
      helper = l10n.accountNoChecking;
    } else if (n != null && n == _suggested) {
      helper = '✓ ${l10n.acShort} $padded — ${l10n.accountNoNextFree}';
    } else if (_available == true) {
      helper = '✓ ${l10n.acShort} $padded — ${l10n.accountNoAvailable}';
    } else if (_available == false) {
      error = '${l10n.acShort} $padded — ${l10n.accountNoTaken}';
    }

    return TextFormField(
      controller: _controller,
      keyboardType: TextInputType.number,
      onChanged: _onTyped,
      decoration: InputDecoration(
        labelText: l10n.newAccountNoLabel,
        prefixIcon: const Icon(Icons.pin_outlined),
        helperText: helper ?? l10n.newAccountNoHelp,
        helperMaxLines: 2,
        helperStyle: TextStyle(color: helper != null && helper.startsWith('✓') ? context.palette.green700 : null),
        errorText: error,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (_) => _available == false ? l10n.accountNoTaken : null,
    );
  }
}
