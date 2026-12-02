import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/security/biometric_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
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
          elevation: 6,
          shadowColor: const Color(0x1A1E293B),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Mở Khóa Bằng Mật Khẩu Hồ Sơ',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
              height: 1.35,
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
                    fontSize: 15,
                    color: AppColors.iceTextSlate,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: pwdCtrl,
                  obscureText: true,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextNavy,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu tài khoản',
                    labelStyle: const TextStyle(fontSize: 15),
                    errorText: dialogErr,
                    errorStyle: const TextStyle(fontSize: 13.5),
                    filled: true,
                    fillColor: AppColors.iceBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.divider,
                        width: 1,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.divider,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.heroBlueStart,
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
                    backgroundColor: AppColors.heroBlueStart,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.iceBackground,
                    foregroundColor: AppColors.iceTextNavy,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Đóng lại',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.tonalCoralBg,
                    foregroundColor: AppColors.error,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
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
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    PastelIconBadge(
                      icon: Icons.lock_rounded,
                      iconColor: AppColors.heroBlueStart,
                      backgroundColor: AppColors.tonalBlueBg,
                      size: 48,
                      iconSize: 24,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sổ Tay Y Tế',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.iceTextNavy,
                              height: 1.3,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Hồ sơ sức khỏe đang được khóa bảo vệ',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 14.5,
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
                const SizedBox(height: 20),

                // PIN Indicators (6 ô Soft Tonal đồng bộ)
                CleanCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Nhập mã PIN 6 chữ số để mở khóa',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextSlate,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(6, (index) {
                            final isFilled = index < _pin.length;
                            final isCurrent = index == _pin.length;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              width: 42,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isFilled
                                    ? AppColors.tonalBlueBg
                                    : AppColors.iceBackground,
                                borderRadius: BorderRadius.circular(14),
                                border: isCurrent
                                    ? Border.all(
                                        color: AppColors.heroBlueStart,
                                        width: 1.5,
                                      )
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: isFilled ? 12 : 8,
                                height: isFilled ? 12 : 8,
                                decoration: BoxDecoration(
                                  color: isFilled
                                      ? AppColors.heroBlueStart
                                      : AppColors.divider,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tonalCoralBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Numeric Keypad
                Opacity(
                  opacity: _lockoutRemainingSeconds > 0 ? 0.45 : 1.0,
                  child: _buildKeypad(),
                ),

                const SizedBox(height: 20),

                // Emergency ICE Card Shortcut (Soft Coral Tonal)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.emergencyCard,
                        arguments: true,
                      );
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.tonalCoralBg,
                      foregroundColor: AppColors.error,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(
                      Icons.emergency_rounded,
                      color: AppColors.error,
                      size: 20,
                    ),
                    label: const Text(
                      'Mở Thẻ Cấp Cứu Khẩn Cấp (ICE)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Fallback Password / Logout Shortcut (Soft Blue Tonal)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: TextButton.icon(
                    onPressed: _showPasswordUnlockDialog,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.tonalBlueBg,
                      foregroundColor: AppColors.heroBlueStart,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(
                      Icons.password_rounded,
                      size: 19,
                      color: AppColors.heroBlueStart,
                    ),
                    label: Text(
                      _hasPinConfigured
                          ? 'Quên mã PIN? Mở bằng mật khẩu'
                          : 'Mở khóa bằng mật khẩu tài khoản / Đăng xuất',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.heroBlueStart,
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
                color: AppColors.heroBlueStart,
                backgroundColor: AppColors.tonalBlueBg,
                onTap: _attemptBiometricAuth,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: _buildKeypadButton('0')),
            const SizedBox(width: 10),
            Expanded(
              child: _buildActionButton(
                icon: Icons.backspace_outlined,
                label: 'Xóa',
                color: AppColors.iceTextNavy,
                backgroundColor: AppColors.surfaceLight,
                onTap: _onDelete,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKeypadButton(String text) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          splashColor: AppColors.tonalBlueBg,
          onTap: _lockoutRemainingSeconds > 0 ? null : () => _onKeyPress(text),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.iceTextNavy,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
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
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 2),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
