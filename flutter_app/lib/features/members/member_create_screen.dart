import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/models/member.dart';
import '../../features/auth/auth_provider.dart';
import '../../shared/helpers/app_strings.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/connectivity_banner.dart';
import 'member_detail_screen.dart';
import 'members_screen.dart';
import '../../core/theme/app_palette.dart';

final officerAreasProvider = FutureProvider<List<AreaInfo>>((ref) async {
  final api = ref.read(apiClientProvider);
  try {
    final response = await api.dio.get(ApiEndpoints.areas);
    final raw = response.data;
    List list = [];
    if (raw is Map && raw['areas'] != null) {
      list = raw['areas'] as List;
    } else if (raw is List) {
      list = raw;
    }
    return list.map((a) => AreaInfo.fromJson(Map<String, dynamic>.from(a as Map))).toList();
  } catch (e) {
    debugPrint('Error loading areas: $e');
    return [];
  }
});

class NomineeInputGroup {
  final TextEditingController name = TextEditingController();
  final TextEditingController relationship = TextEditingController();
  final TextEditingController nid = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController percentage = TextEditingController(text: '100');

  void dispose() {
    name.dispose();
    relationship.dispose();
    nid.dispose();
    mobile.dispose();
    percentage.dispose();
  }

  Map<String, dynamic> toMap() => {
        'name': name.text.trim(),
        if (relationship.text.trim().isNotEmpty) 'relationship': relationship.text.trim(),
        if (nid.text.trim().isNotEmpty) 'nid': nid.text.trim(),
        if (mobile.text.trim().isNotEmpty) 'mobile': mobile.text.trim(),
        if (percentage.text.trim().isNotEmpty) 'percentage': percentage.text.trim(),
      };
}

class MemberCreateScreen extends ConsumerStatefulWidget {
  const MemberCreateScreen({super.key});

  @override
  ConsumerState<MemberCreateScreen> createState() => _MemberCreateScreenState();
}

