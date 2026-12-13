import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/models/member.dart';
import '../../features/auth/auth_provider.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/member_avatar.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import 'member_detail_screen.dart';
import 'members_screen.dart';
import '../../l10n/l10n.dart';
import '../../core/theme/app_palette.dart';

class MemberEditScreen extends ConsumerStatefulWidget {
  final Member member;
  const MemberEditScreen({super.key, required this.member});

  @override
  ConsumerState<MemberEditScreen> createState() => _MemberEditScreenState();
}

class _MemberEditScreenState extends ConsumerState<MemberEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _nameBnController;
  late TextEditingController _mobileController;
  late TextEditingController _nidController;
  late TextEditingController _addressController;
  late TextEditingController _fatherHusbandController;
  late TextEditingController _motherController;
  late TextEditingController _occupationController;
  late TextEditingController _notesController;

  late String _gender;
  late String _status;
  DateTime? _dob;
  XFile? _selectedImage;
  bool _isSaving = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _nameController = TextEditingController(text: m.name);
    _nameBnController = TextEditingController(text: m.nameBn ?? '');
    _mobileController = TextEditingController(text: m.mobile ?? '');
    _nidController = TextEditingController(text: m.nid ?? '');
    _addressController = TextEditingController(text: m.address ?? '');
    _fatherHusbandController = TextEditingController(text: m.fatherHusbandName ?? '');
    _motherController = TextEditingController(text: m.motherName ?? '');
    _occupationController = TextEditingController(text: m.occupation ?? '');
    _notesController = TextEditingController(text: m.notes ?? '');

    _gender = (m.gender != null && ['male', 'female', 'other'].contains(m.gender!.toLowerCase()))
        ? m.gender!.toLowerCase()
        : 'male';
    _status = (['active', 'inactive', 'suspended', 'closed'].contains(m.status.toLowerCase()))
        ? m.status.toLowerCase()
        : 'active';

    if (m.dob != null && m.dob!.isNotEmpty) {
      _dob = DateTime.tryParse(m.dob!);
    }
  }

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
    super.dispose();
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.couldNotSelectPhotoE(e)), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
                decoration: BoxDecoration(
                  color: context.palette.grey300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                context.l10n.memberProfilePhoto,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.palette.blue50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.photo_camera_rounded, color: context.palette.blue600),
                ),
                title: Text(context.l10n.takeAPhotoWithTheCamera, style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.palette.emerald50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.photo_library_rounded, color: context.palette.emerald600),
                ),
                title: Text(context.l10n.chooseFromGallery2, style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_selectedImage != null)
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: context.palette.red50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.delete_outline_rounded, color: context.palette.red600),
                  ),
                  title: Text(context.l10n.discardSelectedPhoto, style: TextStyle(color: context.palette.red600, fontWeight: FontWeight.w600)),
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final api = ref.read(apiClientProvider);

      // Prepare member text update payload
      final payload = <String, dynamic>{
        'name': _nameController.text.trim(),
        'name_bn': _nameBnController.text.trim(),
        'mobile': _mobileController.text.trim(),
        'nid': _nidController.text.trim(),
        'address': _addressController.text.trim(),
        'father_husband_name': _fatherHusbandController.text.trim(),
        'mother_name': _motherController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'gender': _gender,
        'status': _status,
        'notes': _notesController.text.trim(),
      };

      if (_dob != null) {
        payload['dob'] = DateFormatter.api(_dob!);
      }

      // Update text profile details
      await api.dio.put('${ApiEndpoints.members}/${widget.member.id}', data: payload);

      // If a new photo was picked, upload it via multipart
      if (_selectedImage != null) {
        final formData = FormData.fromMap({
          'photo': await MultipartFile.fromFile(
            _selectedImage!.path,
            filename: 'photo_${widget.member.id}.jpg',
          ),
        });
        await api.dio.post('${ApiEndpoints.members}/${widget.member.id}/photo', data: formData);
      }

      // Invalidate relevant providers to update all member screens
      ref.invalidate(memberDetailProvider(widget.member.id));
      ref.invalidate(membersProvider(''));

      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(child: Text(context.l10n.memberProfileUpdatedSuccessfully)),
              ],
            ),
            backgroundColor: context.palette.emerald600,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(context.l10n.couldNotUpdateE(e)),
            backgroundColor: context.palette.red600,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.slate50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          context.l10n.nameEdit(widget.member.name),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.check_rounded, color: Colors.white, size: 20),
            label: Text(context.l10n.save2, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            // Profile Photo Header Section
            _buildPhotoPickerCard(),
            const SizedBox(height: 16),

            // Member ID & Center Header Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.palette.blue50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.palette.blue200),
              ),
              child: Row(
                children: [
                  Icon(Icons.badge_outlined, color: context.palette.blue600, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.memberNoMemberno(widget.member.accountNumbers),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: context.palette.blue800,
                          ),
                        ),
                        if (widget.member.area != null)
                          Text(
                            context.l10n.somitiAreaValue(widget.member.area!.name),
                            style: TextStyle(fontSize: 11, color: context.palette.blue500),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Section 1: Basic Information
            _buildSectionCard(
              title: context.l10n.basicInformation2,
              icon: Icons.person_outline_rounded,
              children: [
                _buildTextField(
                  controller: _nameController,
                  label: context.l10n.fullNameEnglish2,
                  hint: context.l10n.enterTheMemberSName,
                  validator: (v) => (v == null || v.trim().isEmpty) ? context.l10n.nameIsRequired3 : null,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _nameBnController,
                  label: context.l10n.nameBangla,
                  hint: context.l10n.enterNameInBangla,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown<String>(
                        label: context.l10n.gender,
                        value: _gender,
                        items: [
                          DropdownMenuItem(value: 'male', child: Text(context.l10n.male)),
                          DropdownMenuItem(value: 'female', child: Text(context.l10n.female)),
                          DropdownMenuItem(value: 'other', child: Text(context.l10n.other)),
                        ],
                        onChanged: (v) => setState(() => _gender = v ?? 'male'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDropdown<String>(
                        label: context.l10n.status,
                        value: _status,
                        items: [
                          DropdownMenuItem(value: 'active', child: Text(context.l10n.active2)),
                          DropdownMenuItem(value: 'inactive', child: Text(context.l10n.inactive)),
                          DropdownMenuItem(value: 'suspended', child: Text(context.l10n.suspended)),
                          DropdownMenuItem(value: 'closed', child: Text(context.l10n.closed)),
                        ],
                        onChanged: (v) => setState(() => _status = v ?? 'active'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _dob ?? DateTime(1995, 1, 1),
                      firstDate: DateTime(1940),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => _dob = picked);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: context.palette.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.palette.grey300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.dateOfBirth2, style: TextStyle(fontSize: 11, color: context.palette.grey600)),
                            const SizedBox(height: 2),
                            Text(
                              _dob != null ? DateFormatter.display(_dob!) : context.l10n.selectDateOfBirth,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _dob != null ? context.palette.slate900 : context.palette.grey400,
                              ),
                            ),
                          ],
                        ),
                        Icon(Icons.calendar_month_outlined, size: 20, color: context.palette.grey600),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Section 2: Contact & Identification
            _buildSectionCard(
              title: context.l10n.contactId,
              icon: Icons.contact_phone_outlined,
              children: [
                _buildTextField(
                  controller: _mobileController,
                  label: context.l10n.mobileNumber2,
                  hint: context.l10n.n01xxxxxxxxx,
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined, size: 18),
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _nidController,
                  label: context.l10n.nationalIdNid,
                  hint: context.l10n.enterNationalIdNumber,
                  prefixIcon: const Icon(Icons.credit_card_outlined, size: 18),
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _occupationController,
                  label: context.l10n.occupation,
                  hint: context.l10n.eGBusinessTeachingFarming,
                  prefixIcon: const Icon(Icons.work_outline_rounded, size: 18),
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _addressController,
                  label: context.l10n.address2,
                  hint: context.l10n.villagePostOfficeUpazilaDistrict,
                  maxLines: 2,
                  prefixIcon: const Icon(Icons.location_on_outlined, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Section 3: Family & Notes
            _buildSectionCard(
              title: context.l10n.familyInformationRemarks,
              icon: Icons.family_restroom_outlined,
              children: [
                _buildTextField(
                  controller: _fatherHusbandController,
                  label: context.l10n.fatherSHusbandSName,
                  hint: context.l10n.enterFatherSOrHusbandS,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _motherController,
                  label: context.l10n.motherSName,
                  hint: context.l10n.enterMotherSName,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _notesController,
                  label: context.l10n.remarksNotes,
                  hint: context.l10n.additionalInformationAboutTheMember,
                  maxLines: 3,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 2,
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      context.l10n.saveChanges,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }

  Widget _buildPhotoPickerCard() {
    final hasLocalImage = _selectedImage != null;
    final photoUrl = widget.member.photoUrl;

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
      child: Row(
        children: [
          // Avatar display
          GestureDetector(
            onTap: _showImagePickerSheet,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.palette.blue50,
                    border: Border.all(color: context.palette.blue600, width: 2),
                    image: hasLocalImage
                        ? DecorationImage(
                            image: FileImage(File(_selectedImage!.path)),
                            fit: BoxFit.cover,
                          )
                        : (photoUrl != null && photoUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(MemberAvatar.resolveUrl(photoUrl)!),
                                fit: BoxFit.cover,
                                onError: (exception, stackTrace) {},
                              )
                            : null),
                  ),
                  alignment: Alignment.center,
                  child: (!hasLocalImage && (photoUrl == null || photoUrl.isEmpty))
                      ? Text(
                          widget.member.name.isNotEmpty ? widget.member.name[0].toUpperCase() : 'স',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: context.palette.blue600,
                          ),
                        )
                      : null,
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt_rounded, size: 13, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.profilePhoto,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: context.palette.slate900),
                ),
                const SizedBox(height: 4),
                Text(
                  hasLocalImage
                      ? context.l10n.newPhotoSelected
                      : (photoUrl != null ? context.l10n.tapToChangePhoto : context.l10n.noPhotoUploadedYet),
                  style: TextStyle(
                    fontSize: 12,
                    color: hasLocalImage ? context.palette.emerald600 : context.palette.grey600,
                    fontWeight: hasLocalImage ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _showImagePickerSheet,
                  icon: const Icon(Icons.photo_camera_outlined, size: 14),
                  label: Text(
                    hasLocalImage || photoUrl != null ? context.l10n.changePhoto2 : context.l10n.uploadPhoto,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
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
              Icon(icon, size: 18, color: context.palette.blue600),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: context.palette.slate900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    Widget? prefixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: TextStyle(fontSize: 13, color: context.palette.slate900),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(color: context.palette.grey400, fontSize: 13),
        prefixIcon: prefixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.palette.grey300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.palette.grey300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.palette.blue600, width: 1.5),
        ),
        filled: true,
        fillColor: context.palette.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      style: TextStyle(fontSize: 13, color: context.palette.slate900),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.palette.grey300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.palette.grey300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.palette.blue600, width: 1.5),
        ),
        filled: true,
        fillColor: context.palette.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}
