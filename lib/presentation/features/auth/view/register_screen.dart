import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../domain/entities/user_account.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../routes/app_routes.dart';
import '../viewmodel/register_state.dart';
import '../viewmodel/register_viewmodel.dart';
import 'widgets/auth_ambient_background.dart';
import 'widgets/auth_animated_entrance.dart';
import 'widgets/auth_divider.dart';
import 'widgets/auth_header.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/cloud_backend_status_badge.dart';
import 'widgets/guest_migration_notice_card.dart';
import 'widgets/password_strength_meter.dart';
import 'widgets/registration_otp_bottom_sheet.dart';
import 'widgets/social_auth_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final RegisterViewModel _viewModel;
  StreamSubscription<AuthState>? _authStateSubscription;
  bool _isProcessingOAuth = false;
  bool _isMedicalInfoExpanded = false;

  @override
  void initState() {
    super.initState();
    _viewModel = RegisterViewModel();
    _initOAuthListener();
  }

  bool _isSocialOAuthUser(User user) {
    final provider = user.appMetadata['provider'] as String?;
    if (provider == 'google' || provider == 'apple') return true;
    final identities = user.identities;
    if (identities != null) {
      return identities.any(
        (i) => i.provider == 'google' || i.provider == 'apple',
      );
    }
    return false;
  }

  void _initOAuthListener() {
    final client = SupabaseConfig.client;
    if (client != null) {
      _authStateSubscription = client.auth.onAuthStateChange.listen(
        (data) async {
          final event = data.event;
          final session = data.session;
          if (_isProcessingOAuth ||
              _viewModel.isSocialCallInFlight ||
              !mounted ||
              session == null) {
            return;
          }

          final isCurrentScreen = ModalRoute.of(context)?.isCurrent ?? true;
          final shouldHandle = event == AuthChangeEvent.signedIn &&
              (_viewModel.isAwaitingOAuth ||
                  (isCurrentScreen && _isSocialOAuthUser(session.user)));

          if (shouldHandle) {
            _isProcessingOAuth = true;
            try {
              await closeInAppWebView();
            } catch (_) {}
            try {
              final user = session.user;
              final meta = user.userMetadata ?? const <String, dynamic>{};
              final success = await _viewModel.handleOAuthSessionSuccess(
                userId: user.id,
                email: user.email,
                fullName:
                    (meta['full_name'] as String?) ?? (meta['name'] as String?),
                avatarUrl: (meta['avatar_url'] as String?) ??
                    (meta['picture'] as String?),
              );
              if (success && mounted) {
                final account = _viewModel.state.createdAccount;
                if (account != null) {
                  _showSuccessRegistrationDialog(account);
                } else {
                  _navigateToTimeline();
                }
              }
            } finally {
              _isProcessingOAuth = false;
            }
          }
        },
        onError: (Object error) async {
          if (!mounted) return;
          final isCurrentScreen = ModalRoute.of(context)?.isCurrent ?? true;
          if (_viewModel.isAwaitingOAuth || isCurrentScreen) {
            try {
              await closeInAppWebView();
            } catch (_) {}
            _viewModel.handleOAuthError(error);
          }
        },
      );
    }
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    _viewModel.dispose();
    super.dispose();
  }

  void _navigateToTimeline() {
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.mainShell,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      body: Stack(
        children: [
          const Positioned.fill(
            child: AuthAmbientBackground(),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHeader(),
              Expanded(
                child: ListenableBuilder(
                  listenable: _viewModel,
                  builder: (context, _) {
                    final state = _viewModel.state;
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        AppLayoutTokens.screenPadding,
                        24,
                        AppLayoutTokens.screenPadding,
                        32 + bottomPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AuthAnimatedEntrance(
                            delay: const Duration(milliseconds: 60),
                            child: _buildTopAssuranceBlock(),
                          ),
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          Form(
                            key: _viewModel.formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AuthAnimatedEntrance(
                                  delay: const Duration(milliseconds: 140),
                                  child: SectionContainer(
                                    title: 'Thông tin tài khoản',
                                    subtitle:
                                        'Các trường bắt buộc để bảo vệ két hồ sơ',
                                    icon: Icons.verified_user_outlined,
                                    bottomSpacing: AppLayoutTokens.sectionGap,
                                    child: CleanCard(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AuthTextField(
                                            label: 'Họ và tên chủ hồ sơ',
                                            isRequired: true,
                                            hintText: 'Nguyễn Văn An',
                                            prefixIconAsset:
                                                'assets/icons/ic_user_badge.svg',
                                            controller:
                                                _viewModel.fullNameController,
                                            validator: InputValidators
                                                .validateFullName,
                                          ),
                                          const SizedBox(height: 16),
                                          AuthTextField(
                                            label: 'Số điện thoại hoặc Email',
                                            isRequired: true,
                                            hintText:
                                                '0912345678 hoặc ten@gmail.com',
                                            hintColor: AppColors.iceTextSlate,
                                            prefixIconAsset:
                                                'assets/icons/ic_contact_mail.svg',
                                            prefixIconWidth: 20,
                                            prefixIconHeight: 16,
                                            controller:
                                                _viewModel.contactController,
                                            validator: InputValidators
                                                .validateEmailOrPhone,
                                          ),
                                          const SizedBox(height: 16),
                                          AuthTextField(
                                            label: 'Mật khẩu bảo mật',
                                            isRequired: true,
                                            trailingLabel:
                                                state.passwordStrength.label,
                                            trailingLabelColor:
                                                AppColors.primary,
                                            hintText:
                                                'Nhập mật khẩu tối thiểu 6 ký tự',
                                            hintColor: AppColors.iceTextSlate,
                                            prefixIconAsset:
                                                'assets/icons/ic_password_shield.svg',
                                            prefixIconWidth: 16,
                                            prefixIconHeight: 18,
                                            controller:
                                                _viewModel.passwordController,
                                            obscureText: state.obscurePassword,
                                            onToggleObscure: _viewModel
                                                .togglePasswordVisibility,
                                            suffixIconAsset:
                                                'assets/icons/ic_eye_toggle.svg',
                                            onChanged:
                                                _viewModel.onPasswordChanged,
                                            validator: InputValidators
                                                .validatePassword,
                                          ),
                                          const SizedBox(height: 12),
                                          PasswordStrengthMeter(
                                            strength: state.passwordStrength,
                                          ),
                                          const SizedBox(height: 16),
                                          AuthTextField(
                                            label: 'Xác nhận lại mật khẩu',
                                            isRequired: true,
                                            hintText:
                                                'Nhập lại mật khẩu bảo mật',
                                            hintColor: AppColors.iceTextSlate,
                                            prefixIconAsset:
                                                'assets/icons/ic_lock_reset.svg',
                                            controller: _viewModel
                                                .confirmPasswordController,
                                            obscureText:
                                                state.obscureConfirmPassword,
                                            onToggleObscure: _viewModel
                                                .toggleConfirmPasswordVisibility,
                                            suffixIconAsset:
                                                'assets/icons/ic_eye_toggle.svg',
                                            validator: (val) {
                                              if (val == null || val.isEmpty) {
                                                return 'Vui lòng xác nhận mật khẩu';
                                              }
                                              if (val !=
                                                  _viewModel.passwordController
                                                      .text) {
                                                return 'Mật khẩu xác nhận không khớp';
                                              }
                                              return null;
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                AuthAnimatedEntrance(
                                  delay: const Duration(milliseconds: 240),
                                  child: _buildOptionalMedicalCard(state),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          AuthAnimatedEntrance(
                            delay: const Duration(milliseconds: 340),
                            child: _buildSecurityOptionsCard(
                              enableBiometric: state.enableBiometric,
                              acceptedTerms: state.acceptedTerms,
                            ),
                          ),
                          if (state.isAwaitingOAuth) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Đang chờ xác thực tài khoản trên trình duyệt...',
                                      textAlign: TextAlign.left,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.iceTextNavy,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _viewModel.cancelPendingOAuth,
                                    child: const Text(
                                      'Hủy',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (state.errorMessage != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.iceDangerBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.error,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 2),
                                        child: Icon(
                                          Icons.info_outline,
                                          size: 20,
                                          color: AppColors.error,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          state.errorMessage!,
                                          textAlign: TextAlign.left,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            color: AppColors.error,
                                            fontWeight: FontWeight.w600,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (state.errorMessage!
                                      .contains('đã được đăng ký')) ...[
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.surfaceLight,
                                          foregroundColor: AppColors.primary,
                                          side: const BorderSide(
                                            color: AppColors.primary,
                                            width: 1.5,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.login,
                                          size: 20,
                                        ),
                                        label: const Text(
                                          'Chuyển sang Đăng Nhập ngay',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        onPressed: () {
                                          Navigator.pushReplacementNamed(
                                            context,
                                            AppRoutes.login,
                                            arguments: _viewModel
                                                .contactController.text
                                                .trim(),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          AuthAnimatedEntrance(
                            delay: const Duration(milliseconds: 420),
                            child: _buildPrimaryCtaButton(state.isLoading),
                          ),
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          const AuthAnimatedEntrance(
                            delay: Duration(milliseconds: 480),
                            child: AuthDivider(
                              text: 'Hoặc đăng ký nhanh',
                              textColor: AppColors.iceTextSlate,
                            ),
                          ),
                          const SizedBox(height: 16),
                          AuthAnimatedEntrance(
                            delay: const Duration(milliseconds: 540),
                            child: _buildSocialButtons(state.isLoading),
                          ),
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          const AuthAnimatedEntrance(
                            delay: Duration(milliseconds: 600),
                            child: GuestMigrationNoticeCard(),
                          ),
                          const SizedBox(height: 24),
                          AuthAnimatedEntrance(
                            delay: const Duration(milliseconds: 660),
                            child: _buildSignInRedirect(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionalMedicalCard(RegisterState state) {
    final dobText = _viewModel.dobController.text.trim();
    final summaryParts = <String>[
      state.gender,
      'Nhóm máu ${state.bloodType}',
      if (dobText.isNotEmpty) dobText,
    ];

    return CleanCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isMedicalInfoExpanded = !_isMedicalInfoExpanded;
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.iceAccentCream,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.iceBorderCream,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.medical_information_outlined,
                      size: 22,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hồ sơ y tế ban đầu (Tùy chọn)',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isMedicalInfoExpanded
                              ? 'Có thể cập nhật chi tiết sau trong trang Hồ sơ'
                              : summaryParts.join(' • '),
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isMedicalInfoExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      Text(
                        _isMedicalInfoExpanded ? 'Thu gọn' : 'Mở',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Visibility(
            visible: _isMedicalInfoExpanded,
            maintainState: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDemographicsColumn(state),
                  const SizedBox(height: 16),
                  _buildGenderSelector(state.gender),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemographicsColumn(RegisterState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthTextField(
          label: 'Ngày tháng năm sinh',
          isRequired: false,
          readOnly: true,
          hintText: 'Chọn ngày sinh',
          prefixIconAsset: 'assets/icons/ic_prof_cake_dob.svg',
          controller: _viewModel.dobController,
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              locale: const Locale('vi', 'VN'),
              helpText: 'CHỌN NGÀY SINH',
              confirmText: 'CHỌN',
              cancelText: 'HỦY',
              initialDate: state.dateOfBirth ?? DateTime(1965, 1, 1),
              firstDate: DateTime(1920),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: AppColors.primary,
                      onPrimary: Colors.white,
                      surface: Colors.white,
                      onSurface: AppColors.iceTextNavy,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              _viewModel.setDateOfBirth(picked);
            }
          },
        ),
        const SizedBox(height: 16),
        const Text(
          'Nhóm máu',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
          alignment: Alignment.centerLeft,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: state.bloodType,
              isExpanded: true,
              style: const TextStyle(
                fontSize: 17,
                color: AppColors.iceTextNavy,
                fontWeight: FontWeight.w500,
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
                size: 24,
              ),
              items: const [
                DropdownMenuItem(value: 'O+', child: Text('O+')),
                DropdownMenuItem(value: 'A+', child: Text('A+')),
                DropdownMenuItem(value: 'B+', child: Text('B+')),
                DropdownMenuItem(value: 'AB+', child: Text('AB+')),
                DropdownMenuItem(value: 'O-', child: Text('O-')),
                DropdownMenuItem(value: 'A-', child: Text('A-')),
                DropdownMenuItem(value: 'B-', child: Text('B-')),
                DropdownMenuItem(value: 'AB-', child: Text('AB-')),
                DropdownMenuItem(
                  value: 'Chưa rõ',
                  child: Text('Chưa rõ'),
                ),
              ],
              onChanged: (val) {
                if (val != null) _viewModel.setBloodType(val);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSelector(String selectedGender) {
    const genders = ['Nam', 'Nữ', 'Khác'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Giới tính sinh học',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < genders.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: Material(
                  color: selectedGender == genders[i]
                      ? AppColors.iceAccentCream
                      : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => _viewModel.setGender(genders[i]),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectedGender == genders[i]
                              ? AppColors.primary
                              : AppColors.checkboxBorder,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        genders[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: selectedGender == genders[i]
                              ? AppColors.primary
                              : AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildTopAssuranceBlock() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CloudBackendStatusBadge(),
        SizedBox(height: 16),
        Text(
          'Tạo Tài Khoản Mới',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Khởi tạo két hồ sơ y tế cá nhân & gia đình mã hóa đầu cuối.',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.iceTextSlate,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildSecurityOptionsCard({
    required bool enableBiometric,
    required bool acceptedTerms,
  }) {
    return CleanCard(
      backgroundColor: AppColors.surfaceLight,
      borderColor: AppColors.checkboxBorder,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => _viewModel.toggleBiometric(!enableBiometric),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCheckboxBox(enableBiometric),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Flexible(
                              child: Text(
                                'Kích hoạt sinh trắc học',
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.iceTextNavy,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SvgPicture.asset(
                              (!kIsWeb && (Platform.isIOS || Platform.isMacOS))
                                  ? 'assets/icons/ic_apple_face_id.svg'
                                  : 'assets/icons/ic_fingerprint_small.svg',
                              width: 18,
                              height: 18,
                              colorFilter: const ColorFilter.mode(
                                AppColors.primary,
                                BlendMode.srcIn,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Mở khóa nhanh bằng Face ID hoặc Vân tay.',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => _viewModel.toggleAcceptedTerms(!acceptedTerms),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCheckboxBox(acceptedTerms),
                  const SizedBox(width: 12),
                  Expanded(
                    child: RichText(
                      textAlign: TextAlign.left,
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextNavy,
                          height: 1.45,
                        ),
                        children: [
                          TextSpan(text: 'Tôi đồng ý với '),
                          TextSpan(
                            text: 'Điều khoản Dịch vụ',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                          TextSpan(text: ' & '),
                          TextSpan(
                            text: 'Chính sách Bảo mật Y tế HIPAA',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                          TextSpan(text: '.'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxBox(bool checked) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: checked ? AppColors.iceAccentCream : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: checked ? AppColors.primary : AppColors.checkboxBorder,
            width: 1.5,
          ),
        ),
        child: checked
            ? const Center(
                child: Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildPrimaryCtaButton(bool isLoading) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading
            ? null
            : () async {
                final nextStep =
                    await _viewModel.initiateRegistrationFlow();
                if (!mounted) return;

                if (nextStep == RegistrationFlowStep.requirePhoneOtp ||
                    nextStep == RegistrationFlowStep.requireEmailOtp) {
                  RegistrationOtpBottomSheet.show(
                    context: context,
                    viewModel: _viewModel,
                    onSuccess: (account) {
                      if (mounted) {
                        _showSuccessRegistrationDialog(account);
                      }
                    },
                  );
                } else if (nextStep == RegistrationFlowStep.completed) {
                  final account = _viewModel.state.createdAccount;
                  if (account != null) {
                    _showSuccessRegistrationDialog(account);
                  } else {
                    _navigateToTimeline();
                  }
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Flexible(
                    child: Text(
                      'Đăng Ký Tài Khoản',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SvgPicture.asset(
                    'assets/icons/ic_arrow_right_lg.svg',
                    width: 15,
                    height: 15,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSocialButtons(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SocialAuthButton(
          text: 'Đăng ký nhanh với Google',
          iconAsset: 'assets/icons/ic_google.svg',
          iconWidth: 20,
          iconHeight: 20,
          height: 52,
          onPressed: isLoading
              ? () {}
              : () async {
                  final ok = await _viewModel.registerWithSocial('google');
                  if (ok) {
                    if (!_viewModel.state.isAwaitingOAuth &&
                        _viewModel.state.createdAccount != null) {
                      _showSuccessRegistrationDialog(
                        _viewModel.state.createdAccount!,
                      );
                    }
                  } else if (mounted &&
                      _viewModel.state.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _viewModel.state.errorMessage!,
                          style: const TextStyle(fontSize: 16),
                        ),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
        ),
        const SizedBox(height: 12),
        SocialAuthButton(
          text: 'Đăng ký nhanh với Apple ID',
          iconAsset: 'assets/icons/ic_apple_dark.svg',
          iconWidth: 20,
          iconHeight: 20,
          height: 52,
          onPressed: isLoading
              ? () {}
              : () async {
                  final ok = await _viewModel.registerWithSocial('apple');
                  if (ok) {
                    if (!_viewModel.state.isAwaitingOAuth &&
                        _viewModel.state.createdAccount != null) {
                      _showSuccessRegistrationDialog(
                        _viewModel.state.createdAccount!,
                      );
                    }
                  } else if (mounted &&
                      _viewModel.state.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _viewModel.state.errorMessage!,
                          style: const TextStyle(fontSize: 16),
                        ),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
        ),
      ],
    );
  }

  Widget _buildSignInRedirect() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Đã có tài khoản Sổ Tay Y Tế?',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.login_rounded,
              size: 22,
              color: AppColors.primary,
            ),
            label: const Text(
              'Đăng nhập ngay',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                height: 1.4,
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.surfaceLight,
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showSuccessRegistrationDialog(UserAccount account) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
          ),
          backgroundColor: AppColors.surfaceLight,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.iceAccentCream,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.iceBorderCream,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/ic_shield_check.svg',
                          width: 24,
                          height: 24,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Cấp Thẻ Y Tế Thành Công!',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Hồ sơ của bạn đã được khởi tạo và mã hóa an toàn trên hệ thống Sổ Tay Y Tế.',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.iceTextSlate,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.iceBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MÃ ĐỊNH DANH HỒ SƠ Y TẾ',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        account.patientCode,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 28,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                          height: 1.25,
                        ),
                      ),
                      const Divider(height: 24, color: AppColors.divider),
                      KeyValueRow(label: 'Chủ thẻ', value: account.fullName),
                      KeyValueRow(
                        label: 'Liên hệ',
                        value: account.primaryContact,
                      ),
                      KeyValueRow(
                        label: 'Nhóm máu',
                        value: account.bloodType ?? 'Chưa rõ',
                        valueColor: AppColors.primary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      _navigateToTimeline();
                    },
                    child: const Text(
                      'Bắt Đầu Sử Dụng',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
