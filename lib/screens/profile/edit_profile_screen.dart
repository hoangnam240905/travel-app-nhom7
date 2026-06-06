import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../utils/contact_normalizer.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _avatarUrlCtrl = TextEditingController();
  final _userService = UserService();

  bool _isInitialLoading = true;
  bool _isSaving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _bioCtrl.dispose();
    _avatarUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final user = await _userService.getCurrentUserProfile();
      final firebaseUser = FirebaseAuth.instance.currentUser;
      _fillForm(
        user ??
            UserModel(
              id: firebaseUser?.uid ?? '',
              fullName: firebaseUser?.displayName ?? '',
              email: firebaseUser?.email ?? '',
              phone: firebaseUser?.phoneNumber ?? '',
              avatarUrl: firebaseUser?.photoURL ?? '',
            ),
      );
    } catch (e) {
      _loadError = 'Không thể tải hồ sơ: ${_friendlyError(e)}';
    } finally {
      if (mounted) setState(() => _isInitialLoading = false);
    }
  }

  void _fillForm(UserModel user) {
    _nameCtrl.text = user.fullName;
    _phoneCtrl.text = user.phone;
    _emailCtrl.text = user.email;
    _bioCtrl.text = user.bio;
    _avatarUrlCtrl.text = user.avatarUrl;
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await _userService.updateCurrentUserProfile(
        fullName: _nameCtrl.text,
        phone: _phoneCtrl.text,
        bio: _bioCtrl.text,
        avatarUrl: _avatarUrlCtrl.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thông tin đã được cập nhật!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_friendlyError(e)),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
            size: 22,
          ),
        ),
        title: Text('Chỉnh sửa hồ sơ', style: AppTextStyles.appBarTitle),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.danger,
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                _loadError!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Thử lại',
                width: 140,
                height: 44,
                onPressed: () {
                  setState(() {
                    _isInitialLoading = true;
                    _loadError = null;
                  });
                  _loadProfile();
                },
              ),
            ],
          ),
        ),
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _AvatarPreview(
                    avatarUrl: _avatarUrlCtrl.text.trim(),
                    displayName: _nameCtrl.text.trim(),
                    onTapCamera: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Upload ảnh đại diện chưa được hỗ trợ. Hãy nhập URL ảnh nếu muốn đổi avatar.',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nhập URL ảnh đại diện nếu bạn muốn thay đổi',
                    style: AppTextStyles.link.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 28),
                  AppTextField(
                    hint: 'Nhập họ tên',
                    label: 'Họ tên',
                    controller: _nameCtrl,
                    keyboardType: TextInputType.name,
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập họ tên';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    hint: 'Nhập số điện thoại',
                    label: 'Số điện thoại',
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      final phone = value?.trim() ?? '';
                      if (phone.isEmpty) return null;
                      if (ContactNormalizer.vietnamPhoneError(
                            phone,
                            required: false,
                          ) !=
                          null) {
                        return 'Số điện thoại chỉ nên gồm chữ số';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    hint: 'Email',
                    label: 'Email',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    enabled: false,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    hint: 'Nhập URL ảnh đại diện',
                    label: 'Avatar URL',
                    controller: _avatarUrlCtrl,
                    keyboardType: TextInputType.url,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  _BioField(controller: _bioCtrl),
                  const SizedBox(height: 24),
                  _SecurityNotice(),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              20 + MediaQuery.of(context).padding.bottom,
            ),
            child: AppButton(
              label: 'Lưu thay đổi',
              isLoading: _isSaving,
              onPressed: _onSave,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarPreview extends StatelessWidget {
  final String avatarUrl;
  final String displayName;
  final VoidCallback onTapCamera;

  const _AvatarPreview({
    required this.avatarUrl,
    required this.displayName,
    required this.onTapCamera,
  });

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarUrl.isNotEmpty;
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primarySurface,
            backgroundImage: hasAvatar ? NetworkImage(avatarUrl) : null,
            onBackgroundImageError: hasAvatar
                ? (exception, stackTrace) {}
                : null,
            child: hasAvatar
                ? null
                : Text(
                    _initial(displayName),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          Positioned(
            bottom: 2,
            right: 2,
            child: GestureDetector(
              onTap: onTapCamera,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: AppColors.textWhite,
                  size: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BioField extends StatelessWidget {
  final TextEditingController controller;

  const _BioField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Giới thiệu', style: AppTextStyles.labelLarge),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          minLines: 3,
          maxLines: 5,
          keyboardType: TextInputType.multiline,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: 'Viết vài dòng về bạn',
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textHint,
            ),
            filled: true,
            fillColor: AppColors.cardBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 0.8),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SecurityNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.security_rounded,
            color: AppColors.warning,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xác thực tài khoản',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Email đăng nhập không được thay đổi ở màn này. Các thông tin còn lại sẽ được lưu vào hồ sơ Firestore của bạn.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: const Color(0xFF8D6E00),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _friendlyError(Object error) {
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'Bạn không có quyền cập nhật hồ sơ này.';
      case 'unavailable':
        return 'Không thể kết nối Firebase. Vui lòng thử lại.';
      default:
        return error.message ?? 'Có lỗi Firebase xảy ra.';
    }
  }
  return error.toString().replaceFirst('Exception: ', '');
}

String _initial(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
}
