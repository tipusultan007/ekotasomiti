import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/models/savings.dart';
import '../../features/auth/auth_provider.dart';
import '../../shared/helpers/app_strings.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/connectivity_banner.dart';
import '../../shared/widgets/account_picker.dart';
import '../../shared/widgets/member_avatar.dart';
import 'savings_detail_screen.dart';
import 'savings_list_screen.dart';
import '../../core/theme/app_palette.dart';

final activeSavingsProgramsProvider = FutureProvider<List<SavingsProgram>>((ref) async {
  final api = ref.read(apiClientProvider);
  try {
    final response = await api.dio.get(ApiEndpoints.savingsPrograms);
    final raw = response.data;
    List list = [];
    if (raw is List) {
      list = raw;
    } else if (raw is Map && raw['data'] != null) {
      list = raw['data'] as List;
    }
    return list.map((p) => SavingsProgram.fromJson(Map<String, dynamic>.from(p as Map))).toList();
  } catch (e) {
    debugPrint('Error loading savings programs: $e');
    return [];
  }
});

class SavingsCreateScreen extends ConsumerStatefulWidget {
  final int? initialMemberId;
  const SavingsCreateScreen({super.key, this.initialMemberId});

  @override
  ConsumerState<SavingsCreateScreen> createState() => _SavingsCreateScreenState();
}

class _SavingsCreateScreenState extends ConsumerState<SavingsCreateScreen> {
  final _formKey = GlobalKey<FormState>();

  final _searchController = TextEditingController();
  final _openingBalanceController = TextEditingController();
  final _minDepositController = TextEditingController();
  final _expectedDepositController = TextEditingController();
  final _notesController = TextEditingController();

  int? _selectedMemberId;
  /// Account (passbook) to open the savings in; null = a new account.
  int? _accountId;
  NewAccountNumber _newAccountNo = const NewAccountNumber();
  String _selectedMemberName = '';
  String _selectedAccountNumbers = '';
  String? _selectedMemberPhone;
  String? _selectedMemberPhoto;
  String? _selectedMemberArea;
  bool _isLoadingMember = false;

  SavingsProgram? _selectedProgram;
  DateTime _openingDate = DateTime.now();
  bool _isSubmitting = false;

