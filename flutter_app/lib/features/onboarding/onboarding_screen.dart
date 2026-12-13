import 'dart:io';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/models/loan.dart';
import '../../core/models/member.dart';
import '../../core/models/savings.dart';
import '../../features/loan_application/loan_application_provider.dart';
import '../../features/loans/loans_list_screen.dart';
import '../../features/members/member_create_screen.dart';
import '../../features/members/member_detail_screen.dart';
import '../../features/members/members_screen.dart';
import '../../features/savings/savings_create_screen.dart';
import '../../features/savings/savings_list_screen.dart';
import '../../shared/helpers/app_strings.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/connectivity_banner.dart';
import 'onboarding_repository.dart';
import 'widgets/onboarding_form_widgets.dart';
import '../../core/theme/app_palette.dart';
import '../../shared/widgets/account_picker.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();

  // 1. Member Information
  DateTime _membershipDate = DateTime.now();
  final _nameController = TextEditingController();
  final _nameBnController = TextEditingController();
  final _fatherHusbandController = TextEditingController();
  final _motherController = TextEditingController();
  DateTime? _dob;
  String _gender = 'male';
  final _occupationController = TextEditingController();
  final _mobileController = TextEditingController();
  final _nidController = TextEditingController();
  final _addressController = TextEditingController();
  int? _selectedAreaId;
  NewAccountNumber _newAccountNo = const NewAccountNumber();
  String _memberStatus = 'active';
  final _notesController = TextEditingController();
  XFile? _selectedImage;

  // Nominees
  final List<OnboardingNomineeGroup> _nominees = [];

  // 2. Savings Account
  SavingsProgram? _selectedProgram;
  DateTime _savingsOpeningDate = DateTime.now();
  final _savingsOpeningBalanceController = TextEditingController();
  final _savingsMinDepositController = TextEditingController();
  final _savingsExpectedDepositController = TextEditingController();
  final String _savingsStatus = 'active';

  // 3. Optional Loan Account
  bool _createLoan = false;
  LoanProduct? _selectedLoanProduct;
  String _loanInterestMode = 'percentage'; // 'percentage' | 'fixed'
  final _loanAmountController = TextEditingController();
  final _loanTermController = TextEditingController();
  final _loanInterestRateController = TextEditingController();
  final _loanFixedInterestController = TextEditingController();
  final _loanInstallmentController = TextEditingController();
  bool _isManualInstallment = false;
  DateTime _loanApplicationDate = DateTime.now();
  DateTime _loanDisbursementDate = DateTime.now();
  DateTime _loanFirstDueDate = DateTime.now().add(const Duration(days: 30));
  String _loanPaymentMethod = 'cash';
  final _loanPurposeController = TextEditingController();
  final List<OnboardingGuarantorGroup> _guarantors = [];

  // Live Loan Calculation values
  double _calcPrincipal = 0;
  double _calcInterest = 0;
  double _calcTotalPayable = 0;
  double _calcInstallment = 0;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Default 1 empty nominee row as per web interface
    _nominees.add(OnboardingNomineeGroup());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameBnController.dispose();
    _fatherHusbandController.dispose();
    _motherController.dispose();
    _occupationController.dispose();
    _mobileController.dispose();
    _nidController.dispose();
    _addressController.dispose();
    _notesController.dispose();

    for (final n in _nominees) {
      n.dispose();
    }

    _savingsOpeningBalanceController.dispose();
    _savingsMinDepositController.dispose();
    _savingsExpectedDepositController.dispose();

    _loanAmountController.dispose();
    _loanTermController.dispose();
    _loanInterestRateController.dispose();
    _loanFixedInterestController.dispose();
    _loanInstallmentController.dispose();
    _loanPurposeController.dispose();

    for (final g in _guarantors) {
      g.dispose();
    }

    super.dispose();
  }

  void _addNominee() {
    setState(() {
      _nominees.add(OnboardingNomineeGroup());
    });
  }

  void _removeNominee(int index) {
    if (_nominees.isNotEmpty) {
      setState(() {
        final removed = _nominees.removeAt(index);
        removed.dispose();
      });
    }
  }

  void _addGuarantor() {
    setState(() {
      _guarantors.add(OnboardingGuarantorGroup());
    });
  }

  void _removeGuarantor(int index) {
    if (_guarantors.isNotEmpty) {
      setState(() {
        final removed = _guarantors.removeAt(index);
        removed.dispose();
      });
    }
  }

  void _onSavingsProgramChanged(SavingsProgram? program) {
    setState(() {
      _selectedProgram = program;
      if (program != null) {
        if (_savingsMinDepositController.text.isEmpty && (program.minDeposit ?? 0) > 0) {
          _savingsMinDepositController.text = program.minDeposit!.toStringAsFixed(0);
        }
        if (_savingsExpectedDepositController.text.isEmpty && (program.expectedDeposit ?? 0) > 0) {
          _savingsExpectedDepositController.text = program.expectedDeposit!.toStringAsFixed(0);
        }
      }
    });
  }

  void _onLoanProductChanged(LoanProduct? product) {
    setState(() {
      _selectedLoanProduct = product;
      _isManualInstallment = false;
      if (product != null) {
        _loanInterestMode = product.interestMode;
        _loanInterestRateController.text = (product.interestRate > 0)
            ? (product.interestRate % 1 == 0 ? product.interestRate.toInt().toString() : product.interestRate.toString())
            : '0';
        _loanFixedInterestController.text = (product.fixedInterestAmount > 0)
            ? (product.fixedInterestAmount % 1 == 0 ? product.fixedInterestAmount.toInt().toString() : product.fixedInterestAmount.toString())
            : '0';

        if (_loanTermController.text.isEmpty) {
          _loanTermController.text = product.minTerm.toString();
        }
        // Update first due date based on frequency
        if (product.frequency == 'daily') {
          _loanFirstDueDate = _loanDisbursementDate.add(const Duration(days: 1));
        } else if (product.frequency == 'weekly') {
          _loanFirstDueDate = _loanDisbursementDate.add(const Duration(days: 7));
        } else {
          _loanFirstDueDate = _loanDisbursementDate.add(const Duration(days: 30));
        }
      }
    });
    _updateLoanCalculations(fromManual: false);
  }

  void _updateLoanCalculations({bool fromManual = false}) {
    if (_selectedLoanProduct == null) {
      setState(() {
        _calcPrincipal = 0;
        _calcInterest = 0;
        _calcTotalPayable = 0;
        _calcInstallment = 0;
      });
      return;
    }

    final principal = double.tryParse(_loanAmountController.text.trim()) ?? 0;
    final term = int.tryParse(_loanTermController.text.trim()) ?? 0;

    if (principal <= 0) {
      setState(() {
        _calcPrincipal = 0;
        _calcInterest = 0;
        _calcTotalPayable = 0;
        _calcInstallment = 0;
      });
      return;
    }

    double totalInterest = 0;
    double totalPayable = 0;
    double calculatedInstallment = 0;

    if (_loanInterestMode == 'fixed') {
      final fixedVal = double.tryParse(_loanFixedInterestController.text.trim()) ?? (_selectedLoanProduct?.fixedInterestAmount ?? 0);
      totalInterest = fixedVal;
      totalPayable = principal + totalInterest;
      calculatedInstallment = term > 0 ? (totalPayable / term) : 0;
    } else {
      final rate = double.tryParse(_loanInterestRateController.text.trim()) ?? _selectedLoanProduct!.interestRate;
      final type = _selectedLoanProduct!.interestType;
      final frequency = _selectedLoanProduct!.frequency;

      if (type == 'reducing') {
        double periodDivider = 12;
        if (frequency == 'daily') periodDivider = 365;
        if (frequency == 'weekly') periodDivider = 52;

        final periodRate = (rate / periodDivider) / 100;
        if (periodRate > 0 && term > 0) {
          final factor = math.pow(1 + periodRate, term).toDouble();
          calculatedInstallment = principal * periodRate * factor / (factor - 1);
          totalPayable = calculatedInstallment * term;
          totalInterest = totalPayable - principal;
        } else {
          totalInterest = principal * (rate / 100);
          totalPayable = principal + totalInterest;
          calculatedInstallment = term > 0 ? (totalPayable / term) : 0;
        }
      } else {
        // Flat interest calculation (matching web)
        totalInterest = principal * (rate / 100);
        totalPayable = principal + totalInterest;
        calculatedInstallment = term > 0 ? (totalPayable / term) : 0;
      }
    }

    double finalInstallment = calculatedInstallment;

    if (fromManual) {
      final manual = double.tryParse(_loanInstallmentController.text.trim()) ?? 0;
      if (manual > 0) {
        finalInstallment = manual;
        if (term > 0) {
          totalPayable = manual * term;
          totalInterest = math.max(0, totalPayable - principal);
        }
      }
    } else {
      if (!_isManualInstallment && calculatedInstallment > 0) {
        _loanInstallmentController.text = calculatedInstallment.toStringAsFixed(2);
      } else {
        final manual = double.tryParse(_loanInstallmentController.text.trim()) ?? 0;
        if (manual > 0 && term > 0) {
          finalInstallment = manual;
          totalPayable = manual * term;
          totalInterest = math.max(0, totalPayable - principal);
        }
      }
    }

    setState(() {
      _calcPrincipal = principal;
      _calcInterest = math.max(0, totalInterest);
      _calcTotalPayable = math.max(0, totalPayable);
      _calcInstallment = finalInstallment;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, imageQuality: 80, maxWidth: 1024);
      if (picked != null) {
        setState(() => _selectedImage = picked);
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.selectMemberPhoto,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.palette.slate900),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: context.palette.blue50, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.camera_alt_rounded, color: context.palette.blue600),
                ),
                title: Text(context.l10n.takeWithCamera, style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: context.palette.green50, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.photo_library_rounded, color: context.palette.emerald600),
                ),
                title: Text(context.l10n.chooseFromGallery, style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_selectedImage != null)
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: context.palette.red50, borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.delete_outline_rounded, color: context.palette.red600),
                  ),
                  title: Text(context.l10n.removePhoto, style: TextStyle(fontWeight: FontWeight.w600, color: context.palette.red600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _selectedImage = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? context.palette.red600 : context.palette.emerald600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) {
      _showSnackBar(context.l10n.pleaseFillAllRequiredFields, isError: true);
      return;
    }

    if (_selectedAreaId == null) {
      _showSnackBar(context.l10n.pleaseSelectAnArea, isError: true);
      return;
    }

    if (_selectedProgram == null) {
      _showSnackBar(context.l10n.pleaseSelectASavingsProgram, isError: true);
      return;
    }

    if (_createLoan) {
      if (_selectedLoanProduct == null) {
        _showSnackBar(context.l10n.pleaseSelectALoanProduct, isError: true);
        return;
      }
      final amount = double.tryParse(_loanAmountController.text.trim()) ?? 0;
      if (amount <= 0) {
        _showSnackBar(context.l10n.pleaseEnterAValidLoanAmount, isError: true);
        return;
      }
      final term = int.tryParse(_loanTermController.text.trim()) ?? 0;
      if (term <= 0) {
        _showSnackBar(context.l10n.pleaseEnterValidLoanTerm, isError: true);
        return;
      }
    }

    setState(() => _isSaving = true);

    try {
      final formData = FormData();

      // Member fields
      formData.fields.addAll([
        MapEntry('member[membership_date]', DateFormatter.api(_membershipDate)),
        MapEntry('member[name]', _nameController.text.trim()),
        if (_nameBnController.text.trim().isNotEmpty) MapEntry('member[name_bn]', _nameBnController.text.trim()),
        if (_fatherHusbandController.text.trim().isNotEmpty) MapEntry('member[father_husband_name]', _fatherHusbandController.text.trim()),
        if (_motherController.text.trim().isNotEmpty) MapEntry('member[mother_name]', _motherController.text.trim()),
        if (_dob != null) MapEntry('member[dob]', DateFormatter.api(_dob!)),
        MapEntry('member[gender]', _gender),
        if (_mobileController.text.trim().isNotEmpty) MapEntry('member[mobile]', _mobileController.text.trim()),
        if (_nidController.text.trim().isNotEmpty) MapEntry('member[nid]', _nidController.text.trim()),
        if (_addressController.text.trim().isNotEmpty) MapEntry('member[address]', _addressController.text.trim()),
        MapEntry('member[area_id]', _selectedAreaId.toString()),
        ..._newAccountNo.formFields.entries,
        if (_occupationController.text.trim().isNotEmpty) MapEntry('member[occupation]', _occupationController.text.trim()),
        MapEntry('member[status]', _memberStatus),
        if (_notesController.text.trim().isNotEmpty) MapEntry('member[notes]', _notesController.text.trim()),
      ]);

      // Photo
      if (_selectedImage != null) {
        final file = File(_selectedImage!.path);
        formData.files.add(MapEntry(
          'member[photo]',
          await MultipartFile.fromFile(file.path, filename: _selectedImage!.name),
        ));
      }

      // Nominees
      final validNominees = _nominees.where((n) => n.name.text.trim().isNotEmpty).toList();
      for (int i = 0; i < validNominees.length; i++) {
        final n = validNominees[i];
        formData.fields.add(MapEntry('nominees[$i][name]', n.name.text.trim()));
        if (n.relationship.text.trim().isNotEmpty) {
          formData.fields.add(MapEntry('nominees[$i][relationship]', n.relationship.text.trim()));
        }
        if (n.nid.text.trim().isNotEmpty) {
          formData.fields.add(MapEntry('nominees[$i][nid]', n.nid.text.trim()));
        }
        if (n.mobile.text.trim().isNotEmpty) {
          formData.fields.add(MapEntry('nominees[$i][mobile]', n.mobile.text.trim()));
        }
        if (n.percentage.text.trim().isNotEmpty) {
          formData.fields.add(MapEntry('nominees[$i][percentage]', n.percentage.text.trim()));
        }
      }

      // Savings
      formData.fields.addAll([
        MapEntry('savings[savings_program_id]', _selectedProgram!.id.toString()),
        MapEntry('savings[opening_date]', DateFormatter.api(_savingsOpeningDate)),
        if (_savingsOpeningBalanceController.text.trim().isNotEmpty)
          MapEntry('savings[opening_balance]', _savingsOpeningBalanceController.text.trim()),
        if (_savingsMinDepositController.text.trim().isNotEmpty)
          MapEntry('savings[min_deposit]', _savingsMinDepositController.text.trim()),
        if (_savingsExpectedDepositController.text.trim().isNotEmpty)
          MapEntry('savings[expected_deposit]', _savingsExpectedDepositController.text.trim()),
        MapEntry('savings[status]', _savingsStatus),
      ]);

      // Loan
      if (_createLoan && _selectedLoanProduct != null) {
        formData.fields.addAll([
          const MapEntry('loan[create_loan]', '1'),
          MapEntry('loan[loan_product_id]', _selectedLoanProduct!.id.toString()),
          MapEntry('loan[requested_amount]', _loanAmountController.text.trim()),
          MapEntry('loan[requested_term]', _loanTermController.text.trim()),
          MapEntry('loan[interest_mode]', _loanInterestMode),
          if (_loanInterestMode == 'percentage' && _loanInterestRateController.text.trim().isNotEmpty)
            MapEntry('loan[interest_rate]', _loanInterestRateController.text.trim()),
          if (_loanInterestMode == 'fixed' && _loanFixedInterestController.text.trim().isNotEmpty)
            MapEntry('loan[fixed_interest_amount]', _loanFixedInterestController.text.trim()),
          if (_loanInstallmentController.text.trim().isNotEmpty)
            MapEntry('loan[installment_amount]', _loanInstallmentController.text.trim()),
          MapEntry('loan[application_date]', DateFormatter.api(_loanApplicationDate)),
          MapEntry('loan[disbursement_date]', DateFormatter.api(_loanDisbursementDate)),
          MapEntry('loan[first_due_date]', DateFormatter.api(_loanFirstDueDate)),
          MapEntry('loan[payment_method]', _loanPaymentMethod),
          if (_loanPurposeController.text.trim().isNotEmpty)
            MapEntry('loan[purpose]', _loanPurposeController.text.trim()),
        ]);

        final validGuarantors = _guarantors.where((g) => g.name.text.trim().isNotEmpty).toList();
        for (int i = 0; i < validGuarantors.length; i++) {
          final g = validGuarantors[i];
          formData.fields.add(MapEntry('loan[guarantors][$i][name]', g.name.text.trim()));
          if (g.relationship.text.trim().isNotEmpty) {
            formData.fields.add(MapEntry('loan[guarantors][$i][relationship]', g.relationship.text.trim()));
          }
          if (g.nid.text.trim().isNotEmpty) {
            formData.fields.add(MapEntry('loan[guarantors][$i][nid]', g.nid.text.trim()));
          }
          if (g.mobile.text.trim().isNotEmpty) {
            formData.fields.add(MapEntry('loan[guarantors][$i][mobile]', g.mobile.text.trim()));
          }
        }
      } else {
        formData.fields.add(const MapEntry('loan[create_loan]', '0'));
      }

      final response = await ref.read(onboardingRepositoryProvider).submit(formData);

      // Invalidate relevant providers to sync cache
      ref.invalidate(membersProvider);
      ref.invalidate(savingsAccountsProvider);
      ref.invalidate(loansProvider);

      if (mounted) {
        final data = response.data['data'] as Map<String, dynamic>? ?? {};
        final memberData = data['member'] as Map<String, dynamic>? ?? {};
        final savingsData = data['savings_account'] as Map<String, dynamic>? ?? {};
        final loanData = data['loan'] as Map<String, dynamic>?;

        _showSuccessDialog(
          memberId: memberData['id'] as int?,
          accountNumbers: (data['account'] as Map?)?['account_no']?.toString() ?? '',
          memberName: memberData['name']?.toString() ?? _nameController.text.trim(),
          savingsNo: savingsData['account_no']?.toString() ?? '',
          accountNo: loanData?['account_no']?.toString(),
          loanPrincipal: loanData?['principal_amount'] != null ? double.tryParse(loanData!['principal_amount'].toString()) : null,
        );
      }
    } on DioException catch (e) {
      debugPrint('Onboarding error: ${e.response?.data}');
      String msg = context.l10n.onboardingFailed;
      if (e.response?.data is Map) {
        final resp = e.response!.data as Map;
        if (resp['message'] != null) {
          msg = resp['message'].toString();
        } else if (resp['errors'] != null && resp['errors'] is Map) {
          final errors = resp['errors'] as Map;
          msg = errors.values.map((v) => (v as List).join(' ')).join('\n');
        }
      }
      _showSnackBar(msg, isError: true);
    } catch (e) {
      debugPrint('Onboarding unexpected error: $e');
      _showSnackBar(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSuccessDialog({
    required int? memberId,
    required String accountNumbers,
    required String memberName,
    required String savingsNo,
    required String? accountNo,
    required double? loanPrincipal,
  }) {

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: context.palette.green100,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle_rounded, color: context.palette.green600, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.onboardingSuccessful,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.palette.slate900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.memberAndAccountsHaveBeenSuccessfully,
              style: TextStyle(fontSize: 12, color: context.palette.slate500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.palette.slate50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.palette.slate200),
              ),
              child: Column(
                children: [
                  _buildSuccessRow(context.l10n.memberName, memberName),
                  const Divider(height: 16),
                  _buildSuccessRow(context.l10n.memberNo, accountNumbers, highlight: true),
                  if (savingsNo.isNotEmpty) ...[
                    const Divider(height: 16),
                    _buildSuccessRow(context.l10n.savingsACNo, savingsNo),
                  ],
                  if (accountNo != null && accountNo.isNotEmpty) ...[
                    const Divider(height: 16),
                    _buildSuccessRow(context.l10n.loanACNo, accountNo),
                    if (loanPrincipal != null) ...[
                      const Divider(height: 16),
                      _buildSuccessRow(context.l10n.disbursedLoan, CurrencyFormatter.simple(loanPrincipal)),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _resetForm();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(context.l10n.newOnboard),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      if (memberId != null) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => MemberDetailScreen(memberId: memberId)),
                        );
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.palette.blue600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(context.l10n.viewMember),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: context.palette.slate500)),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: highlight ? context.palette.blue600 : context.palette.slate900,
          ),
        ),
      ],
    );
  }

  void _resetForm() {
    setState(() {
      _membershipDate = DateTime.now();
      _nameController.clear();
      _nameBnController.clear();
      _fatherHusbandController.clear();
      _motherController.clear();
      _dob = null;
      _gender = 'male';
      _occupationController.clear();
      _mobileController.clear();
      _nidController.clear();
      _addressController.clear();
      _notesController.clear();
      _selectedImage = null;

      _nominees.clear();
      _nominees.add(OnboardingNomineeGroup());

      _selectedProgram = null;
      _savingsOpeningDate = DateTime.now();
      _savingsOpeningBalanceController.clear();
      _savingsMinDepositController.clear();
      _savingsExpectedDepositController.clear();

      _createLoan = false;
      _selectedLoanProduct = null;
      _loanAmountController.clear();
      _loanTermController.clear();
      _loanInstallmentController.clear();
      _isManualInstallment = false;
      _loanPurposeController.clear();
      _guarantors.clear();

      _calcPrincipal = 0;
      _calcInterest = 0;
      _calcTotalPayable = 0;
      _calcInstallment = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isBn = context.isBn;
    final areasAsync = ref.watch(officerAreasProvider);
    final programsAsync = ref.watch(activeSavingsProgramsProvider);
    final productsAsync = ref.watch(loanProductsProvider);

    return Scaffold(
      backgroundColor: context.palette.slate50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.memberOnboarding,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              context.l10n.allInOneRegistration,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: context.palette.blue600,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.l10n.resetForm,
            onPressed: _resetForm,
          ),
        ],
      ),
      body: Column(
        children: [
          const ConnectivityBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Banner Info Card
                    OnboardingBannerCard(isBn: isBn),
                    const SizedBox(height: 16),

                    // 1. Member Information Card
                    _buildMemberInfoCard(isBn, areasAsync),
                    const SizedBox(height: 16),

                    // 2. Nominees Card
                    _buildNomineesCard(isBn),
                    const SizedBox(height: 16),

                    // 3. Savings Account Card
                    _buildSavingsAccountCard(isBn, programsAsync),
                    const SizedBox(height: 16),

                    // 4. Optional Loan Account Card
                    _buildLoanAccountCard(isBn, productsAsync),
                    const SizedBox(height: 24),

                    // Submit & Cancel Buttons
                    _buildActionButtons(isBn),
                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // SECTION 1: Member Information
  // ----------------------------------------------------
  Widget _buildMemberInfoCard(bool isBn, AsyncValue<List<AreaInfo>> areasAsync) {
    return _buildFormCard(
      title: context.l10n.memberInformation,
      icon: Icons.assignment_ind_rounded,
      iconColor: context.palette.blue600,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo Picker & Preview Row
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _showImagePickerSheet,
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: context.palette.slate100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.palette.slate300, width: 1.5),
                        ),
                        child: _selectedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.file(File(_selectedImage!.path), fit: BoxFit.cover),
                              )
                            : Icon(Icons.person_rounded, size: 52, color: context.palette.slate400),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: context.palette.blue600,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.addPhotoOptional,
                  style: TextStyle(fontSize: 11, color: context.palette.slate500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Membership Date
          _buildDatePickerField(
            label: context.l10n.membershipDate2,
            selectedDate: _membershipDate,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _membershipDate,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) setState(() => _membershipDate = picked);
            },
          ),
          const SizedBox(height: 14),

          // Name (English)
          TextFormField(
            controller: _nameController,
            decoration: _inputDecoration(
              label: context.l10n.fullNameEnglish,
              hint: context.l10n.eGJohnDoe,
              prefixIcon: Icons.badge_outlined,
            ),
            validator: (val) => val == null || val.trim().isEmpty ? (context.l10n.nameIsRequired2) : null,
          ),
          const SizedBox(height: 14),

          // Name (Bangla)
          TextFormField(
            controller: _nameBnController,
            decoration: _inputDecoration(
              label: context.l10n.nameInBangla,
              hint: context.l10n.nameBnHintRahim,
              prefixIcon: Icons.translate_rounded,
            ),
          ),
          const SizedBox(height: 14),

          // Father/Husband & Mother Name
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _fatherHusbandController,
                  decoration: _inputDecoration(
                    label: context.l10n.fatherHusband,
                    hint: context.l10n.fatherHusband2,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _motherController,
                  decoration: _inputDecoration(
                    label: context.l10n.motherName,
                    hint: context.l10n.mother,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // DOB & Gender
          Row(
            children: [
              Expanded(
                child: _buildDatePickerField(
                  label: context.l10n.dateOfBirth,
                  selectedDate: _dob,
                  placeholder: context.l10n.selectDob,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _dob ?? DateTime(1990),
                      firstDate: DateTime(1920),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => _dob = picked);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.gender,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.slate700),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _gender,
                      decoration: _inputDecoration(),
                      items: [
                        DropdownMenuItem(value: 'male', child: Text(context.l10n.male, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'female', child: Text(context.l10n.female, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'other', child: Text(context.l10n.other, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _gender = val);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Mobile & NID
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration(
                    label: context.l10n.mobileNumber,
                    hint: '01XXXXXXXXX',
                    prefixIcon: Icons.phone_android_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _nidController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration(
                    label: context.l10n.nidNumber,
                    hint: context.l10n.nationalId,
                    prefixIcon: Icons.credit_card_rounded,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Occupation
          TextFormField(
            controller: _occupationController,
            decoration: _inputDecoration(
              label: context.l10n.occupation,
              hint: context.l10n.eGBusinessTeacher,
              prefixIcon: Icons.work_outline_rounded,
            ),
          ),
          const SizedBox(height: 14),

          // Area & Samity Selection
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.areaSamity,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.slate700),
              ),
              const SizedBox(height: 6),
              areasAsync.when(
                data: (areas) {
                  return DropdownButtonFormField<int>(
                    isExpanded: true,
                    initialValue: _selectedAreaId,
                    decoration: _inputDecoration(prefixIcon: Icons.location_on_outlined),
                    hint: Text(context.l10n.selectArea2),
                    items: areas.map((area) {
                      return DropdownMenuItem<int>(
                        value: area.id,
                        child: Text('${area.name} (${area.code})', overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedAreaId = val),
                    validator: (val) => val == null ? (context.l10n.areaIsRequired) : null,
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => Text(context.l10n.failedToLoadAreas2, style: const TextStyle(color: Colors.red)),
              ),
              if (_selectedAreaId != null) ...[
                const SizedBox(height: 14),
                NewAccountNumberField(
                  areaId: _selectedAreaId,
                  onChanged: (n) => _newAccountNo = n,
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),

          // Address
          TextFormField(
            controller: _addressController,
            maxLines: 2,
            decoration: _inputDecoration(
              label: context.l10n.address,
              hint: context.l10n.villageUnionPostDistrict,
              prefixIcon: Icons.home_outlined,
            ),
          ),
          const SizedBox(height: 14),

          // Status & Notes
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.status2,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.slate700),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _memberStatus,
                      decoration: _inputDecoration(),
                      items: [
                        DropdownMenuItem(value: 'active', child: Text(context.l10n.active3, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'inactive', child: Text(context.l10n.inactive2, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'suspended', child: Text(context.l10n.suspended, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'closed', child: Text(context.l10n.closed, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _memberStatus = val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.notes,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.slate700),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _notesController,
                      decoration: _inputDecoration(
                        hint: context.l10n.optionalNotes,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // SECTION 2: Nominees Information
  // ----------------------------------------------------
  Widget _buildNomineesCard(bool isBn) {
    return _buildFormCard(
      title: context.l10n.nomineesInformation,
      icon: Icons.people_alt_rounded,
      iconColor: context.palette.amber600,
      trailingAction: OutlinedButton.icon(
        onPressed: _addNominee,
        icon: const Icon(Icons.add, size: 16),
        label: Text(context.l10n.addNominee, style: const TextStyle(fontSize: 12)),
        style: OutlinedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          foregroundColor: context.palette.amber600,
          side: BorderSide(color: context.palette.amber600),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_nominees.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: context.palette.slate50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: context.palette.slate200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: context.palette.slate500),
                  const SizedBox(width: 8),
                  Text(
                    context.l10n.noNomineesAddedYet,
                    style: TextStyle(fontSize: 12, color: context.palette.slate500),
                  ),
                ],
              ),
            )
          else
            ...List.generate(_nominees.length, (index) {
              final n = _nominees[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.palette.amber50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.palette.amber200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${context.l10n.nominee} #${index + 1}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.amber800),
                        ),
                        if (_nominees.length > 1)
                          InkWell(
                            onTap: () => _removeNominee(index),
                            child: Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.close_rounded, size: 18, color: context.palette.red600),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: n.name,
                            decoration: _inputDecoration(
                              label: context.l10n.nomineeName2,
                              hint: context.l10n.fullName,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: n.relationship,
                            decoration: _inputDecoration(
                              label: context.l10n.relation,
                              hint: context.l10n.relation2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: n.nid,
                            decoration: _inputDecoration(
                              label: context.l10n.nid,
                              hint: 'NID',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: n.mobile,
                            keyboardType: TextInputType.phone,
                            decoration: _inputDecoration(
                              label: context.l10n.mobile,
                              hint: '01XXXXXXXXX',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 70,
                          child: TextFormField(
                            controller: n.percentage,
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration(
                              label: '%',
                              hint: '100',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // SECTION 3: Savings Account Information
  // ----------------------------------------------------
  Widget _buildSavingsAccountCard(bool isBn, AsyncValue<List<SavingsProgram>> programsAsync) {
    return _buildFormCard(
      title: context.l10n.savingsAccountOpening,
      icon: Icons.account_balance_wallet_rounded,
      iconColor: context.palette.teal600,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Program Selection
          Text(
            context.l10n.savingsProgram,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.slate700),
          ),
          const SizedBox(height: 6),
          programsAsync.when(
            data: (programs) {
              return DropdownButtonFormField<SavingsProgram>(
                isExpanded: true,
                initialValue: _selectedProgram,
                decoration: _inputDecoration(prefixIcon: Icons.savings_outlined),
                hint: Text(context.l10n.selectSavingsProgram, overflow: TextOverflow.ellipsis),
                items: programs.map((p) {
                  return DropdownMenuItem<SavingsProgram>(
                    value: p,
                    child: Text('${p.name} (${p.code})', overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: _onSavingsProgramChanged,
                validator: (val) => val == null ? (context.l10n.programIsRequired) : null,
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => Text(context.l10n.failedToLoadPrograms, style: const TextStyle(color: Colors.red)),
          ),
          const SizedBox(height: 14),

          // Opening Date & Opening Balance
          Row(
            children: [
              Expanded(
                child: _buildDatePickerField(
                  label: context.l10n.openingDate,
                  selectedDate: _savingsOpeningDate,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _savingsOpeningDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _savingsOpeningDate = picked);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _savingsOpeningBalanceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _inputDecoration(
                    label: context.l10n.openingBalance,
                    hint: '0.00',
                    prefixIcon: Icons.payments_outlined,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Min Deposit & Expected Deposit
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _savingsMinDepositController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _inputDecoration(
                    label: context.l10n.minDeposit2,
                    hint: '0.00',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _savingsExpectedDepositController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _inputDecoration(
                    label: context.l10n.expectedDeposit3,
                    hint: '0.00',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // SECTION 4: Optional Loan Account
  // ----------------------------------------------------
  Widget _buildLoanAccountCard(bool isBn, AsyncValue<List<LoanProduct>> productsAsync) {
    return _buildFormCard(
      title: context.l10n.loanAccountOptional,
      icon: Icons.monetization_on_rounded,
      iconColor: context.palette.violet600,
      trailingAction: Transform.scale(
        scale: 0.85,
        child: Switch(
          value: _createLoan,
          activeThumbColor: context.palette.violet600,
          onChanged: (val) {
            setState(() {
              _createLoan = val;
              if (val && _guarantors.isEmpty) {
                _guarantors.add(OnboardingGuarantorGroup());
              }
            });
            if (val) _updateLoanCalculations(fromManual: false);
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _createLoan ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: _createLoan ? context.palette.violet600 : context.palette.slate400,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.alsoCreateALoanAccountFor,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: _createLoan ? FontWeight.bold : FontWeight.normal,
                    color: _createLoan ? context.palette.violet600 : context.palette.slate500,
                  ),
                ),
              ),
            ],
          ),
          if (_createLoan) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            // Product Selection
            Text(
              context.l10n.loanProduct,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.slate700),
            ),
            const SizedBox(height: 6),
            productsAsync.when(
              data: (products) {
                return DropdownButtonFormField<LoanProduct>(
                  isExpanded: true,
                  initialValue: _selectedLoanProduct,
                  decoration: _inputDecoration(prefixIcon: Icons.category_outlined),
                  hint: Text(context.l10n.selectLoanProduct, overflow: TextOverflow.ellipsis),
                  items: products.map((prod) {
                    final freqBn = prod.frequency == 'daily' ? context.l10n.daily : (prod.frequency == 'weekly' ? context.l10n.weekly : context.l10n.monthly);
                    final interestDisplay = prod.interestMode == 'fixed'
                        ? context.l10n.valueFixed(prod.fixedInterestAmount.toStringAsFixed(0))
                        : '${prod.interestRate}%';
                    final label = prod.name.contains(freqBn)
                        ? '${prod.name} ($interestDisplay)'
                        : '${prod.name} ($freqBn • $interestDisplay)';
                    return DropdownMenuItem<LoanProduct>(
                      value: prod,
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    );
                  }).toList(),
                  onChanged: _onLoanProductChanged,
                  validator: (val) {
                    if (_createLoan && val == null) {
                      return context.l10n.productIsRequired;
                    }
                    return null;
                  },
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => Text(context.l10n.failedToLoadProducts, style: const TextStyle(color: Colors.red)),
            ),
            const SizedBox(height: 14),

            // Interest Mode Selector (Percentage vs Fixed)
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _loanInterestMode = 'percentage';
                        _updateLoanCalculations(fromManual: false);
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _loanInterestMode == 'percentage' ? context.palette.blue50 : context.palette.slate50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _loanInterestMode == 'percentage' ? context.palette.blue600 : context.palette.slate300,
                          width: _loanInterestMode == 'percentage' ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.percent_rounded, size: 15, color: _loanInterestMode == 'percentage' ? context.palette.blue600 : context.palette.slate500),
                          const SizedBox(width: 5),
                          Text(
                            context.l10n.percentage,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _loanInterestMode == 'percentage' ? context.palette.blue600 : context.palette.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _loanInterestMode = 'fixed';
                        _updateLoanCalculations(fromManual: false);
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _loanInterestMode == 'fixed' ? context.palette.blue50 : context.palette.slate50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _loanInterestMode == 'fixed' ? context.palette.blue600 : context.palette.slate300,
                          width: _loanInterestMode == 'fixed' ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.monetization_on_outlined, size: 15, color: _loanInterestMode == 'fixed' ? context.palette.blue600 : context.palette.slate500),
                          const SizedBox(width: 5),
                          Text(
                            context.l10n.fixedAmount,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _loanInterestMode == 'fixed' ? context.palette.blue600 : context.palette.slate500,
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

            if (_loanInterestMode == 'percentage')
              TextFormField(
                controller: _loanInterestRateController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _inputDecoration(
                  label: context.l10n.interestRate,
                  hint: '0.0',
                  suffixIcon: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('%', style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.slate500)),
                  ),
                ),
                onChanged: (_) => _updateLoanCalculations(fromManual: false),
              )
            else
              TextFormField(
                controller: _loanFixedInterestController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _inputDecoration(
                  label: context.l10n.fixedInterest,
                  hint: '0.00',
                  prefixIcon: Icons.attach_money_rounded,
                ),
                onChanged: (_) => _updateLoanCalculations(fromManual: false),
              ),
            const SizedBox(height: 14),

            // Amount, Term, Installment
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _loanAmountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: _inputDecoration(
                      label: context.l10n.amount2,
                      hint: '0.00',
                    ),
                    onChanged: (_) => _updateLoanCalculations(fromManual: false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _loanTermController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(
                      label: context.l10n.termCount,
                      hint: context.l10n.eG12,
                    ),
                    onChanged: (_) => _updateLoanCalculations(fromManual: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Installment Amount (Auto / Manual)
            TextFormField(
              controller: _loanInstallmentController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.blue600),
              decoration: _inputDecoration(
                label: context.l10n.installmentAmount,
                hint: '0.00',
                prefixIcon: Icons.calculate_outlined,
              ),
              onChanged: (_) {
                _isManualInstallment = true;
                _updateLoanCalculations(fromManual: true);
              },
            ),
            const SizedBox(height: 14),

            // LIVE REPAYMENT SUMMARY CARD (Matching Web)
            if (_calcPrincipal > 0 && _selectedLoanProduct != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF0F7FF), Color(0xFFE6F0FA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.palette.blue200),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: context.palette.blue600,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calculate_rounded, color: Colors.white, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                context.l10n.repaymentSummary,
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _loanInterestMode == 'fixed'
                              ? context.l10n.valueFixedValue2((double.tryParse(_loanFixedInterestController.text.trim()) ?? 0).toStringAsFixed(0), _selectedLoanProduct!.frequency)
                              : '${_loanInterestRateController.text.trim().isNotEmpty ? _loanInterestRateController.text.trim() : _selectedLoanProduct!.interestRate}% • ${_selectedLoanProduct!.interestType.toUpperCase()} (${_selectedLoanProduct!.frequency})',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.palette.slate600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildRepaymentBox(
                            context.l10n.principal,
                            CurrencyFormatter.simple(_calcPrincipal),
                            context.palette.slate900,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildRepaymentBox(
                            context.l10n.interest,
                            CurrencyFormatter.simple(_calcInterest),
                            context.palette.amber600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _buildRepaymentBox(
                            context.l10n.totalPayable,
                            CurrencyFormatter.simple(_calcTotalPayable),
                            context.palette.emerald600,
                            isHighlight: true,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildRepaymentBox(
                            context.l10n.installment3,
                            CurrencyFormatter.simple(_calcInstallment),
                            context.palette.blue600,
                            isHighlight: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Dates: Application, Disbursement, First Due Date
            Row(
              children: [
                Expanded(
                  child: _buildDatePickerField(
                    label: context.l10n.applicationDate,
                    selectedDate: _loanApplicationDate,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _loanApplicationDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _loanApplicationDate = picked);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildDatePickerField(
                    label: context.l10n.disbursement,
                    selectedDate: _loanDisbursementDate,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _loanDisbursementDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          _loanDisbursementDate = picked;
                          if (_selectedLoanProduct?.frequency == 'daily') {
                            _loanFirstDueDate = picked.add(const Duration(days: 1));
                          } else if (_selectedLoanProduct?.frequency == 'weekly') {
                            _loanFirstDueDate = picked.add(const Duration(days: 7));
                          } else {
                            _loanFirstDueDate = picked.add(const Duration(days: 30));
                          }
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _buildDatePickerField(
                    label: context.l10n.firstDueDate,
                    selectedDate: _loanFirstDueDate,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _loanFirstDueDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _loanFirstDueDate = picked);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.paymentMethod,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.slate700),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _loanPaymentMethod,
                        decoration: _inputDecoration(),
                        items: const [
                          DropdownMenuItem(value: 'cash', child: Text('Cash', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'bank', child: Text('Bank', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'bkash', child: Text('bKash', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'nagad', child: Text('Nagad', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'other', child: Text('Other', overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _loanPaymentMethod = val);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Purpose
            TextFormField(
              controller: _loanPurposeController,
              decoration: _inputDecoration(
                label: context.l10n.loanPurposeBusiness,
                hint: context.l10n.eGGroceryStoreExpansion,
                prefixIcon: Icons.description_outlined,
              ),
            ),
            const SizedBox(height: 18),

            // Guarantors section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.guarantorsInformation,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: context.palette.slate700),
                ),
                OutlinedButton.icon(
                  onPressed: _addGuarantor,
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(context.l10n.addGuarantor, style: const TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: context.palette.violet600,
                    side: BorderSide(color: context.palette.violet600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            ...List.generate(_guarantors.length, (idx) {
              final g = _guarantors[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.palette.purple50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.palette.purple200),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${context.l10n.guarantor} #${idx + 1}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.purple800),
                        ),
                        if (_guarantors.length > 1)
                          InkWell(
                            onTap: () => _removeGuarantor(idx),
                            child: Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.close_rounded, size: 18, color: context.palette.red600),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: g.name,
                            decoration: _inputDecoration(
                              label: context.l10n.name,
                              hint: context.l10n.guarantorName,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: g.relationship,
                            decoration: _inputDecoration(
                              label: context.l10n.relation,
                              hint: context.l10n.relation,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: g.nid,
                            decoration: _inputDecoration(label: 'NID', hint: 'NID'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: g.mobile,
                            keyboardType: TextInputType.phone,
                            decoration: _inputDecoration(label: context.l10n.mobile, hint: '01XXXXXXXXX'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildRepaymentBox(String title, String value, Color color, {bool isHighlight = false}) =>
      OnboardingRepaymentBox(title: title, value: value, color: color, isHighlight: isHighlight);

  Widget _buildActionButtons(bool isBn) => OnboardingActionButtons(
        isSaving: _isSaving,
        onCancel: () => Navigator.pop(context),
        onSubmit: _submit,
      );

  Widget _buildFormCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
    Widget? trailingAction,
  }) =>
      OnboardingFormCard(
        title: title,
        icon: icon,
        iconColor: iconColor,
        trailingAction: trailingAction,
        child: child,
      );

  Widget _buildDatePickerField({
    required String label,
    required DateTime? selectedDate,
    required VoidCallback onTap,
    String? placeholder,
  }) =>
      OnboardingDateField(
        label: label,
        selectedDate: selectedDate,
        onTap: onTap,
        placeholder: placeholder,
      );

  InputDecoration _inputDecoration({
    String? label,
    String? hint,
    IconData? prefixIcon,
    Widget? suffixIcon,
    String? suffixText,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(fontSize: 12, color: context.palette.slate500),
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: context.palette.slate400),
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: context.palette.slate500) : null,
      suffixIcon: suffixIcon,
      suffixText: suffixText,
      prefixText: prefixText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: context.palette.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.palette.slate300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.palette.slate300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.palette.blue600, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.palette.red600),
      ),
    );
  }
}
