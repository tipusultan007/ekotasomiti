import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/models/loan.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/member_avatar.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../loans/loans_list_screen.dart';
import '../loans/loan_detail_screen.dart';
import 'loan_application_provider.dart';
import 'widgets/loan_form_widgets.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/account_picker.dart';
import '../../core/theme/app_palette.dart';

export 'loan_application_provider.dart'
    show loanProductsProvider, membersSearchQueryProvider, membersSearchProvider, GuarantorFieldGroup, DocumentFieldGroup;

class LoanApplicationScreen extends ConsumerStatefulWidget {
  final int? initialMemberId;
  const LoanApplicationScreen({super.key, this.initialMemberId});

  @override
  ConsumerState<LoanApplicationScreen> createState() => _LoanApplicationScreenState();
}

class _LoanApplicationScreenState extends ConsumerState<LoanApplicationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _termController = TextEditingController();
  final _installmentController = TextEditingController();
  final _purposeController = TextEditingController();
  final _remarksController = TextEditingController();
  final _searchController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _fixedInterestController = TextEditingController();

  String _interestMode = 'percentage'; // 'percentage' or 'fixed'
  bool _isInstallmentManuallyEdited = false;
  Timer? _debounce;

  int? _selectedMemberId;
  /// Account (passbook) for the loan; null = a new account. One active loan per account.
  int? _accountId;
  NewAccountNumber _newAccountNo = const NewAccountNumber();
  String _selectedMemberName = '';
  String _selectedAccountNumbers = '';
  String? _selectedMemberPhone;
  String? _selectedMemberPhoto;

  LoanProduct? _selectedProduct;

  DateTime _applicationDate = DateTime.now();
  DateTime _disbursementDate = DateTime.now();
  DateTime _firstDueDate = DateTime.now().add(const Duration(days: 7));

  String _paymentMethod = 'cash';
  bool _submitting = false;

  final List<GuarantorFieldGroup> _guarantors = [];
  final List<DocumentFieldGroup> _documents = [];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_onAmountOrTermChanged);
    _termController.addListener(_onAmountOrTermChanged);
    _interestRateController.addListener(_onAmountOrTermChanged);
    _fixedInterestController.addListener(_onAmountOrTermChanged);
    _installmentController.addListener(() => setState(() {}));

    if (widget.initialMemberId != null) {
      _selectedMemberId = widget.initialMemberId;
      _loadInitialMember(widget.initialMemberId!);
    }
  }

  Future<void> _loadInitialMember(int memberId) async {
    try {
      final data = await ref.read(loanApplicationRepositoryProvider).fetchMember(memberId);
      final m = data['member'] as Map<String, dynamic>?;
      if (m != null && mounted) {
        setState(() {
          _selectedMemberName = m['name'] ?? '';
          _selectedAccountNumbers = m['account_numbers'] ?? '';
          _selectedMemberPhone = m['mobile'];
          _selectedMemberPhoto = m['photo_url'] ?? m['photo_path'];
        });
      }
    } catch (e) {
      debugPrint('Error loading initial member for loan: $e');
    }
  }

  void _onAmountOrTermChanged() {
    if (!_isInstallmentManuallyEdited) {
      _autoCalculateInstallment();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _amountController.dispose();
    _termController.dispose();
    _installmentController.dispose();
    _purposeController.dispose();
    _remarksController.dispose();
    _searchController.dispose();
    _interestRateController.dispose();
    _fixedInterestController.dispose();
    for (final g in _guarantors) {
      g.dispose();
    }
    for (final d in _documents) {
      d.dispose();
    }
    super.dispose();
  }

  void _addGuarantor() {
    if (_guarantors.length >= 5) return;
    setState(() {
      _guarantors.add(GuarantorFieldGroup());
    });
  }

  void _removeGuarantor(int index) {
    setState(() {
      final removed = _guarantors.removeAt(index);
      removed.dispose();
    });
  }

  void _addDocument() {
    if (_documents.length >= 10) return;
    setState(() {
      _documents.add(DocumentFieldGroup());
    });
  }

  void _removeDocument(int index) {
    setState(() {
      final removed = _documents.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _pickDocumentImage(int index, ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _documents[index].file = picked;
          if (_documents[index].title.text.trim().isEmpty) {
            _documents[index].title.text = _getDocumentTypeLabel(_documents[index].type);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar(context.l10n.couldNotSelectFileE(e));
      }
    }
  }

  void _showDocumentPickerModal(int index) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      backgroundColor: context.palette.surface,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: context.palette.grey300, borderRadius: BorderRadius.circular(2)),
              ),
              Text(context.l10n.uploadDocumentPhoto, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: context.palette.blue50, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.photo_camera_rounded, color: context.palette.blue600),
                ),
                title: Text(context.l10n.takeAPhotoWithTheCamera, style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickDocumentImage(index, ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: context.palette.emerald50, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.photo_library_rounded, color: context.palette.emerald600),
                ),
                title: Text(context.l10n.chooseFromGalleryFiles, style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickDocumentImage(index, ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDocumentTypeLabel(String type) {
    switch (type) {
      case 'nid':
        return context.l10n.nationalIdNid;
      case 'utility_bill':
        return context.l10n.electricityUtilityBill;
      case 'agreement':
        return context.l10n.loanAgreementStampPaper;
      case 'income_proof':
        return context.l10n.proofOfIncome;
      case 'guarantor_doc':
        return context.l10n.guarantorDocument;
      default:
        return context.l10n.otherDocument;
    }
  }

  double _calculateDefaultInstallment() {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final term = int.tryParse(_termController.text) ?? 0;
    if (amount <= 0 || term <= 0 || _selectedProduct == null) return 0.0;

    if (_interestMode == 'fixed') {
      final fixedVal = double.tryParse(_fixedInterestController.text) ?? _selectedProduct!.fixedInterestAmount;
      final totalPayable = amount + fixedVal;
      return totalPayable / term;
    }

    final rate = double.tryParse(_interestRateController.text) ?? _selectedProduct!.interestRate;
    final isReducing = _selectedProduct!.interestType.toLowerCase() == 'reducing';
    final freq = _selectedProduct!.frequency.toLowerCase();

    if (isReducing) {
      double periodDivider = 12.0;
      if (freq == 'daily') {
        periodDivider = 365.0;
      } else if (freq == 'weekly') {
        periodDivider = 52.0;
      }
      final periodRate = (rate / periodDivider) / 100.0;
      if (periodRate > 0 && term > 0) {
        final factor = math.pow(1.0 + periodRate, term).toDouble();
        return (amount * periodRate * factor) / (factor - 1.0);
      }
    }

    final totalInterest = amount * (rate / 100.0);
    final totalPayable = amount + totalInterest;
    return totalPayable / term;
  }

  void _autoCalculateInstallment() {
    final calculated = _calculateDefaultInstallment();
    if (calculated > 0) {
      _installmentController.text = calculated.toStringAsFixed(2);
    } else {
      _installmentController.clear();
    }
  }

  void _onProductSelected(LoanProduct? p) {
    setState(() {
      _selectedProduct = p;
      _isInstallmentManuallyEdited = false;
      if (p != null) {
        _interestMode = p.interestMode;
        if (p.interestMode == 'fixed') {
          _fixedInterestController.text = p.fixedInterestAmount > 0 ? p.fixedInterestAmount.toStringAsFixed(2) : '0';
          _interestRateController.clear();
        } else {
          _interestRateController.text = p.interestRate.toStringAsFixed(2);
          _fixedInterestController.clear();
        }
        if (_termController.text.isEmpty || int.tryParse(_termController.text) == 0) {
          _termController.text = '${p.minTerm}';
        }
        final now = DateTime.now();
        switch (p.frequency.toLowerCase()) {
          case 'daily':
            _firstDueDate = now.add(const Duration(days: 1));
            break;
          case 'weekly':
            _firstDueDate = now.add(const Duration(days: 7));
            break;
          case 'monthly':
            _firstDueDate = DateTime(now.year, now.month + 1, now.day);
            break;
          default:
            _firstDueDate = now.add(const Duration(days: 7));
        }
      }
      _autoCalculateInstallment();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMemberId == null) {
      _showErrorSnackBar(context.l10n.pleaseSelectAMember);
      return;
    }
    if (_selectedProduct == null) {
      _showErrorSnackBar(context.l10n.pleaseSelectALoanProduct2);
      return;
    }

    final requestedAmount = double.tryParse(_amountController.text) ?? 0;
    final requestedTerm = int.tryParse(_termController.text) ?? 0;
    final requestedInstallment = double.tryParse(_installmentController.text) ?? 0;

    if (requestedAmount <= 0) {
      _showErrorSnackBar(context.l10n.loanAmountMustBeGreaterThan);
      return;
    }
    if (_selectedProduct!.minAmount > 0 && requestedAmount < _selectedProduct!.minAmount) {
      _showErrorSnackBar(context.l10n.minimumLoanAmountIsValue(CurrencyFormatter.simple(_selectedProduct!.minAmount)));
      return;
    }
    if (_selectedProduct!.maxAmount > 0 && requestedAmount > _selectedProduct!.maxAmount) {
      _showErrorSnackBar(context.l10n.maximumLoanAmountIsValue(CurrencyFormatter.simple(_selectedProduct!.maxAmount)));
      return;
    }
    if (requestedTerm < _selectedProduct!.minTerm || requestedTerm > _selectedProduct!.maxTerm) {
      _showErrorSnackBar(context.l10n.numberOfInstallmentsMustBeBetween(_selectedProduct!.minTerm, _selectedProduct!.maxTerm));
      return;
    }
    if (requestedInstallment <= 0) {
      _showErrorSnackBar(context.l10n.pleaseEnterAValidInstallmentAmount2);
      return;
    }

    final validGuarantors = _guarantors
        .where((g) => g.name.text.trim().isNotEmpty)
        .map((g) => g.toMap())
        .toList();

    final validDocuments = _documents.where((d) => d.file != null).toList();

    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    try {
      // Package multipart FormData
      final formData = FormData();
      formData.fields.addAll([
        MapEntry('member_id', _selectedMemberId.toString()),
        if (_accountId != null) MapEntry('account_id', _accountId.toString()),
        if (_accountId == null) ..._newAccountNo.formFields.entries,
        MapEntry('loan_product_id', _selectedProduct!.id.toString()),
        MapEntry('requested_amount', requestedAmount.toString()),
        MapEntry('requested_term', requestedTerm.toString()),
        MapEntry('installment_amount', requestedInstallment.toStringAsFixed(2)),
        MapEntry('interest_mode', _interestMode),
        if (_interestMode == 'percentage')
          MapEntry('interest_rate', _interestRateController.text.trim())
        else
          MapEntry('fixed_interest_amount', _fixedInterestController.text.trim()),
        MapEntry('purpose', _purposeController.text.trim()),
        MapEntry('remarks', _remarksController.text.trim()),
        MapEntry('application_date', DateFormatter.api(_applicationDate)),
        MapEntry('disbursement_date', DateFormatter.api(_disbursementDate)),
        MapEntry('first_due_date', DateFormatter.api(_firstDueDate)),
        MapEntry('payment_method', _paymentMethod),
      ]);

      // Add guarantors
      for (int i = 0; i < validGuarantors.length; i++) {
        final g = validGuarantors[i];
        formData.fields.add(MapEntry('guarantors[$i][name]', g['name'] ?? ''));
        if (g['relationship'] != null) formData.fields.add(MapEntry('guarantors[$i][relationship]', g['relationship']!));
        if (g['nid'] != null) formData.fields.add(MapEntry('guarantors[$i][nid]', g['nid']!));
        if (g['mobile'] != null) formData.fields.add(MapEntry('guarantors[$i][mobile]', g['mobile']!));
        if (g['address'] != null) formData.fields.add(MapEntry('guarantors[$i][address]', g['address']!));
      }

      // Add uploaded documents
      for (int i = 0; i < validDocuments.length; i++) {
        final doc = validDocuments[i];
        formData.files.add(MapEntry(
          'documents[]',
          await MultipartFile.fromFile(
            doc.file!.path,
            filename: doc.file!.name,
          ),
        ));
        formData.fields.add(MapEntry('document_types[]', doc.type));
        formData.fields.add(MapEntry(
          'document_titles[]',
          doc.title.text.trim().isNotEmpty ? doc.title.text.trim() : _getDocumentTypeLabel(doc.type),
        ));
      }

      final response = await ref.read(loanApplicationRepositoryProvider).submit(formData);
      final accountNo = response.data['account_no'] ?? '';
      final appNo = response.data['application_no'] ?? '';

      // Invalidate loan lists
      ref.invalidate(loansProvider('daily'));
      ref.invalidate(loansProvider('weekly'));
      ref.invalidate(loansProvider('monthly'));

      final loanId = response.data['loan_id'] as int? ??
          (response.data['loan'] is Map ? response.data['loan']['id'] as int? : null) ??
          0;

      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(context.l10n.loanLoannoAppnoApprovedAndDisbursed(accountNo, appNo)),
                ),
              ],
            ),
            backgroundColor: context.palette.emerald600,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
        if (loanId > 0) {
          nav.pushReplacement(
            MaterialPageRoute(builder: (_) => LoanDetailScreen(loanId: loanId)),
          );
        } else {
          nav.pop(true);
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar(context.l10n.couldNotCompleteTheApplicationE(e));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: context.palette.red600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.slate50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          context.l10n.newLoanApplicationDisbursement,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        actions: [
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
            // Section 1: Member Selection
            _buildMemberSection(),
            const SizedBox(height: 16),

            // Account (passbook) the loan goes into
            if (_selectedMemberId != null) ...[
              AccountPicker(
                memberId: _selectedMemberId,
                value: _accountId,
                forLoan: true,
                onChanged: (id) => setState(() => _accountId = id),
                onNewNumberChanged: (n) => _newAccountNo = n,
              ),
              const SizedBox(height: 16),
            ],

            // Section 2: Loan Product Selection
            _buildProductSection(),
            const SizedBox(height: 16),

            // Section 3: Amount, Term & Live Calculations
            _buildCalculationSection(),
            const SizedBox(height: 16),

            // Section 4: Disbursement & Schedule
            _buildDisbursementSection(),
            const SizedBox(height: 16),

            // Section 5: Guarantors
            _buildGuarantorsSection(),
            const SizedBox(height: 16),

            // Section 6: Loan Documents
            _buildDocumentsSection(),
            const SizedBox(height: 16),

            // Section 7: Purpose & Remarks
            _buildPurposeSection(),
            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 2,
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      context.l10n.createDisburseLoan,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  Widget _buildMemberSection() {
    final hasSelectedMember = _selectedMemberId != null && _selectedMemberName.isNotEmpty;

    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline_rounded, color: context.palette.blue600, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.memberInformation2,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
              const Spacer(),
              if (hasSelectedMember)
                TextButton(
                  onPressed: () => setState(() {
                    _selectedMemberId = null;
                    _selectedMemberName = '';
                    _selectedAccountNumbers = '';
                    _selectedMemberPhone = null;
                    _selectedMemberPhoto = null;
                  }),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(context.l10n.change, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 12),

          if (hasSelectedMember) ...[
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
                        Text(
                          context.l10n.memberNoSelectedmembernoValue(_selectedAccountNumbers, _selectedMemberPhone != null ? ' • $_selectedMemberPhone' : ''),
                          style: TextStyle(fontSize: 11, color: context.palette.blue500),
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
                hintText: context.l10n.searchByNameMobileOrMember,
                hintStyle: TextStyle(color: context.palette.grey400, fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded, size: 20, color: context.palette.slate500),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(membersSearchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
                filled: true,
                fillColor: context.palette.slate50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              onChanged: (v) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 350), () {
                  ref.read(membersSearchQueryProvider.notifier).state = v.trim();
                });
              },
            ),
            Consumer(builder: (context, ref, _) {
              final query = ref.watch(membersSearchQueryProvider);
              if (query.trim().isEmpty) return const SizedBox.shrink();

              final searchAsync = ref.watch(membersSearchProvider);
              return searchAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(context.l10n.errorE(e), style: const TextStyle(color: Colors.red, fontSize: 12)),
                ),
                data: (members) {
                  if (members.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Text(context.l10n.noActiveMembersFound, style: TextStyle(color: Colors.grey, fontSize: 12)),
                    );
                  }
                  return Container(
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: context.palette.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.palette.grey200),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: members.take(5).length,
                      separatorBuilder: (context, index) => Divider(height: 1, color: context.palette.grey100),
                      itemBuilder: (context, index) {
                        final m = members[index];
                        final mName = m['name'] ?? context.l10n.unknown;
                        final mNo = m['account_numbers'] ?? '';
                        final mPhone = m['mobile'] ?? '';

                        return ListTile(
                          dense: true,
                          leading: MemberAvatar(name: mName, photoUrl: m['photo_url'] ?? m['photo_path'], radius: 16, fontSize: 12),
                          title: Text(mName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          subtitle: Text('$mNo${mPhone.isNotEmpty ? ' • $mPhone' : ''}', style: TextStyle(fontSize: 11, color: context.palette.grey600)),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.grey),
                          onTap: () {
                            setState(() {
                              _selectedMemberId = m['id'];
                              _selectedMemberName = mName;
                              _selectedAccountNumbers = mNo;
                              _selectedMemberPhone = mPhone.isNotEmpty ? mPhone : null;
                              _selectedMemberPhoto = m['photo_url'] ?? m['photo_path'];
                            });
                            _searchController.clear();
                            ref.read(membersSearchQueryProvider.notifier).state = '';
                          },
                        );
                      },
                    ),
                  );
                },
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildProductSection() {
    final productsAsync = ref.watch(loanProductsProvider);

    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.category_outlined, color: context.palette.blue600, size: 18),
              SizedBox(width: 8),
              Text(
                context.l10n.loanProductScheme,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 12),
          productsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ),
            error: (e, _) => Text(context.l10n.couldNotLoadProductsE(e), style: const TextStyle(color: Colors.red, fontSize: 12)),
            data: (products) {
              if (products.isEmpty) {
                return Text(context.l10n.noActiveLoanProductsFound, style: TextStyle(color: Colors.grey, fontSize: 12));
              }

              return DropdownButtonFormField<LoanProduct>(
                isExpanded: true,
                initialValue: _selectedProduct,
                decoration: InputDecoration(
                  labelText: context.l10n.selectProduct,
                  hintText: context.l10n.chooseALoanScheme,
                  filled: true,
                  fillColor: context.palette.slate50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue600, width: 1.5)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                items: products.map((p) {
                  final freqBn = p.frequency == 'daily' ? context.l10n.daily : (p.frequency == 'weekly' ? context.l10n.weekly : context.l10n.monthly);
                  final interestDisplay = p.interestMode == 'fixed'
                      ? context.l10n.valueFixed(p.fixedInterestAmount.toStringAsFixed(0))
                      : '${p.interestRate.toStringAsFixed(1)}%';
                  final label = p.name.contains(freqBn)
                      ? '${p.name} ($interestDisplay)'
                      : '${p.name} ($freqBn • $interestDisplay)';
                  return DropdownMenuItem<LoanProduct>(
                    value: p,
                    child: Text(
                      label,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.palette.slate900),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: _onProductSelected,
                validator: (v) => v == null ? context.l10n.pleaseSelectALoanProduct3 : null,
              );
            },
          ),
          if (_selectedProduct != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.palette.slate50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.palette.slate200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _buildProductTag(
                        icon: _selectedProduct!.interestMode == 'fixed' ? Icons.monetization_on_outlined : Icons.percent_rounded,
                        text: _selectedProduct!.interestMode == 'fixed'
                            ? context.l10n.valueFixed2(CurrencyFormatter.simple(_selectedProduct!.fixedInterestAmount))
                            : '${_selectedProduct!.interestRate}% (${_selectedProduct!.interestType == 'flat' ? 'ফ্ল্যাট' : 'হ্রাসমান'})',
                      ),
                      _buildProductTag(
                        icon: Icons.repeat_rounded,
                        text: context.l10n.valueValue2Value3Installments(_selectedProduct!.frequency == 'daily' ? context.l10n.daily : (_selectedProduct!.frequency == 'weekly' ? context.l10n.weekly : context.l10n.monthly), _selectedProduct!.minTerm, _selectedProduct!.maxTerm),
                      ),
                      if (_selectedProduct!.minAmount > 0 || _selectedProduct!.maxAmount > 0)
                        _buildProductTag(
                          icon: Icons.account_balance_wallet_outlined,
                          text: '${CurrencyFormatter.simple(_selectedProduct!.minAmount)} - ${CurrencyFormatter.simple(_selectedProduct!.maxAmount)}',
                        ),
                    ],
                  ),
                  if (_selectedProduct!.description != null && _selectedProduct!.description!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _selectedProduct!.description!,
                      style: TextStyle(fontSize: 11, color: context.palette.grey600),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProductTag({required IconData icon, required String text}) =>
      LoanProductTag(icon: icon, text: text);

  Widget _buildCalculationSection() {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final term = int.tryParse(_termController.text) ?? 0;
    final rate = double.tryParse(_interestRateController.text) ?? _selectedProduct?.interestRate ?? 0.0;
    final frequency = _selectedProduct?.frequency ?? 'monthly';
    final freqLabel = frequency == 'daily' ? context.l10n.day : (frequency == 'weekly' ? context.l10n.week : context.l10n.month);

    final manualInstallment = double.tryParse(_installmentController.text) ?? 0.0;
    double totalRepayable = 0.0;
    double totalInterest = 0.0;
    double finalInstallment = 0.0;

    if (manualInstallment > 0) {
      finalInstallment = manualInstallment;
      totalRepayable = term > 0 ? (manualInstallment * term) : amount;
      totalInterest = math.max(0.0, totalRepayable - amount);
    } else {
      final defaultInst = _calculateDefaultInstallment();
      finalInstallment = defaultInst;
      if (_interestMode == 'fixed') {
        totalInterest = double.tryParse(_fixedInterestController.text) ?? _selectedProduct?.fixedInterestAmount ?? 0.0;
        totalRepayable = amount + totalInterest;
      } else if (_selectedProduct?.interestType.toLowerCase() == 'reducing' && term > 0 && defaultInst > 0) {
        totalRepayable = defaultInst * term;
        totalInterest = math.max(0.0, totalRepayable - amount);
      } else {
        totalInterest = amount * (rate / 100);
        totalRepayable = amount + totalInterest;
      }
    }

    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calculate_outlined, color: context.palette.blue600, size: 18),
              SizedBox(width: 8),
              Text(
                context.l10n.loanAmountProfitCalculation,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Interest Mode Choice: Percentage (%) vs Fixed (৳)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.profitInterestType,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.slate700),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _interestMode = 'percentage';
                          _onAmountOrTermChanged();
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _interestMode == 'percentage' ? context.palette.blue50 : context.palette.slate50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _interestMode == 'percentage' ? context.palette.blue600 : context.palette.slate300,
                            width: _interestMode == 'percentage' ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.percent_rounded, size: 16, color: _interestMode == 'percentage' ? context.palette.blue600 : context.palette.slate500),
                            const SizedBox(width: 6),
                            Text(
                              context.l10n.percentage,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _interestMode == 'percentage' ? context.palette.blue600 : context.palette.slate500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _interestMode = 'fixed';
                          _onAmountOrTermChanged();
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _interestMode == 'fixed' ? context.palette.blue50 : context.palette.slate50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _interestMode == 'fixed' ? context.palette.blue600 : context.palette.slate300,
                            width: _interestMode == 'fixed' ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.monetization_on_outlined, size: 16, color: _interestMode == 'fixed' ? context.palette.blue600 : context.palette.slate500),
                            const SizedBox(width: 6),
                            Text(
                              context.l10n.fixedAmount2,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _interestMode == 'fixed' ? context.palette.blue600 : context.palette.slate500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_interestMode == 'percentage')
                TextFormField(
                  controller: _interestRateController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: context.l10n.interestRate2,
                    hintText: context.l10n.eG100,
                    suffixText: '%',
                    filled: true,
                    fillColor: context.palette.slate50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue600, width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                )
              else
                TextFormField(
                  controller: _fixedInterestController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: context.l10n.fixedInterestAmount,
                    hintText: context.l10n.eG50000,
                    prefixText: '৳ ',
                    filled: true,
                    fillColor: context.palette.slate50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue600, width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  decoration: InputDecoration(
                    labelText: context.l10n.requestedLoanAmount,
                    hintText: '0.00',
                    prefixText: '৳ ',
                    filled: true,
                    fillColor: context.palette.slate50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue600, width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return context.l10n.amountIsRequired;
                    final val = double.tryParse(v);
                    if (val == null || val <= 0) return context.l10n.enterAValidAmount;
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _termController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  decoration: InputDecoration(
                    labelText: context.l10n.termInstallments,
                    hintText: context.l10n.eG12,
                    filled: true,
                    fillColor: context.palette.slate50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue600, width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return context.l10n.installmentsAreRequired;
                    final val = int.tryParse(v);
                    if (val == null || val <= 0) return context.l10n.enterAValidNumber;
                    return null;
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Manual Installment Amount Field
          TextFormField(
            controller: _installmentController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.blue700),
            decoration: InputDecoration(
              labelText: context.l10n.amountPerInstallmentCanBeSet,
              hintText: '0.00',
              prefixText: '৳ ',
              prefixStyle: TextStyle(fontWeight: FontWeight.bold, color: context.palette.blue700),
              suffixIcon: _isInstallmentManuallyEdited
                  ? TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _isInstallmentManuallyEdited = false;
                          _autoCalculateInstallment();
                        });
                      },
                      icon: Icon(Icons.refresh_rounded, size: 14, color: context.palette.blue600),
                      label: Text(context.l10n.auto, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.palette.blue600)),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    )
                  : Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Tooltip(
                        message: context.l10n.calculatedAutomatically,
                        child: Icon(Icons.auto_awesome_rounded, size: 18, color: context.palette.blue600),
                      ),
                    ),
              filled: true,
              fillColor: context.palette.blue50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue200)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue200)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue600, width: 1.5)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              helperText: context.l10n.theFieldOfficerCanChangeThis,
              helperStyle: TextStyle(fontSize: 11, color: context.palette.grey600),
            ),
            onChanged: (val) {
              setState(() {
                _isInstallmentManuallyEdited = true;
              });
            },
            validator: (v) {
              if (v == null || v.trim().isEmpty) return context.l10n.installmentAmountIsRequired;
              final val = double.tryParse(v);
              if (val == null || val <= 0) return context.l10n.enterAValidInstallmentAmount;
              return null;
            },
          ),

          const SizedBox(height: 14),

          // Live Calculation Breakdown
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: context.palette.blue900.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(context.l10n.totalRepayable, style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                      CurrencyFormatter.simple(totalRepayable),
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const Divider(color: Colors.white12, height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _interestMode == 'fixed'
                              ? context.l10n.fixedProfitInterest
                              : context.l10n.profitInterestValue(_interestRateController.text.isNotEmpty ? _interestRateController.text : rate),
                          style: const TextStyle(color: Colors.white60, fontSize: 10),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CurrencyFormatter.simple(totalInterest),
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(context.l10n.installmentAmountPerFreqlabel(freqLabel), style: const TextStyle(color: Colors.white60, fontSize: 10)),
                        const SizedBox(height: 2),
                        Text(
                          CurrencyFormatter.simple(finalInstallment),
                          style: TextStyle(color: context.palette.emerald300, fontSize: 13, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisbursementSection() {
    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month_outlined, color: context.palette.blue600, size: 18),
              SizedBox(width: 8),
              Text(
                context.l10n.datesPaymentMethod,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDatePicker(
                  label: context.l10n.applicationDate2,
                  date: _applicationDate,
                  onChanged: (d) => setState(() => _applicationDate = d),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDatePicker(
                  label: context.l10n.disbursementDate,
                  date: _disbursementDate,
                  onChanged: (d) => setState(() => _disbursementDate = d),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildDatePicker(
            label: context.l10n.firstInstallmentDate,
            date: _firstDueDate,
            onChanged: (d) => setState(() => _firstDueDate = d),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _paymentMethod,
            decoration: InputDecoration(
              labelText: context.l10n.paymentMethod2,
              filled: true,
              fillColor: context.palette.slate50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.grey300)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.palette.blue600, width: 1.5)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            items: [
              DropdownMenuItem(value: 'cash', child: Text(context.l10n.cash2)),
              DropdownMenuItem(value: 'bank', child: Text(context.l10n.bankTransfer)),
              DropdownMenuItem(value: 'bkash', child: Text(context.l10n.bkash)),
              DropdownMenuItem(value: 'nagad', child: Text(context.l10n.nagad)),
              DropdownMenuItem(value: 'other', child: Text(context.l10n.other)),
            ],
            onChanged: (v) => setState(() => _paymentMethod = v ?? 'cash'),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime date,
    required ValueChanged<DateTime> onChanged,
  }) =>
      LoanDatePickerField(label: label, date: date, onChanged: onChanged);

  Widget _buildGuarantorsSection() {
    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.people_outline_rounded, color: context.palette.blue600, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.guarantorsOptional,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_guarantors.length < 5)
                TextButton.icon(
                  onPressed: _addGuarantor,
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 14),
                  label: Text(context.l10n.add2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          if (_guarantors.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              context.l10n.noGuarantorsAddedYetTapAdd,
              style: TextStyle(fontSize: 12, color: context.palette.grey500),
            ),
          ],
          for (int i = 0; i < _guarantors.length; i++) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.palette.slate50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.palette.slate200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.guarantorValue(i + 1),
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: context.palette.blue900),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, size: 16, color: context.palette.red600),
                        onPressed: () => _removeGuarantor(i),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: context.l10n.remove,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _guarantors[i].name,
                          style: const TextStyle(fontSize: 12),
                          decoration: _inputDeco(context.l10n.fullName2, context.l10n.guarantorSName),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _guarantors[i].relation,
                          style: const TextStyle(fontSize: 12),
                          decoration: _inputDeco(context.l10n.relationship, context.l10n.eGBrotherUncleNeighbour),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _guarantors[i].mobile,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(fontSize: 12),
                          decoration: _inputDeco(context.l10n.mobileNumber2, context.l10n.n01xxxxxxxxx),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _guarantors[i].nid,
                          style: const TextStyle(fontSize: 12),
                          decoration: _inputDeco(context.l10n.nationalIdNid, context.l10n.nidNumber2),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDocumentsSection() {
    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.attach_file_rounded, color: context.palette.blue600, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.loanDocumentsOptional,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_documents.length < 10)
                TextButton.icon(
                  onPressed: _addDocument,
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 14),
                  label: Text(context.l10n.add2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          if (_documents.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              context.l10n.noFilesAttachedYetTapAdd,
              style: TextStyle(fontSize: 12, color: context.palette.grey500),
            ),
          ],
          for (int i = 0; i < _documents.length; i++) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.palette.slate50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.palette.slate200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        context.l10n.documentValue(i + 1),
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: context.palette.blue900),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(Icons.close_rounded, size: 16, color: context.palette.red600),
                        onPressed: () => _removeDocument(i),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: context.l10n.remove,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _documents[i].type,
                    decoration: _inputDeco(context.l10n.documentType, context.l10n.select),
                    items: [
                      DropdownMenuItem(value: 'nid', child: Text(context.l10n.nationalIdNid)),
                      DropdownMenuItem(value: 'utility_bill', child: Text(context.l10n.electricityUtilityBill)),
                      DropdownMenuItem(value: 'agreement', child: Text(context.l10n.loanAgreementStampPaper)),
                      DropdownMenuItem(value: 'income_proof', child: Text(context.l10n.proofOfIncome)),
                      DropdownMenuItem(value: 'guarantor_doc', child: Text(context.l10n.guarantorDocument)),
                      DropdownMenuItem(value: 'other', child: Text(context.l10n.other)),
                    ],
                    onChanged: (v) => setState(() => _documents[i].type = v ?? 'other'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _documents[i].title,
                    style: const TextStyle(fontSize: 12),
                    decoration: _inputDeco(context.l10n.documentTitleOptional, context.l10n.eGFrontSideOfApplicant),
                  ),
                  const SizedBox(height: 10),
                  // File picker preview
                  InkWell(
                    onTap: () => _showDocumentPickerModal(i),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _documents[i].file != null ? context.palette.emerald500 : context.palette.slate300,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Row(
                        children: [
                          if (_documents[i].file != null) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.file(
                                File(_documents[i].file!.path),
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Icon(Icons.description_rounded, size: 24, color: context.palette.emerald600),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _documents[i].file!.name,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: context.palette.slate900),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(context.l10n.fileAttachedTapToChange, style: TextStyle(fontSize: 10, color: context.palette.emerald600)),
                                ],
                              ),
                            ),
                            Icon(Icons.check_circle_rounded, color: context.palette.emerald500, size: 20),
                          ] else ...[
                            Icon(Icons.cloud_upload_outlined, color: context.palette.blue600, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                context.l10n.tapToTakeAPhotoOr,
                                style: TextStyle(fontSize: 12, color: context.palette.slate500, fontWeight: FontWeight.w500),
                              ),
                            ),
                            Icon(Icons.add_a_photo_outlined, size: 18, color: context.palette.blue600),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPurposeSection() => LoanPurposeSection(
        purposeController: _purposeController,
        remarksController: _remarksController,
        inputDecoration: _inputDeco,
      );

  InputDecoration _inputDeco(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(color: context.palette.grey400, fontSize: 12),
      filled: true,
      fillColor: context.palette.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: context.palette.grey300)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: context.palette.grey300)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: context.palette.blue600, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }
}
