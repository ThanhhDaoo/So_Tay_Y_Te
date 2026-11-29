import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/input_validators.dart';
import '../../../../../domain/repositories/auth_repository.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';
import '../../viewmodel/login_viewmodel.dart';

enum _RecoveryStep { enterIdentifier, verifyOtp, emailLinkSent, setNewPassword }

class ForgotPasswordBottomSheet extends StatefulWidget {
  final LoginViewModel viewModel;
  final String? initialIdentifier;
  final void Function(String recoveredIdentifier) onPasswordResetSuccess;

  const ForgotPasswordBottomSheet({
    super.key,
    required this.viewModel,
    this.initialIdentifier,
    required this.onPasswordResetSuccess,
  });

  static Future<void> show({
    required BuildContext context,
    required LoginViewModel viewModel,
    String? initialIdentifier,
    required void Function(String recoveredIdentifier) onPasswordResetSuccess,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ForgotPasswordBottomSheet(
        viewModel: viewModel,
        initialIdentifier: initialIdentifier,
        onPasswordResetSuccess: onPasswordResetSuccess,
      ),
    );
  }

  @override
  State<ForgotPasswordBottomSheet> createState() =>
      _ForgotPasswordBottomSheetState();
}

class _ForgotPasswordBottomSheetState extends State<ForgotPasswordBottomSheet> {
  late final TextEditingController _identifierController;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  _RecoveryStep _step = _RecoveryStep.enterIdentifier;
  PasswordRecoveryChallenge? _challenge;
  String _verifiedOtpCode = '';
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _errorMessage;

  Timer? _resendTimer;
  int _secondsRemaining = 60;

