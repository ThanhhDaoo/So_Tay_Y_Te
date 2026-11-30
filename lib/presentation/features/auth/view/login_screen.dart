import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../viewmodel/login_viewmodel.dart';
import 'widgets/auth_ambient_background.dart';
import 'widgets/auth_animated_entrance.dart';
import 'widgets/auth_divider.dart';
import 'widgets/auth_header.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/cloud_backend_status_badge.dart';
import 'widgets/forgot_password_bottom_sheet.dart';
import 'widgets/guest_mode_card.dart';
import 'widgets/phone_otp_bottom_sheet.dart';
import 'widgets/pulsing_biometric_button.dart';
import 'widgets/social_auth_button.dart';

class LoginScreen extends StatefulWidget {
  final String? initialIdentifier;
  final String? initialOAuthError;

  const LoginScreen({
    super.key,
    this.initialIdentifier,
    this.initialOAuthError,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginViewModel _viewModel;
  StreamSubscription<AuthState>? _authStateSubscription;
  bool _isProcessingOAuth = false;

  @override
  void initState() {
    super.initState();
    _viewModel = LoginViewModel();
    if (widget.initialIdentifier != null &&
        widget.initialIdentifier!.isNotEmpty) {
      _viewModel.identifierController.text = widget.initialIdentifier!;
    }
    if (widget.initialOAuthError != null &&
        widget.initialOAuthError!.isNotEmpty) {
      _viewModel.handleOAuthError(widget.initialOAuthError!);
    }
    _initOAuthListener();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAutoLogin();
    });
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
                await _handleLoginSuccess();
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

  Future<void> _checkAutoLogin() async {
    final hasActiveSession = await _viewModel.checkAutoLogin();
    if (!hasActiveSession || !mounted) return;

    if (_viewModel.state.requiresAppLockUnlock) {
      if (AppRoutes.isAppLockShowing) return;
      AppRoutes.isAppLockShowing = true;
      Navigator.pushNamed(
        context,
        AppRoutes.appLock,
        arguments: () {
          AppRoutes.isAppLockShowing = false;
          if (mounted) {
            _handleLoginSuccess();
          }
        },
      );
    } else {
      await _handleLoginSuccess();
    }
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleLoginSuccess() async {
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
                            child: _buildWelcomeHeading(),
                          ),
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          Form(
                            key: _viewModel.formKey,
                            child: AuthAnimatedEntrance(
                              delay: const Duration(milliseconds: 140),
                              child: CleanCard(
                                padding: const EdgeInsets.all(
                                  AppLayoutTokens.cardPadding,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AuthTextField(
                                      label:
                                          'Số điện thoại, Email hoặc Mã hồ sơ',
                                      trailingLabel: 'VD: 0912... hoặc STYT',
                                      trailingLabelColor:
                                          AppColors.iceTextSlate,
                                      hintText: '0912345678 hoặc email',
                                      prefixIconAsset:
                                          'assets/icons/ic_badge_id.svg',
                                      controller:
                                          _viewModel.identifierController,
                                      validator: InputValidators
                                          .validateLoginIdentifier,
                                    ),
                                    const SizedBox(height: 16),
                                    AuthTextField(
                                      label: 'Mật khẩu hồ sơ',
                                      hintText: 'Nhập mật khẩu',
                                      prefixIconAsset:
                                          'assets/icons/ic_lock.svg',
                                      prefixIconWidth: 16,
                                      prefixIconHeight: 20,
                                      controller: _viewModel.passwordController,
                                      obscureText: state.obscurePassword,
                                      onToggleObscure:
                                          _viewModel.togglePasswordVisibility,
                                      suffixIconAsset:
                                          'assets/icons/ic_eye.svg',
                                      validator:
                                          InputValidators.validatePassword,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildRememberAndForgot(state.rememberMe),
                                    if (state.isAwaitingOAuth) ...[
                                      const SizedBox(height: 16),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AppColors.iceAccentCream,
                                          borderRadius:
                                              BorderRadius.circular(12),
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
                                              onPressed: _viewModel
                                                  .cancelPendingOAuth,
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
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AppColors.iceDangerBg,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: AppColors.error,
                                            width: 1.5,
                                          ),
                                        ),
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
                                    const SizedBox(height: 20),
                                    _buildPrimaryActionColumn(state.isLoading),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          const AuthAnimatedEntrance(
                            delay: Duration(milliseconds: 300),
                            child: AuthDivider(
                              text: 'Hoặc tiếp tục nhanh với',
                            ),
                          ),
                          const SizedBox(height: 16),
                          AuthAnimatedEntrance(
                            delay: const Duration(milliseconds: 360),
                            child: _buildSocialOptions(state.isLoading),
                          ),
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          AuthAnimatedEntrance(
                            delay: const Duration(milliseconds: 420),
                            child: GuestModeCard(
                              onContinueAsGuest: () async {
                                final ok =
                                    await _viewModel.continueAsGuestOffline();
                                if (ok) await _handleLoginSuccess();
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          AuthAnimatedEntrance(
                            delay: const Duration(milliseconds: 480),
                            child: _buildSignUpRedirect(),
                          ),
                          const SizedBox(height: 16),
                          AuthAnimatedEntrance(
                            delay: const Duration(milliseconds: 540),
                            child: _buildSecurityFootnote(),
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

  Widget _buildWelcomeHeading() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CloudBackendStatusBadge(),
        SizedBox(height: 16),
        Text(
          'Chào mừng trở lại',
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
          'Đăng nhập để đồng bộ hồ sơ sức khỏe với Cloud và chia sẻ an toàn cùng bác sĩ.',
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

  Widget _buildSocialOptions(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SocialAuthButton(
          text: 'Đăng nhập với Số Điện Thoại / OTP',
          iconAsset: 'assets/icons/ic_phone.svg',
          iconWidth: 16,
          iconHeight: 20,
          height: 52,
          onPressed: isLoading
              ? () {}
              : () {
                  PhoneOtpBottomSheet.show(
                    context: context,
                    viewModel: _viewModel,
                    onSuccess: (account) async {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Xin chào ${account.fullName}! Mã hồ sơ: ${account.patientCode}',
                            style: const TextStyle(fontSize: 16),
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                      await _handleLoginSuccess();
                    },
                  );
                },
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  label: 'Đăng nhập với Google',
                  child: SocialAuthButton(
                    text: 'Google',
                    iconAsset: 'assets/icons/ic_google.svg',
                    iconWidth: 20,
                    iconHeight: 20,
                    height: 52,
                    onPressed: isLoading
                        ? () {}
                        : () async {
                            final ok =
                                await _viewModel.signInWithSocial('google');
                            if (ok) {
                              if (!_viewModel.state.isAwaitingOAuth &&
                                  _viewModel.state.loggedInUser != null) {
                                await _handleLoginSuccess();
                              }
                            } else if (mounted &&
                                _viewModel.state.errorMessage != null) {
                              _showSocialAuthNotice(
                                context,
                                title: 'Đăng nhập Google Account',
                                message: _viewModel.state.errorMessage!,
                              );
                            }
                          },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  label: 'Đăng nhập với Apple',
                  child: SocialAuthButton(
                    text: 'Apple',
                    iconAsset: 'assets/icons/ic_apple_dark.svg',
                    iconWidth: 20,
                    iconHeight: 20,
                    height: 52,
                    onPressed: isLoading
                        ? () {}
                        : () async {
                            final ok =
                                await _viewModel.signInWithSocial('apple');
                            if (ok) {
                              if (!_viewModel.state.isAwaitingOAuth &&
                                  _viewModel.state.loggedInUser != null) {
                                await _handleLoginSuccess();
                              }
                            } else if (mounted &&
                                _viewModel.state.errorMessage != null) {
                              _showSocialAuthNotice(
                                context,
                                title: 'Đăng nhập Apple ID',
                                message: _viewModel.state.errorMessage!,
                              );
                            }
                          },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRememberAndForgot(bool rememberMe) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        InkWell(
          onTap: () => _viewModel.toggleRememberMe(!rememberMe),
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: rememberMe
                        ? AppColors.iceAccentCream
                        : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: rememberMe
                          ? AppColors.primary
                          : AppColors.checkboxBorder,
                      width: 1.5,
                    ),
                  ),
                  child: rememberMe
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: AppColors.primary,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'Ghi nhớ đăng nhập',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: _openForgotPasswordFlow,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            minimumSize: const Size(88, 48),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          ),
          child: const Text(
            'Quên mật khẩu?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryActionColumn(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : () async {
                    final ok = await _viewModel.signInWithEmailOrId();
                    if (ok) await _handleLoginSuccess();
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12),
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
                          'Đăng Nhập Ngay',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                        'assets/icons/ic_arrow_right.svg',
                        width: 14,
                        height: 14,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        PulsingBiometricButton(
          isLoading: isLoading,
          onTap: () async {
            final ok = await _viewModel.signInWithBiometrics();
            if (ok) await _handleLoginSuccess();
          },
        ),
      ],
    );
  }

  Widget _buildSignUpRedirect() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chưa có tài khoản Sổ Tay Y Tế?',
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
            onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
            icon: const Icon(
              Icons.person_add_alt_1_outlined,
              size: 22,
              color: AppColors.primary,
            ),
            label: const Text(
              'Đăng ký ngay',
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

  Widget _buildSecurityFootnote() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: SvgPicture.asset(
            'assets/icons/ic_shield_check.svg',
            width: 16,
            height: 18,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'Mã hóa AES-256 đầu cuối • Chuẩn bảo mật HIPAA / GDPR',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  void _openForgotPasswordFlow() {
    ForgotPasswordBottomSheet.show(
      context: context,
      viewModel: _viewModel,
      initialIdentifier: _viewModel.identifierController.text.trim(),
      onPasswordResetSuccess: (recoveredId) {
        if (!mounted) return;
        _viewModel.identifierController.text = recoveredId;
        _viewModel.passwordController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Đã xác minh danh tính và cập nhật mật khẩu mới thành công! Vui lòng đăng nhập.',
              style: TextStyle(fontSize: 16),
            ),
            backgroundColor: AppColors.success,
          ),
        );
      },
    );
  }

  void _showSocialAuthNotice(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: const Color(0x1A1E293B),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const PastelIconBadge(
              icon: Icons.info_outline_rounded,
              iconColor: AppColors.primary,
              backgroundColor: AppColors.iceAccentCream,
              size: 44,
              iconSize: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.iceTextNavy,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.iceBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Gợi ý: Bạn có thể sử dụng "Đăng nhập với Số Điện Thoại / OTP" hoặc tạo tài khoản Email để đồng bộ dữ liệu ngay lập tức.',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextNavy,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, AppRoutes.register);
                },
                child: const Text(
                  'Đăng Ký Tài Khoản',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceLight,
                  foregroundColor: AppColors.iceTextNavy,
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(
                    color: AppColors.checkboxBorder,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Đóng lại',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