class _MemberCreateScreenState extends ConsumerState<MemberCreateScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _nameBnController = TextEditingController();
  final _mobileController = TextEditingController();
  final _nidController = TextEditingController();
  final _addressController = TextEditingController();
  final _fatherHusbandController = TextEditingController();
  final _motherController = TextEditingController();
  final _occupationController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _membershipDate = DateTime.now();
  DateTime? _dob;
  String _gender = 'female'; // Most microfinance/samity members are women
  int? _selectedAreaId;

  XFile? _selectedImage;
  bool _isSaving = false;

  final List<NomineeInputGroup> _nominees = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _nameBnController.dispose();
    _mobileController.dispose();
    _nidController.dispose();
    _addressController.dispose();
    _fatherHusbandController.dispose();
    _motherController.dispose();
    _occupationController.dispose();
    _notesController.dispose();
    for (final n in _nominees) {
      n.dispose();
    }
    super.dispose();
  }

  void _addNominee() {
    if (_nominees.length >= 3) return;
    setState(() {
      _nominees.add(NomineeInputGroup());
    });
  }

  void _removeNominee(int index) {
    setState(() {
      final removed = _nominees.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() => _selectedImage = picked);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar(context.l10n.couldNotSelectPhotoE(e), isError: true);
      }
    }
  }

  void _showImagePickerModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
              Text(
                context.l10n.selectMemberPhoto,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: context.palette.blue50, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.camera_alt_rounded, color: context.palette.blue600),
                ),
                title: Text(context.l10n.takePhotoWithCamera, style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: context.palette.emerald50, borderRadius: BorderRadius.circular(10)),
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
      ),
    );
  }

  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) {
      _showSnackBar(context.l10n.pleaseFillAllRequiredFieldsCorrectly, isError: true);
      return;
    }

    if (_selectedAreaId == null) {
      _showSnackBar(context.l10n.pleaseSelectAnAreaSamity, isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final api = ref.read(apiClientProvider);
      final formData = FormData();

      formData.fields.addAll([
        MapEntry('membership_date', DateFormatter.api(_membershipDate)),
        MapEntry('name', _nameController.text.trim()),
        if (_nameBnController.text.trim().isNotEmpty) MapEntry('name_bn', _nameBnController.text.trim()),
        if (_fatherHusbandController.text.trim().isNotEmpty) MapEntry('father_husband_name', _fatherHusbandController.text.trim()),
        if (_motherController.text.trim().isNotEmpty) MapEntry('mother_name', _motherController.text.trim()),
        if (_dob != null) MapEntry('dob', DateFormatter.api(_dob!)),
        MapEntry('gender', _gender),
        if (_mobileController.text.trim().isNotEmpty) MapEntry('mobile', _mobileController.text.trim()),
        if (_nidController.text.trim().isNotEmpty) MapEntry('nid', _nidController.text.trim()),
        if (_addressController.text.trim().isNotEmpty) MapEntry('address', _addressController.text.trim()),
        MapEntry('area_id', _selectedAreaId.toString()),
        if (_occupationController.text.trim().isNotEmpty) MapEntry('occupation', _occupationController.text.trim()),
        MapEntry('status', 'active'),
        if (_notesController.text.trim().isNotEmpty) MapEntry('notes', _notesController.text.trim()),
      ]);

      // Add Nominees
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

      // Profile Photo
      if (_selectedImage != null) {
        formData.files.add(MapEntry(
          'photo',
          await MultipartFile.fromFile(
            _selectedImage!.path,
            filename: _selectedImage!.name,
          ),
        ));
      }

      final response = await api.dio.post(ApiEndpoints.members, data: formData);

      // Invalidate members list cache
      ref.invalidate(membersProvider(''));

      final createdMember = response.data['member'] as Map<String, dynamic>?;
      final memberId = createdMember?['id'] as int? ?? 0;
      final memberNo = createdMember?['member_no']?.toString() ?? '';
      final memberName = createdMember?['name']?.toString() ?? _nameController.text.trim();

      if (mounted) {
        _showSnackBar(
          context.l10n.memberMembernameMembernoRegisteredSuccessfully(memberName, memberNo),
        );
        if (memberId > 0) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => MemberDetailScreen(memberId: memberId)),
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
        _showSnackBar(context.l10n.failedToRegisterMemberErrmsg(errMsg), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }



  @override
  Widget build(BuildContext context) {
    final isBn = context.isBn;
    final areasAsync = ref.watch(officerAreasProvider);

    return Scaffold(
      backgroundColor: context.palette.slate50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          context.l10n.registerNewMember,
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
            // Photo & Avatar Header
            _buildAvatarSection(isBn),
            const SizedBox(height: 16),

            // Basic Information
            _buildBasicInfoSection(isBn),
            const SizedBox(height: 16),

            // Family & Personal
            _buildFamilySection(isBn),
            const SizedBox(height: 16),

            // Area & Address
            _buildAreaAndAddressSection(isBn, areasAsync),
            const SizedBox(height: 16),

            // Nominee Details
            _buildNomineesSection(isBn),
            const SizedBox(height: 16),

            // Notes / Remarks
            _buildNotesSection(isBn),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.person_add_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            context.l10n.completeRegistration,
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

  Widget _buildAvatarSection(bool isBn) {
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
      child: Row(
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: _showImagePickerModal,
                child: _selectedImage != null
                    ? CircleAvatar(
                        radius: 36,
                        backgroundImage: FileImage(File(_selectedImage!.path)),
                      )
                    : Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: context.palette.blue50,
                          shape: BoxShape.circle,
                          border: Border.all(color: context.palette.blue200, width: 1.5),
                        ),
                        child: Icon(Icons.person_outline_rounded, size: 36, color: context.palette.blue600),
                      ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: _showImagePickerModal,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: context.palette.blue600,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.memberPhotoOptional,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.takeAPhotoWithCameraOr,
                  style: TextStyle(fontSize: 11, color: context.palette.grey600),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _showImagePickerModal,
                  child: Text(
                    _selectedImage != null
                        ? (context.l10n.changePhoto)
                        : (context.l10n.addPhoto),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: context.palette.blue600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection(bool isBn) {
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
              Icon(Icons.badge_rounded, color: context.palette.blue600, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.basicInformation,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Name (Required)
          TextFormField(
            controller: _nameController,
            decoration: _inputDeco(context.l10n.fullNameEnglish, context.l10n.eGRashedaBegum),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return context.l10n.nameIsRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Bengali Name (Optional)
          TextFormField(
            controller: _nameBnController,
            decoration: _inputDeco(context.l10n.nameInBengali, context.l10n.nameBnHintRasheda),
          ),
          const SizedBox(height: 12),

          // Mobile & NID
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDeco(context.l10n.mobileNumber, '01XXXXXXXXX'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _nidController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDeco(context.l10n.nidSmartCard, context.l10n.n1017DigitNid),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Gender Selector
          Text(
            context.l10n.gender,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.slate600),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildGenderChip('female', context.l10n.female, Icons.female_rounded),
              const SizedBox(width: 8),
              _buildGenderChip('male', context.l10n.male, Icons.male_rounded),
              const SizedBox(width: 8),
              _buildGenderChip('other', context.l10n.other, Icons.transgender_rounded),
            ],
          ),
          const SizedBox(height: 12),

          // Dates: Membership Date & DOB
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _membershipDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => _membershipDate = picked);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: _inputDeco(context.l10n.membershipDate, ''),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(DateFormatter.display(_membershipDate), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        Icon(Icons.calendar_today_rounded, size: 15, color: context.palette.blue600),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _dob ?? DateTime(1995),
                      firstDate: DateTime(1930),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => _dob = picked);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: _inputDeco(context.l10n.dateOfBirth, ''),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _dob != null ? DateFormatter.display(_dob!) : (context.l10n.select),
                          style: TextStyle(fontSize: 12, fontWeight: _dob != null ? FontWeight.bold : FontWeight.normal),
                        ),
                        Icon(Icons.cake_outlined, size: 15, color: context.palette.slate500),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGenderChip(String value, String label, IconData icon) {
    final isSelected = _gender == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _gender = value),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? context.palette.blue50 : context.palette.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? context.palette.blue600 : context.palette.slate200,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? context.palette.blue600 : context.palette.slate500),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? context.palette.blue600 : context.palette.slate700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFamilySection(bool isBn) {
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
              Icon(Icons.family_restroom_rounded, color: context.palette.teal600, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.familyOccupation,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _fatherHusbandController,
            decoration: _inputDeco(context.l10n.fatherHusbandName, context.l10n.enterName),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _motherController,
            decoration: _inputDeco(context.l10n.motherName, context.l10n.enterMotherName),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _occupationController,
            decoration: _inputDeco(context.l10n.occupation, context.l10n.eGSmallBusinessTailorHomemaker),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaAndAddressSection(bool isBn, AsyncValue<List<AreaInfo>> areasAsync) {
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
              Icon(Icons.location_on_rounded, color: context.palette.orange600, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.areaAddress,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Area Dropdown
          areasAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ),
            error: (e, _) => Text(
              context.l10n.failedToLoadAreas,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
            data: (areas) {
              if (_selectedAreaId == null && areas.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _selectedAreaId == null) {
                    setState(() => _selectedAreaId = areas.first.id);
                  }
                });
              }

              return DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: _selectedAreaId ?? (areas.isNotEmpty ? areas.first.id : null),
                decoration: _inputDeco(context.l10n.areaSamity, context.l10n.selectArea),
                items: areas.map((a) {
                  return DropdownMenuItem<int>(
                    value: a.id,
                    child: Text(
                      '${a.name} (${a.code})',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedAreaId = v),
                validator: (v) => v == null ? (context.l10n.areaIsRequired) : null,
              );
            },
          ),
          const SizedBox(height: 12),

          TextFormField(
            controller: _addressController,
            maxLines: 2,
            decoration: _inputDeco(context.l10n.addressResidence, context.l10n.villageRoadThanaDistrict),
          ),
        ],
      ),
    );
  }

  Widget _buildNomineesSection(bool isBn) {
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
              Row(
                children: [
                  Icon(Icons.person_pin_rounded, color: context.palette.violet600, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    context.l10n.nomineeDetailsOptional,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
                  ),
                ],
              ),
              if (_nominees.length < 3)
                TextButton.icon(
                  onPressed: _addNominee,
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                  label: Text(context.l10n.add, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(
                    foregroundColor: context.palette.violet600,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          if (_nominees.isEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.palette.slate50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: context.palette.slate200),
              ),
              child: Text(
                context.l10n.noNomineesAddedYetTapAdd,
                style: TextStyle(fontSize: 12, color: context.palette.grey500),
                textAlign: TextAlign.center,
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            for (int i = 0; i < _nominees.length; i++) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                          '${context.l10n.nominee} #${i + 1}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: context.palette.violet600),
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded, size: 16, color: context.palette.red600),
                          onPressed: () => _removeNominee(i),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: context.l10n.remove,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nominees[i].name,
                      decoration: _inputDeco(context.l10n.nomineeName, context.l10n.enterName),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _nominees[i].relationship,
                            decoration: _inputDeco(context.l10n.relationship, context.l10n.eGSpouseSon),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _nominees[i].percentage,
                            keyboardType: TextInputType.number,
                            decoration: _inputDeco(context.l10n.share, '100'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _nominees[i].mobile,
                            keyboardType: TextInputType.phone,
                            decoration: _inputDeco(context.l10n.mobile, '01XXXXXXXXX'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _nominees[i].nid,
                            keyboardType: TextInputType.number,
                            decoration: _inputDeco(context.l10n.nid, 'NID'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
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
                context.l10n.remarksNotesOptional,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            decoration: _inputDeco(context.l10n.additionalNotes, context.l10n.enterAnyNotes),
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