  @override
  void initState() {
    super.initState();
    _identifierController = TextEditingController(
      text: widget.initialIdentifier ?? '',
    );
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  void _fillOtpDigits(String digits) {
    final clean = digits.replaceAll(RegExp(r'\D'), '');
    for (int i = 0; i < 6; i++) {
      _otpControllers[i].text = i < clean.length ? clean[i] : '';
    }
    setState(() => _errorMessage = null);
    if (clean.length >= 6) {
      _otpFocusNodes[5].requestFocus();
    }
  }

  Future<void> _handleSendChallenge() async {
    final id = _identifierController.text.trim();
    final err = InputValidators.validateLoginIdentifier(id);
    if (err != null) {
      setState(() => _errorMessage = err);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final challenge =
          await widget.viewModel.sendPasswordRecoveryChallenge(id);
      if (!mounted) return;
      for (final c in _otpControllers) {
        c.clear();
      }

      if (challenge.isEmailLinkSent) {
        setState(() {
          _challenge = challenge;
          _step = _RecoveryStep.emailLinkSent;
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _challenge = challenge;
        _step = _RecoveryStep.verifyOtp;
        _isLoading = false;
      });
      _startCountdown();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_otpFocusNodes.isNotEmpty && mounted) {
          _otpFocusNodes[0].requestFocus();
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _handleProceedToNewPassword() {
    final code = _otpControllers.map((c) => c.text).join().trim();
    if (code.length < 6) {
      setState(
        () =>
            _errorMessage = 'Vui lòng nhập đủ 6 chữ số mã xác minh danh tính.',
      );
      return;
    }

    final expectedPreview = _challenge?.sandboxOtpPreview;
    if (expectedPreview != null && code != expectedPreview) {
      setState(
        () => _errorMessage =
            'Mã xác minh danh tính không chính xác. Vui lòng kiểm tra lại.',
      );
      return;
    }

    setState(() {
      _verifiedOtpCode = code;
      _errorMessage = null;
      _step = _RecoveryStep.setNewPassword;
    });
  }

  Future<void> _handleSubmitNewPassword() async {
    final passErr =
        InputValidators.validatePassword(_newPasswordController.text);
    if (passErr != null) {
      setState(() => _errorMessage = passErr);
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(
        () => _errorMessage =
            'Mật khẩu xác nhận không khớp. Vui lòng kiểm tra lại.',
      );
      return;
    }

    final challenge = _challenge;
    if (challenge == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final ok = await widget.viewModel.verifyRecoveryAndResetPassword(
      identifier: _identifierController.text.trim(),
      verificationId: challenge.verificationId,
      otpCode: _verifiedOtpCode,
      newPassword: _newPasswordController.text,
    );

    if (!mounted) return;

    if (ok) {
      final recoveredId = _identifierController.text.trim();
      Navigator.pop(context);
      widget.onPasswordResetSuccess(recoveredId);
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = widget.viewModel.state.errorMessage ??
            'Không thể đặt lại mật khẩu. Vui lòng thử lại.';
      });
    }
  }

  InputDecoration _inputDeco({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 16, color: AppColors.iceTextSlate),
      prefixIcon: Icon(prefixIcon, size: 22, color: AppColors.primary),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.surfaceLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.checkboxBorder,
          width: 1.5,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.checkboxBorder,
          width: 1.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        16,
        AppLayoutTokens.screenPadding,
        bottomInset + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(
          top: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 16),
            if (_step == _RecoveryStep.enterIdentifier) _buildIdentifierStep(),
            if (_step == _RecoveryStep.verifyOtp) _buildOtpStep(),
            if (_step == _RecoveryStep.emailLinkSent) _buildEmailLinkSentStep(),
            if (_step == _RecoveryStep.setNewPassword) _buildNewPasswordStep(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    String title = 'Khôi Phục Mật Khẩu';
    String subtitle = 'Bước 1/3 • Định danh chủ hồ sơ y tế';
    if (_step == _RecoveryStep.verifyOtp) {
      title = 'Xác Minh Danh Tính';
      subtitle =
          'Bước 2/3 • Nhập mã OTP gửi tới ${_challenge?.maskedContact ?? ''}';
    } else if (_step == _RecoveryStep.setNewPassword) {
      title = 'Thiết Lập Mật Khẩu Mới';
      subtitle = 'Bước 3/3 • Mã hóa bảo mật SHA-256';
    } else if (_step == _RecoveryStep.emailLinkSent) {
      title = 'Kiểm Tra Hộp Thư Email';
      subtitle = 'Đã gửi liên kết đặt lại mật khẩu bảo mật';
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.iceTextSlate,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, size: 20),
          label: const Text(
            'Đóng',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surfaceLight,
            foregroundColor: AppColors.iceTextNavy,
            minimumSize: const Size(92, 48),
            side: const BorderSide(
              color: AppColors.checkboxBorder,
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIdentifierStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nhập Số điện thoại, Email hoặc Mã hồ sơ đã đăng ký để nhận mã xác minh danh tính chính chủ.',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            color: AppColors.iceTextSlate,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Số điện thoại, Email hoặc Mã hồ sơ',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _identifierController,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
          decoration: _inputDeco(
            hint: 'VD: 0912345678 hoặc STYT-XXXXXX',
            prefixIcon: Icons.badge_outlined,
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 12),
          _buildErrorBanner(_errorMessage!),
        ],
        const SizedBox(height: 24),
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
            onPressed: _isLoading ? null : _handleSendChallenge,
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Gửi Mã Xác Minh Danh Tính',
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
    );
  }

  Widget _buildOtpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Text(
              'Mã bảo mật đã gửi tới: ${_challenge?.maskedContact ?? ''}',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _step = _RecoveryStep.enterIdentifier;
                  _errorMessage = null;
                });
              },
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text(
                'Đổi tài khoản',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.primary,
                minimumSize: const Size(120, 44),
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: List.generate(6, (index) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < 5 ? 8 : 0),
                child: SizedBox(
                  height: 56,
                  child: TextField(
                    controller: _otpControllers[index],
                    focusNode: _otpFocusNodes[index],
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    textAlign: TextAlign.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.iceTextNavy,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: AppColors.surfaceLight,
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.checkboxBorder,
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.checkboxBorder,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      if (value.length > 1) {
                        _fillOtpDigits(value);
                        return;
                      }
                      if (value.isNotEmpty && index < 5) {
                        _otpFocusNodes[index + 1].requestFocus();
                      } else if (value.isEmpty && index > 0) {
                        _otpFocusNodes[index - 1].requestFocus();
                      }
                      if (index == 5 && value.isNotEmpty) {
                        _handleProceedToNewPassword();
                      }
                    },
                  ),
                ),
              ),
            );
          }),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 12),
          _buildErrorBanner(_errorMessage!),
        ],
        const SizedBox(height: 16),
        if (_secondsRemaining > 0)
          Text(
            'Gửi lại mã sau (${_secondsRemaining}s)',
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          )
        else
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _handleSendChallenge,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text(
                'Gửi lại mã OTP mới',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
        const SizedBox(height: 16),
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
            onPressed: _isLoading ? null : _handleProceedToNewPassword,
            child: const Text(
              'Xác Minh Danh Tính',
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
    );
  }

  Widget _buildEmailLinkSentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.mark_email_read_rounded,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hệ thống đã gửi liên kết khôi phục mật khẩu chính chủ tới hộp thư ${_challenge?.maskedContact ?? ''}.\n\nVui lòng mở Email (kiểm tra cả mục Quảng cáo/Spam) và nhấn vào liên kết để tạo mật khẩu mới.',
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextNavy,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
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
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Đã Hiểu, Quay Lại Đăng Nhập',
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
    );
  }

  Widget _buildNewPasswordStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mật khẩu mới (tối thiểu 6 ký tự)',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _newPasswordController,
          obscureText: _obscureNew,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
          decoration: _inputDeco(
            hint: 'Nhập mật khẩu mới',
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: TextButton.icon(
              onPressed: () => setState(() => _obscureNew = !_obscureNew),
              icon: Icon(
                _obscureNew
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
              ),
              label: Text(
                _obscureNew ? 'Hiện' : 'Ẩn',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Nhập lại mật khẩu mới',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirm,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
          decoration: _inputDeco(
            hint: 'Nhập lại mật khẩu mới',
            prefixIcon: Icons.verified_outlined,
            suffixIcon: TextButton.icon(
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
              icon: Icon(
                _obscureConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
              ),
              label: Text(
                _obscureConfirm ? 'Hiện' : 'Ẩn',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 12),
          _buildErrorBanner(_errorMessage!),
        ],
        const SizedBox(height: 24),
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
            onPressed: _isLoading ? null : _handleSubmitNewPassword,
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Lưu Mật Khẩu Mới',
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
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.iceDangerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              textAlign: TextAlign.left,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