  Timer? _debounce;
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialMemberId != null) {
      _selectedMemberId = widget.initialMemberId;
      _loadMemberDetails(widget.initialMemberId!);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _openingBalanceController.dispose();
    _minDepositController.dispose();
    _expectedDepositController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadMemberDetails(int memberId) async {
    setState(() => _isLoadingMember = true);
    try {
      final api = ref.read(apiClientProvider);
      final response = await api.dio.get('${ApiEndpoints.members}/$memberId');
      final data = response.data;
      final m = data['member'] as Map<String, dynamic>?;
      if (m != null && mounted) {
        setState(() {
          _selectedMemberName = m['name'] ?? '';
          _selectedAccountNumbers = m['account_numbers'] ?? '';
          _selectedMemberPhone = m['mobile'];
          _selectedMemberPhoto = m['photo_url'] ?? m['photo_path'];
          _selectedMemberArea = m['area']?['name'];
        });
      }
    } catch (e) {
      debugPrint('Error loading member info: $e');
    } finally {
      if (mounted) setState(() => _isLoadingMember = false);
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final api = ref.read(apiClientProvider);
        final response = await api.dio.get(
          ApiEndpoints.members,
          queryParameters: {'search': query.trim(), 'per_page': '15', 'status': 'active'},
        );
        final rawData = (response.data['data'] as List?) ?? [];
        if (mounted) {
          setState(() {
            _searchResults = rawData.map((m) => Map<String, dynamic>.from(m as Map)).toList();
            _isSearching = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _searchResults = [];
            _isSearching = false;
          });
        }
      }
    });
  }

  void _selectMember(Map<String, dynamic> m) {
    setState(() {
      _selectedMemberId = m['id'];
      _selectedMemberName = m['name'] ?? '';
      _selectedAccountNumbers = m['account_numbers'] ?? '';
      _selectedMemberPhone = m['mobile'];
      _selectedMemberPhoto = m['photo_url'] ?? m['photo_path'];
      _selectedMemberArea = m['area']?['name'];
      _searchResults = [];
      _searchController.clear();
    });
  }

  void _onProgramChanged(SavingsProgram? program) {
    setState(() {
      _selectedProgram = program;
      if (program != null) {
        final exp = program.expectedDeposit ?? program.minDeposit ?? 100;
        final minDep = program.minDeposit ?? 50;
        _expectedDepositController.text = exp > 0 ? exp.toStringAsFixed(0) : '';
        _minDepositController.text = minDep > 0 ? minDep.toStringAsFixed(0) : '';
        if (_openingBalanceController.text.isEmpty || _openingBalanceController.text == '0') {
          _openingBalanceController.text = exp > 0 ? exp.toStringAsFixed(0) : '0';
        }
      }
    });
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? context.palette.red600 : context.palette.emerald600,
      ),
    );
  }

  Future<void> _submit() async {

    if (_selectedMemberId == null) {
      _showSnackBar(context.l10n.pleaseSelectAMember, isError: true);
      return;
    }

    if (_selectedProgram == null) {
      _showSnackBar(context.l10n.pleaseSelectASavingsProgram2, isError: true);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final openingBalance = double.tryParse(_openingBalanceController.text.trim()) ?? 0;
    final minDeposit = double.tryParse(_minDepositController.text.trim()) ?? (_selectedProgram!.minDeposit ?? 0);
    final expectedDeposit = double.tryParse(_expectedDepositController.text.trim()) ?? (_selectedProgram!.expectedDeposit ?? 0);

    setState(() => _isSubmitting = true);

    try {
      final api = ref.read(apiClientProvider);
      final payload = {
        'member_id': _selectedMemberId,
        if (_accountId != null) 'account_id': _accountId,
        if (_accountId == null) ..._newAccountNo.formFields,
        'savings_program_id': _selectedProgram!.id,
        'opening_date': DateFormatter.api(_openingDate),
        'opening_balance': openingBalance,
        'min_deposit': minDeposit,
        'expected_deposit': expectedDeposit,
        'status': 'active',
        if (_notesController.text.trim().isNotEmpty) 'notes': _notesController.text.trim(),
      };

      final response = await api.dio.post(ApiEndpoints.savingsAccounts, data: payload);

      // Invalidate savings list cache
      ref.invalidate(savingsAccountsProvider('daily'));
      ref.invalidate(savingsAccountsProvider('weekly'));
      ref.invalidate(savingsAccountsProvider('monthly'));

      final accountData = response.data['account'] as Map<String, dynamic>?;
      final accountId = accountData?['id'] as int? ?? 0;
      final accountNo = accountData?['account_no']?.toString() ?? '';

      if (mounted) {
        _showSnackBar(
          context.l10n.savingsAccountAccountnoOpenedSuccessfully(accountNo),
        );
        if (accountId > 0) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => SavingsDetailScreen(accountId: accountId)),
          );
        } else {
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      if (mounted) {
        String errMsg = e.toString();
        if (e is DioException) {
          final data = e.response?.data;
          if (data is Map && data['message'] != null) {
            errMsg = data['message'].toString();
          } else if (data is Map && data['errors'] != null) {
            final errors = data['errors'] as Map;
            errMsg = errors.values.map((v) => (v is List ? v.join(', ') : v.toString())).join('\n');
          }
        }
        _showSnackBar(context.l10n.failedToOpenSavingsAccountErrmsg(errMsg), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }



  @override
  Widget build(BuildContext context) {
    final isBn = context.isBn;
    final programsAsync = ref.watch(activeSavingsProgramsProvider);

    return Scaffold(
      backgroundColor: context.palette.slate50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          context.l10n.openSavingsAccount2,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        actions: [
          const ConnectivityBanner(compact: true),
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              tooltip: context.l10n.menu,
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            // Member Section
            _buildMemberSection(isBn),
            const SizedBox(height: 16),

            // Account (passbook) the savings goes into
            if (_selectedMemberId != null) ...[
              AccountPicker(
                memberId: _selectedMemberId,
                value: _accountId,
                onChanged: (id) => setState(() => _accountId = id),
                onNewNumberChanged: (n) => _newAccountNo = n,
              ),
              const SizedBox(height: 16),
            ],

            // Program Selection
            _buildProgramSection(isBn, programsAsync),
            const SizedBox(height: 16),

            // Account Opening Parameters
            _buildParametersSection(isBn),
            const SizedBox(height: 16),

            // Notes / Remarks
            _buildNotesSection(isBn),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.account_balance_wallet_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            context.l10n.activateSavingsAccount,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberSection(bool isBn) {
    final hasSelectedMember = _selectedMemberId != null && _selectedMemberName.isNotEmpty;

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
            children: [
              Icon(Icons.person_rounded, color: context.palette.blue600, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.selectMember,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
              const Spacer(),
              if (hasSelectedMember && widget.initialMemberId == null)
                TextButton(
                  onPressed: () => setState(() {
                    _selectedMemberId = null;
                    _selectedMemberName = '';
                    _selectedAccountNumbers = '';
                    _selectedMemberPhone = null;
                    _selectedMemberPhoto = null;
                    _selectedMemberArea = null;
                  }),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                  child: Text(context.l10n.change, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoadingMember) ...[
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ),
          ] else if (hasSelectedMember) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.palette.blue50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.palette.blue200),
              ),
              child: Row(
                children: [
                  MemberAvatar(
                    name: _selectedMemberName,
                    photoUrl: _selectedMemberPhoto,
                    radius: 20,
                    fontSize: 15,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedMemberName,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.blue800),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              '${context.l10n.no} $_selectedAccountNumbers',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.palette.blue600),
                            ),
                            if (_selectedMemberPhone != null && _selectedMemberPhone!.isNotEmpty) ...[
                              Text(' • ', style: TextStyle(fontSize: 11, color: context.palette.blue300)),
                              Text(_selectedMemberPhone!, style: TextStyle(fontSize: 11, color: context.palette.grey700)),
                            ],
                            if (_selectedMemberArea != null) ...[
                              Text(' • ', style: TextStyle(fontSize: 11, color: context.palette.blue300)),
                              Text(_selectedMemberArea!, style: TextStyle(fontSize: 11, color: context.palette.grey700)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.check_circle_rounded, color: context.palette.blue600, size: 20),
                ],
              ),
            ),
          ] else ...[
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: context.l10n.searchByNamePhoneOrMember,
                hintStyle: TextStyle(color: context.palette.grey400, fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded, size: 20, color: context.palette.slate500),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: context.palette.slate50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              onChanged: _onSearchChanged,
            ),
            if (_isSearching) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
              ),
            ] else if (_searchResults.isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.only(top: 8),
                constraints: const BoxConstraints(maxHeight: 220),
                decoration: BoxDecoration(
                  color: context.palette.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.palette.slate200),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: _searchResults.length,
                  separatorBuilder: (_, _) => Divider(height: 1, color: context.palette.slate100),
                  itemBuilder: (ctx, i) {
                    final m = _searchResults[i];
                    final name = m['name'] ?? '';
                    final no = m['account_numbers'] ?? '';
                    final phone = m['mobile'] ?? '';
                    return ListTile(
                      dense: true,
                      leading: MemberAvatar(name: name, photoUrl: m['photo_url'] ?? m['photo_path'], radius: 16, fontSize: 12),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      subtitle: Text('$no • $phone', style: TextStyle(fontSize: 11, color: context.palette.grey600)),
                      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 12, color: context.palette.blue600),
                      onTap: () => _selectMember(m),
                    );
                  },
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildProgramSection(bool isBn, AsyncValue<List<SavingsProgram>> programsAsync) {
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
            children: [
              Icon(Icons.account_tree_rounded, color: context.palette.teal600, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.savingsSchemeProgram,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 14),
          programsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ),
            error: (e, _) => Text(
              context.l10n.failedToLoadProgramsE(e),
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
            data: (programs) {
              if (programs.isEmpty) {
                return Text(
                  context.l10n.noActiveSavingsProgramsFound,
                  style: TextStyle(color: context.palette.grey600, fontSize: 12),
                );
              }

              return Column(
                children: [
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    initialValue: _selectedProgram?.id,
                    decoration: _inputDeco(context.l10n.selectSavingsProgram2, context.l10n.select),
                    items: programs.map((p) {
                      final freqLabel = p.frequency == 'daily'
                          ? (context.l10n.daily)
                          : (p.frequency == 'weekly' ? (context.l10n.weekly) : (context.l10n.monthly));
                      final label = p.name.contains(freqLabel) ? p.name : '${p.name} ($freqLabel)';
                      return DropdownMenuItem<int>(
                        value: p.id,
                        child: Text(
                          label,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      );
                    }).toList(),
                    onChanged: (id) {
                      final p = programs.firstWhere((item) => item.id == id);
                      _onProgramChanged(p);
                    },
                    validator: (v) => v == null ? (context.l10n.programIsRequired2) : null,
                  ),
                  if (_selectedProgram != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.palette.teal50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: context.palette.teal200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildProgramBadge(
                            context.l10n.frequency,
                            _selectedProgram!.frequency == 'daily'
                                ? (context.l10n.daily)
                                : (_selectedProgram!.frequency == 'weekly' ? (context.l10n.weekly) : (context.l10n.monthly)),
                            context.palette.teal600,
                          ),
                          _buildProgramBadge(
                            context.l10n.expectedDeposit,
                            CurrencyFormatter.simple(_selectedProgram!.expectedDeposit ?? 0),
                            context.palette.blue600,
                          ),
                          _buildProgramBadge(
                            context.l10n.minDeposit,
                            CurrencyFormatter.simple(_selectedProgram!.minDeposit ?? 0),
                            context.palette.orange600,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProgramBadge(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: context.palette.grey600)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color)),
      ],
    );
  }

  Widget _buildParametersSection(bool isBn) {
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
            children: [
              Icon(Icons.tune_rounded, color: context.palette.indigo500, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.accountDetailsInitialDeposit,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Opening Date Picker
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _openingDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (picked != null) setState(() => _openingDate = picked);
            },
            borderRadius: BorderRadius.circular(10),
            child: InputDecorator(
              decoration: _inputDeco(context.l10n.openingDate, ''),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(DateFormatter.display(_openingDate), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  Icon(Icons.calendar_today_rounded, size: 16, color: context.palette.blue600),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Opening Balance (Initial cash deposit)
          TextFormField(
            controller: _openingBalanceController,
            keyboardType: TextInputType.number,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: context.palette.emerald600),
            decoration: _inputDeco(
              context.l10n.openingBalanceInitialDepositCash,
              '0.00',
            ).copyWith(
              prefixIcon: Icon(Icons.monetization_on_outlined, color: context.palette.emerald600, size: 20),
            ),
            validator: (v) {
              if (v != null && v.trim().isNotEmpty) {
                final d = double.tryParse(v);
                if (d == null || d < 0) {
                  return context.l10n.enterValidAmount;
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Expected and Min Deposit overrides
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expectedDepositController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDeco(context.l10n.expectedDeposit2, '100'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _minDepositController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDeco(context.l10n.minDepositLimit, '50'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection(bool isBn) {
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
            children: [
              Icon(Icons.notes_rounded, color: context.palette.slate500, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.remarksNotesOptional2,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            decoration: _inputDeco(context.l10n.additionalDetails, context.l10n.enterAnyNotes2),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(fontSize: 12, color: context.palette.grey700),
      hintStyle: TextStyle(fontSize: 12, color: context.palette.grey400),
      filled: true,
      fillColor: context.palette.slate50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.palette.slate200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.palette.slate200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.palette.blue600, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    );
  }
}
