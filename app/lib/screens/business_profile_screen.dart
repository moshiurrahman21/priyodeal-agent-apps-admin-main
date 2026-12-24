import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/finance_service.dart';
import '../theme/app_theme.dart';
import '../widgets/business_category_dropdown.dart';

/// Full-screen Business Profile page matching the clean icon-left form design.
/// Opens in view mode with "প্রোফাইল এডিট করুন"; tapping switches to edit mode
/// and saves updates via [AuthService.updateProfile].
class BusinessProfileScreen extends StatefulWidget {
  final AuthAccount account;
  final String? initialPhotoPath;

  const BusinessProfileScreen({
    super.key,
    required this.account,
    this.initialPhotoPath,
  });

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _shopCtrl;
  late final TextEditingController _ownerNameCtrl;
  late final TextEditingController _phone1Ctrl;
  final TextEditingController _phone2Ctrl = TextEditingController();
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  final TextEditingController _websiteCtrl = TextEditingController();
  final TextEditingController _tradeLicenseCtrl = TextEditingController();
  final TextEditingController _tinCtrl = TextEditingController();
  final TextEditingController _binCtrl = TextEditingController();
  final TextEditingController _descriptionCtrl = TextEditingController();

  int? _selectedCategoryId;
  String? _logoPath;
  bool _isEditing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final acc = widget.account;
    _shopCtrl = TextEditingController(text: acc.shopName);
    _ownerNameCtrl = TextEditingController(text: acc.name);
    _phone1Ctrl = TextEditingController(text: acc.phone);
    _emailCtrl = TextEditingController(text: acc.email);
    _addressCtrl = TextEditingController(text: acc.address);
    _selectedCategoryId = acc.businessCategoryId;
    _logoPath = widget.initialPhotoPath;
  }

  @override
  void dispose() {
    _shopCtrl.dispose();
    _ownerNameCtrl.dispose();
    _phone1Ctrl.dispose();
    _phone2Ctrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _websiteCtrl.dispose();
    _tradeLicenseCtrl.dispose();
    _tinCtrl.dispose();
    _binCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    if (!_isEditing) {
      setState(() => _isEditing = true);
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'ব্যবসায়িক লোগো যুক্ত করুন',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(ctx, ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text('ছবি তুলুন'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(ctx, ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded),
                    label: const Text('গ্যালারি'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
      );
      if (picked != null && mounted) {
        setState(() => _logoPath = picked.path);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ছবি নেওয়া যায়নি')),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final bn = authLanguageNotifier.value == AppLanguage.bn;
    try {
      final fresh = await AuthService.updateProfile(
        name: _ownerNameCtrl.text.trim(),
        phone: _phone1Ctrl.text.trim(),
        email: _emailCtrl.text.trim(),
        shopName: _shopCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        businessCategoryId: _selectedCategoryId,
      );
      await PartnerFinanceService.refresh();
      if (!mounted) return;
      ApiService.showNotice(
        bn ? 'প্রোফাইল সফলভাবে আপডেট হয়েছে' : 'Profile updated successfully',
      );
      Navigator.pop(context, {'account': fresh, 'photoPath': _logoPath});
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ApiService.showNotice(e.toString());
    }
  }

  Widget _iconFieldRow({
    required IconData icon,
    required String label,
    bool requiredField = false,
    required Widget field,
    required bool isDark,
  }) {
    final iconBg = isDark
        ? PartnerTheme.primaryBlue.withValues(alpha: 0.16)
        : const Color(0xFFEEF4FF);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 38,
            height: 38,
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: PartnerTheme.primaryBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    text: label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontFamily: 'NotoSansBengali',
                    ),
                    children: [
                      if (requiredField)
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(color: PartnerTheme.dangerRose),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                field,
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required bool isDark,
    Widget? suffixIcon,
  }) {
    final fill = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
    final borderCol = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 13,
        color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _isEditing ? borderCol : Colors.transparent),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _isEditing ? borderCol : Colors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: PartnerTheme.primaryBlue, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bn = authLanguageNotifier.value == AppLanguage.bn;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final personal = widget.account.isPersonal;
    final hasLogo = _logoPath != null &&
        _logoPath!.isNotEmpty &&
        File(_logoPath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              personal
                  ? (bn ? 'ব্যক্তিগত প্রোফাইল' : 'Personal Profile')
                  : (bn ? 'ব্যবসায়িক প্রোফাইল' : 'Business Profile'),
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
            ),
            Text(
              bn ? 'আপনার ব্যবসার তথ্য আপডেট করুন' : 'Update your business details',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white60 : const Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Image.asset(
              'assets/images/app_logo.png',
              height: 28,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderCol),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Business Logo Upload Box
                InkWell(
                  onTap: _pickLogo,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderCol),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: isDark
                                ? PartnerTheme.primaryBlue.withValues(alpha: 0.16)
                                : const Color(0xFFEAF1FF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: hasLogo
                              ? Image.file(File(_logoPath!), fit: BoxFit.cover)
                              : const Icon(
                                  Icons.camera_alt_rounded,
                                  color: PartnerTheme.primaryBlue,
                                  size: 28,
                                ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          personal
                              ? (bn ? 'প্রোফাইল ছবি' : 'Profile Photo')
                              : (bn ? 'ব্যবসায়িক লোগো' : 'Business Logo'),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: PartnerTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // 1. ব্যবসার নাম *
                if (!personal)
                  _iconFieldRow(
                    icon: Icons.storefront_outlined,
                    label: 'ব্যবসার নাম',
                    requiredField: true,
                    isDark: isDark,
                    field: TextFormField(
                      controller: _shopCtrl,
                      readOnly: !_isEditing,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      decoration: _fieldDecoration(
                        hint: 'প্রতিষ্ঠানের নাম লিখুন',
                        isDark: isDark,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'প্রতিষ্ঠানের নাম লিখুন'
                          : null,
                    ),
                  ),

                // 2. ব্যবসার ধরন *
                if (!personal)
                  _iconFieldRow(
                    icon: Icons.grid_view_rounded,
                    label: 'ব্যবসার ধরন',
                    requiredField: true,
                    isDark: isDark,
                    field: IgnorePointer(
                      ignoring: !_isEditing,
                      child: BusinessCategoryDropdown(
                        bn: bn,
                        selectedId: _selectedCategoryId,
                        required: false,
                        onChanged: (value) =>
                            setState(() => _selectedCategoryId = value),
                      ),
                    ),
                  ),

                // 3. মালিকের নাম *
                _iconFieldRow(
                  icon: Icons.person_outline_rounded,
                  label: personal ? 'পুরো নাম' : 'মালিকের নাম',
                  requiredField: true,
                  isDark: isDark,
                  field: TextFormField(
                    controller: _ownerNameCtrl,
                    readOnly: !_isEditing,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    decoration: _fieldDecoration(
                      hint: 'নাম লিখুন',
                      isDark: isDark,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'নাম লিখুন' : null,
                  ),
                ),

                // 4. ফোন ১ * (with Verified badge)
                _iconFieldRow(
                  icon: Icons.smartphone_rounded,
                  label: 'ফোন ১',
                  requiredField: true,
                  isDark: isDark,
                  field: TextFormField(
                    controller: _phone1Ctrl,
                    readOnly: !_isEditing,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    decoration: _fieldDecoration(
                      hint: '01XXXXXXXXX',
                      isDark: isDark,
                      suffixIcon: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: PartnerTheme.primaryEmerald,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              bn ? 'ভেরিফাইড' : 'Verified',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: PartnerTheme.primaryEmerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'ফোন নম্বর লিখুন'
                        : null,
                  ),
                ),

                // 5. ফোন ২
                _iconFieldRow(
                  icon: Icons.phone_android_rounded,
                  label: 'ফোন ২',
                  isDark: isDark,
                  field: TextFormField(
                    controller: _phone2Ctrl,
                    readOnly: !_isEditing,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    decoration: _fieldDecoration(
                      hint: '01XXXXXXXXX',
                      isDark: isDark,
                    ),
                  ),
                ),

                // 6. ইমেইল
                _iconFieldRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'ইমেইল',
                  isDark: isDark,
                  field: TextFormField(
                    controller: _emailCtrl,
                    readOnly: !_isEditing,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    decoration: _fieldDecoration(
                      hint: 'example@mail.com',
                      isDark: isDark,
                    ),
                  ),
                ),

                // 7. ঠিকানা
                _iconFieldRow(
                  icon: Icons.location_on_outlined,
                  label: 'ঠিকানা',
                  isDark: isDark,
                  field: TextFormField(
                    controller: _addressCtrl,
                    readOnly: !_isEditing,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    decoration: _fieldDecoration(
                      hint: 'দোকানের ঠিকানা লিখুন',
                      isDark: isDark,
                    ),
                  ),
                ),

                // 8. ওয়েবসাইট
                if (!personal)
                  _iconFieldRow(
                    icon: Icons.language_rounded,
                    label: 'ওয়েবসাইট',
                    isDark: isDark,
                    field: TextFormField(
                      controller: _websiteCtrl,
                      readOnly: !_isEditing,
                      keyboardType: TextInputType.url,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      decoration: _fieldDecoration(
                        hint: 'www.website.com',
                        isDark: isDark,
                      ),
                    ),
                  ),

                // 9. ট্রেড লাইসেন্স নং
                if (!personal)
                  _iconFieldRow(
                    icon: Icons.assignment_outlined,
                    label: 'ট্রেড লাইসেন্স নং',
                    isDark: isDark,
                    field: TextFormField(
                      controller: _tradeLicenseCtrl,
                      readOnly: !_isEditing,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      decoration: _fieldDecoration(
                        hint: 'ট্রেড লাইসেন্স নম্বর লিখুন',
                        isDark: isDark,
                      ),
                    ),
                  ),

                // 10. টিআইএন নং
                if (!personal)
                  _iconFieldRow(
                    icon: Icons.description_outlined,
                    label: 'টিআইএন নং',
                    isDark: isDark,
                    field: TextFormField(
                      controller: _tinCtrl,
                      readOnly: !_isEditing,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      decoration: _fieldDecoration(
                        hint: 'TIN Number',
                        isDark: isDark,
                      ),
                    ),
                  ),

                // 11. বিআইএন নং
                if (!personal)
                  _iconFieldRow(
                    icon: Icons.confirmation_number_outlined,
                    label: 'বিআইএন নং',
                    isDark: isDark,
                    field: TextFormField(
                      controller: _binCtrl,
                      readOnly: !_isEditing,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      decoration: _fieldDecoration(
                        hint: 'BIN Number',
                        isDark: isDark,
                      ),
                    ),
                  ),

                // 12. বিবরণ
                _iconFieldRow(
                  icon: Icons.info_outline_rounded,
                  label: 'বিবরণ',
                  isDark: isDark,
                  field: TextFormField(
                    controller: _descriptionCtrl,
                    readOnly: !_isEditing,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    decoration: _fieldDecoration(
                      hint: 'বিবরণ লিখুন...',
                      isDark: isDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: ElevatedButton.icon(
            onPressed: _saving
                ? null
                : () {
                    if (!_isEditing) {
                      setState(() => _isEditing = true);
                    } else {
                      _saveProfile();
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: PartnerTheme.primaryBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    _isEditing ? Icons.check_rounded : Icons.edit_outlined,
                    size: 19,
                  ),
            label: Text(
              _saving
                  ? 'সংরক্ষণ হচ্ছে...'
                  : (_isEditing
                      ? (bn ? 'প্রোফাইল সেভ করুন' : 'Save Profile')
                      : (bn ? 'প্রোফাইল এডিট করুন' : 'Edit Profile')),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
