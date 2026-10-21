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
        _showSnackBar('ছবি নির্বাচন করা যায়নি: $e', isError: true);
      }
    }
  }

  void _showImagePickerModal() {
    final isBn = context.isBn;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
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
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
              Text(
                isBn ? 'সদস্যের ছবি নির্বাচন করুন' : 'Select Member Photo',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF2563EB)),
                ),
                title: Text(isBn ? 'ক্যামেরা দিয়ে ছবি তুলুন' : 'Take Photo with Camera', style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.photo_library_rounded, color: Color(0xFF059669)),
                ),
                title: Text(isBn ? 'গ্যালারি থেকে নির্বাচন করুন' : 'Choose from Gallery', style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_selectedImage != null)
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626)),
                  ),
                  title: Text(isBn ? 'ছবি মুছে ফেলুন' : 'Remove Photo', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFDC2626))),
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
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF059669),
      ),
    );
  }

  Future<void> _submit() async {
    final isBn = context.isBn;

    if (!_formKey.currentState!.validate()) {
      _showSnackBar(isBn ? 'অনুগ্রহ করে সকল আবশ্যক তথ্য সঠিকভাবে পূরণ করুন' : 'Please fill all required fields correctly', isError: true);
      return;
    }

    if (_selectedAreaId == null) {
      _showSnackBar(isBn ? 'অনুগ্রহ করে সমিতি বা এলাকা নির্বাচন করুন' : 'Please select an area/samity', isError: true);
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
          isBn
              ? 'সদস্য $memberName ($memberNo) সফলভাবে নিবন্ধিত হয়েছে!'
              : 'Member $memberName ($memberNo) registered successfully!',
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
        _showSnackBar(isBn ? 'সদস্য তৈরি করা যায়নি:\n$errMsg' : 'Failed to register member:\n$errMsg', isError: true);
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
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          isBn ? 'নতুন সদস্য নিবন্ধন' : 'Register New Member',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        actions: [
          const ConnectivityBanner(compact: true),
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              tooltip: isBn ? 'মেনু' : 'Menu',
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
                            isBn ? 'সদস্য নিবন্ধন সম্পন্ন করুন' : 'Complete Registration',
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
                          color: const Color(0xFFEFF6FF),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFBFDBFE), width: 1.5),
                        ),
                        child: const Icon(Icons.person_outline_rounded, size: 36, color: Color(0xFF2563EB)),
                      ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: _showImagePickerModal,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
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
                  isBn ? 'সদস্যের ছবি (ঐচ্ছিক)' : 'Member Photo (Optional)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                Text(
                  isBn ? 'ক্যামেরা দিয়ে ছবি তুলুন বা গ্যালারি থেকে যুক্ত করুন' : 'Take a photo with camera or choose from gallery',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _showImagePickerModal,
                  child: Text(
                    _selectedImage != null
                        ? (isBn ? 'ছবি পরিবর্তন করুন ›' : 'Change Photo ›')
                        : (isBn ? '+ ছবি যোগ করুন ›' : '+ Add Photo ›'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
              const Icon(Icons.badge_rounded, color: Color(0xFF2563EB), size: 18),
              const SizedBox(width: 8),
              Text(
                isBn ? 'প্রাথমিক তথ্য *' : 'Basic Information *',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Name (Required)
          TextFormField(
            controller: _nameController,
            decoration: _inputDeco(isBn ? 'সদস্যের পুরো নাম (ইংরেজিতে) *' : 'Full Name (English) *', isBn ? 'যেমন: Rasheda Begum' : 'e.g. Rasheda Begum'),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return isBn ? 'নাম প্রদান করা আবশ্যক' : 'Name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Bengali Name (Optional)
          TextFormField(
            controller: _nameBnController,
            decoration: _inputDeco(isBn ? 'নাম (বাংলায়)' : 'Name (in Bengali)', isBn ? 'যেমন: রাশেদা বেগম' : 'e.g. রাশেদা বেগম'),
          ),
          const SizedBox(height: 12),

          // Mobile & NID
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDeco(isBn ? 'মোবাইল নম্বর' : 'Mobile Number', '01XXXXXXXXX'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _nidController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDeco(isBn ? 'এনআইডি / জন্মসনদ' : 'NID / Smart Card', '10/17 সংখ্যার NID'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Gender Selector
          Text(
            isBn ? 'লিঙ্গ' : 'Gender',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildGenderChip('female', isBn ? 'মহিলা' : 'Female', Icons.female_rounded),
              const SizedBox(width: 8),
              _buildGenderChip('male', isBn ? 'পুরুষ' : 'Male', Icons.male_rounded),
              const SizedBox(width: 8),
              _buildGenderChip('other', isBn ? 'অন্যান্য' : 'Other', Icons.transgender_rounded),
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
                    decoration: _inputDeco(isBn ? 'ভর্তির তারিখ *' : 'Membership Date *', ''),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(DateFormatter.display(_membershipDate), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        const Icon(Icons.calendar_today_rounded, size: 15, color: Color(0xFF2563EB)),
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
                    decoration: _inputDeco(isBn ? 'জন্ম তারিখ' : 'Date of Birth', ''),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _dob != null ? DateFormatter.display(_dob!) : (isBn ? 'নির্বাচন করুন' : 'Select'),
                          style: TextStyle(fontSize: 12, fontWeight: _dob != null ? FontWeight.bold : FontWeight.normal),
                        ),
                        const Icon(Icons.cake_outlined, size: 15, color: Color(0xFF64748B)),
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
            color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B)),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF334155),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
              const Icon(Icons.family_restroom_rounded, color: Color(0xFF0D9488), size: 18),
              const SizedBox(width: 8),
              Text(
                isBn ? 'পরিবার ও পেশা' : 'Family & Occupation',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _fatherHusbandController,
            decoration: _inputDeco(isBn ? 'পিতা / স্বামীর নাম' : 'Father / Husband Name', isBn ? 'নাম লিখুন' : 'Enter name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _motherController,
            decoration: _inputDeco(isBn ? 'মাতার নাম' : 'Mother Name', isBn ? 'মাতার নাম লিখুন' : 'Enter mother name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _occupationController,
            decoration: _inputDeco(isBn ? 'পেশা' : 'Occupation', isBn ? 'যেমন: ক্ষুদ্র ব্যবসা, সেলাই, গৃহিণী' : 'e.g. Small Business, Tailor, Homemaker'),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaAndAddressSection(bool isBn, AsyncValue<List<AreaInfo>> areasAsync) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
              const Icon(Icons.location_on_rounded, color: Color(0xFFEA580C), size: 18),
              const SizedBox(width: 8),
              Text(
                isBn ? 'সমিতি এলাকা ও ঠিকানা *' : 'Area & Address *',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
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
              isBn ? 'সমিতি তালিকা লোড করা যায়নি' : 'Failed to load areas',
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
                decoration: _inputDeco(isBn ? 'সমিতি / এলাকা *' : 'Area / Samity *', isBn ? 'সমিতি নির্বাচন করুন' : 'Select area'),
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
                validator: (v) => v == null ? (isBn ? 'সমিতি নির্বাচন করুন' : 'Area is required') : null,
              );
            },
          ),
          const SizedBox(height: 12),

          TextFormField(
            controller: _addressController,
            maxLines: 2,
            decoration: _inputDeco(isBn ? 'স্থায়ী / বর্তমান ঠিকানা' : 'Address / Residence', isBn ? 'গ্রাম, ডাকঘর, থানা, জেলা...' : 'Village, Road, Thana, District...'),
          ),
        ],
      ),
    );
  }

  Widget _buildNomineesSection(bool isBn) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
                  const Icon(Icons.person_pin_rounded, color: Color(0xFF7C3AED), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    isBn ? 'নমিনী বিবরণী (ঐচ্ছিক)' : 'Nominee Details (Optional)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              if (_nominees.length < 3)
                TextButton.icon(
                  onPressed: _addNominee,
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                  label: Text(isBn ? '+ নমিনী' : '+ Add', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF7C3AED),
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
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                isBn ? 'কোনো নমিনী যোগ করা হয়নি। প্রয়োজনে উপরে "+ নমিনী" বাটনে ট্যাপ করুন।' : 'No nominees added yet. Tap "+ Add" above to add one.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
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
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${isBn ? "নমিনী" : "Nominee"} #${i + 1}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF7C3AED)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 16, color: Color(0xFFDC2626)),
                          onPressed: () => _removeNominee(i),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: isBn ? 'মুছুন' : 'Remove',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nominees[i].name,
                      decoration: _inputDeco(isBn ? 'নমিনীর পুরো নাম *' : 'Nominee Name *', isBn ? 'নাম লিখুন' : 'Enter name'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _nominees[i].relationship,
                            decoration: _inputDeco(isBn ? 'সম্পর্ক' : 'Relationship', isBn ? 'যেমন: স্বামী/স্ত্রী/পুত্র' : 'e.g. Spouse, Son'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _nominees[i].percentage,
                            keyboardType: TextInputType.number,
                            decoration: _inputDeco(isBn ? 'অংশ (%)' : 'Share (%)', '100'),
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
                            decoration: _inputDeco(isBn ? 'মোবাইল' : 'Mobile', '01XXXXXXXXX'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _nominees[i].nid,
                            keyboardType: TextInputType.number,
                            decoration: _inputDeco(isBn ? 'এনআইডি' : 'NID', 'NID'),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
              const Icon(Icons.notes_rounded, color: Color(0xFF64748B), size: 18),
              const SizedBox(width: 8),
              Text(
                isBn ? 'মন্তব্য ও নোট (ঐচ্ছিক)' : 'Remarks & Notes (Optional)',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            decoration: _inputDeco(isBn ? 'অতিরিক্ত মন্তব্য' : 'Additional Notes', isBn ? 'সদস্য সম্পর্কে কোনো বিশেষ তথ্য থাকলে লিখুন...' : 'Enter any notes...'),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(fontSize: 12, color: Colors.grey.shade700),
      hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    );
  }
}
