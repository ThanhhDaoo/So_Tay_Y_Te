import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/security/biometric_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../routes/app_routes.dart';
import '../viewmodel/security_settings_viewmodel.dart';

class AppLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;
  final SecuritySettingsViewModel? viewModel;

  const AppLockScreen({
    super.key,
    required this.onUnlocked,
    this.viewModel,
  });

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  late final SecuritySettingsViewModel _viewModel;
  String _pin = '';
  String? _errorMessage;
  bool _isAuthenticating = false;
  bool _hasPinConfigured = true;
  int _lockoutRemainingSeconds = 0;
  Timer? _lockoutTimer;

  @override
  void initState() {
    super.initState();
    AppRoutes.isAppLockShowing = true;
    _viewModel = widget.viewModel ?? SecuritySettingsViewModel();
    _syncLockState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attemptBiometricAuth();
    });
  }

  Future<void> _syncLockState() async {
    final hasPin = await _viewModel.hasConfiguredPin();
    final rem = await _viewModel.getPinLockoutRemainingSeconds();
    if (!mounted) return;
    setState(() {
      _hasPinConfigured = hasPin;
      _lockoutRemainingSeconds = rem;
      if (rem > 0) {
        _errorMessage = 'Nhập sai quá số lần quy định. Tạm khóa sau ${rem}s.';
      }
    });
    if (rem > 0) {
      _startLockoutCountdown();
    }
  }

  void _startLockoutCountdown() {
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      final rem = await _viewModel.getPinLockoutRemainingSeconds();
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _lockoutRemainingSeconds = rem;
        if (rem > 0) {
          _errorMessage = 'Nhập sai quá số lần quy định. Tạm khóa sau ${rem}s.';
        } else {
          _errorMessage = null;
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    AppRoutes.isAppLockShowing = false;
    super.dispose();
  }

  Future<void> _attemptBiometricAuth() async {
    if (_isAuthenticating) return;
    setState(() => _isAuthenticating = true);

    try {
      final biometricService = sl.isRegistered<BiometricService>()
          ? sl<BiometricService>()
          : BiometricServiceImpl();

      final isAvailable = await biometricService.isBiometricAvailable();
      if (isAvailable) {
        final success = await biometricService.authenticate(
          localizedReason: 'Xác thực Face ID để mở khóa Sổ Tay Y Tế',
        );
        if (success && mounted) {
          AppRoutes.isAppLockShowing = false;
          widget.onUnlocked();
          return;
        }
      }
    } catch (_) {} finally {
      if (mounted) {
        setState(() => _isAuthenticating = false);
      }
    }
  }

  Future<void> _onKeyPress(String key) async {
    if (_lockoutRemainingSeconds > 0) return;

    if (!_hasPinConfigured) {
      setState(() {
        _errorMessage =
            'Bạn chưa thiết lập mã PIN 6 số. Vui lòng quét Face ID hoặc mở khóa bằng mật khẩu tài khoản bên dưới.';
      });
      return;
    }

    if (_pin.length < 6) {
      setState(() {
        _pin += key;
        _errorMessage = null;
      });

      if (_pin.length == 6) {
        final entered = _pin;
        final isValid = await _viewModel.verifyPin(entered);
        if (!mounted) return;

        if (isValid) {
          HapticFeedback.lightImpact();
          AppRoutes.isAppLockShowing = false;
          widget.onUnlocked();
        } else {
          HapticFeedback.heavyImpact();
          final lockoutSec = await _viewModel.getPinLockoutRemainingSeconds();
          if (!mounted) return;
          setState(() {
            _pin = '';
            _lockoutRemainingSeconds = lockoutSec;
            _errorMessage = lockoutSec > 0
                ? 'Nhập sai quá 5 lần. Tạm khóa bàn phím trong ${lockoutSec}s!'
                : 'Mã PIN không chính xác. Vui lòng thử lại!';
          });
          if (lockoutSec > 0) {
            _startLockoutCountdown();
          }
        }
      }
    }
  }

  void _onDelete() {
    if (_lockoutRemainingSeconds > 0) return;
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _errorMessage = null;
      });
    }
  }

  void _showPasswordUnlockDialog() {
    final pwdCtrl = TextEditingController();
    String? dialogErr;
    bool submitting = false;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfaceLight,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
          ),
          title: const Text(
            'Mở Khóa Bằng Mật Khẩu Hồ Sơ',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nhập mật khẩu đăng nhập tài khoản hiện tại để mở khóa hoặc đăng xuất về màn hình chính.',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextSlate,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: pwdCtrl,
                  obscureText: true,
                  style: const TextStyle(
                    fontSize: 17,
                    color: AppColors.iceTextNavy,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu tài khoản',
                    labelStyle: const TextStyle(fontSize: 16),
                    errorText: dialogErr,
                    errorStyle: const TextStyle(fontSize: 14),
                    filled: true,
                    fillColor: AppColors.surfaceLight,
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
                        width: 1.5,
                      ),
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
                  onPressed: submitting
                      ? null
                      : () async {
                          setDialogState(() {
                            submitting = true;
                            dialogErr = null;
                          });
                          final ok = await _viewModel.unlockWithAccountPassword(
                            pwdCtrl.text,
                          );
                          if (!ctx.mounted) return;
                          if (ok) {
                            Navigator.pop(ctx);
                            AppRoutes.isAppLockShowing = false;
                            widget.onUnlocked();
                          } else {
                            setDialogState(() {
                              submitting = false;
                              dialogErr = 'Mật khẩu không chính xác.';
                            });
                          }
                        },
                  child: const Text(
                    'Mở khóa ngay',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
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
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Đóng lại',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.error,
                    minimumSize: const Size(double.infinity, 48),
                    side: const BorderSide(
                      color: AppColors.error,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    if (sl.isRegistered<AuthRepository>()) {
                      await sl<AuthRepository>().logout();
                    }
                    if (mounted) {
                      AppRoutes.isAppLockShowing = false;
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.login,
                        (route) => false,
                      );
                    }
                  },
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text(
                    'Đăng xuất tài khoản',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.iceBackground,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppLayoutTokens.screenPadding,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.lock_rounded,
                        color: AppColors.primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sổ Tay Y Tế',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: AppColors.iceTextNavy,
                              height: 1.4,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Hồ sơ sức khỏe đang được khóa bảo vệ',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: AppColors.iceTextSlate,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // PIN Indicators (6 dots)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.checkboxBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Nhập mã PIN 6 chữ số để mở khóa',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(6, (index) {
                          final isFilled = index < _pin.length;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: isFilled
                                  ? AppColors.primary
                                  : AppColors.surfaceLight,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isFilled
                                    ? AppColors.primary
                                    : AppColors.checkboxBorder,
                                width: 1.5,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.iceDangerBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.error, width: 1.5),
                    ),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Numeric Keypad
                Opacity(
                  opacity: _lockoutRemainingSeconds > 0 ? 0.45 : 1.0,
                  child: _buildKeypad(),
                ),

                const SizedBox(height: 24),

                // Emergency ICE Card Shortcut (Outlined, 52px)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.emergencyCard,
                        arguments: true,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surfaceLight,
                      foregroundColor: AppColors.error,
                      side: const BorderSide(
                        color: AppColors.error,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(
                      Icons.emergency_rounded,
                      color: AppColors.error,
                      size: 22,
                    ),
                    label: const Text(
                      'Mở Thẻ Cấp Cứu Khẩn Cấp (ICE)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Fallback Password / Logout Shortcut (Outlined, 52px)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: _showPasswordUnlockDialog,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surfaceLight,
                      foregroundColor: AppColors.iceTextNavy,
                      side: const BorderSide(
                        color: AppColors.checkboxBorder,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(
                      Icons.password_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    label: Text(
                      _hasPinConfigured
                          ? 'Quên mã PIN? Mở bằng mật khẩu'
                          : 'Mở khóa bằng mật khẩu tài khoản / Đăng xuất',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildKeypadButton('1')),
            const SizedBox(width: 12),
            Expanded(child: _buildKeypadButton('2')),
            const SizedBox(width: 12),
            Expanded(child: _buildKeypadButton('3')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildKeypadButton('4')),
            const SizedBox(width: 12),
            Expanded(child: _buildKeypadButton('5')),
            const SizedBox(width: 12),
            Expanded(child: _buildKeypadButton('6')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildKeypadButton('7')),
            const SizedBox(width: 12),
            Expanded(child: _buildKeypadButton('8')),
            const SizedBox(width: 12),
            Expanded(child: _buildKeypadButton('9')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.fingerprint_rounded,
                label: 'Face ID',
                color: AppColors.primary,
                onTap: _attemptBiometricAuth,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _buildKeypadButton('0')),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                icon: Icons.backspace_outlined,
                label: 'Xóa',
                color: AppColors.iceTextNavy,
                onTap: _onDelete,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKeypadButton(String text) {
    return Material(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _lockoutRemainingSeconds > 0 ? null : () => _onKeyPress(text),
        child: Container(
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
