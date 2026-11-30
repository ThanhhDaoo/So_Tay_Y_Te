import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../../emergency_card/view/widgets/ice_bottom_nav_bar.dart';
import '../../main_shell/view/main_shell_screen.dart';
import '../viewmodel/security_settings_state.dart';
import '../viewmodel/security_settings_viewmodel.dart';
import 'widgets/app_lock_biometrics_card.dart';
import 'widgets/backup_restore_card.dart';
import 'widgets/change_pin_modal.dart';
import 'widgets/cloud_sync_card.dart';
import 'widgets/danger_zone_wipe_card.dart';
import 'widgets/encryption_privacy_card.dart';
import 'widgets/master_shield_security_card.dart';
import 'widgets/security_settings_header.dart';

class SecuritySettingsScreen extends StatefulWidget {
  final bool showBottomNav;
  final ValueChanged<int>? onSelectMainTab;

  const SecuritySettingsScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectMainTab,
  });

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  late final SecuritySettingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SecuritySettingsViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _listenForFeedback(BuildContext context, SecuritySettingsState state) {
    if (state.feedbackMessage != null) {
      final msg = state.feedbackMessage!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              msg,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            duration: const Duration(seconds: 3),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        _viewModel.clearFeedbackMessage();
      });
    }
  }

  void _onBottomNavSelect(int index) {
    if (index == 4) return;
    if (widget.onSelectMainTab != null) {
      widget.onSelectMainTab!(index);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => MainShellScreen(initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;
        _listenForFeedback(context, state);

        return Scaffold(
          backgroundColor: AppColors.iceBackground,
          appBar: SecuritySettingsHeader(
            onProfileTap: () {},
          ),
          body: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              left: AppLayoutTokens.screenPadding,
              right: AppLayoutTokens.screenPadding,
              top: 16,
              bottom: widget.showBottomNav ? 112 : 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Tổng quan bảo vệ phần cứng
                MasterShieldSecurityCard(state: state),
                const SizedBox(height: AppLayoutTokens.sectionGap),

                // 2. Khóa Ứng Dụng & Sinh Trắc Học
                AppLockBiometricsCard(
                  state: state,
                  onToggleBiometrics: _viewModel.toggleBiometricLock,
                  onLockNow: () {
                    if (AppRoutes.isAppLockShowing) return;
                    AppRoutes.isAppLockShowing = true;
                    Navigator.of(context).pushNamed(
                      AppRoutes.appLock,
                      arguments: () {
                        AppRoutes.isAppLockShowing = false;
                      },
                    );
                  },
                  onChangePin: () {
                    ChangePinModal.show(
                      context,
                      onVerifyCurrentPin: state.hasPinCode
                          ? (oldPin) => _viewModel.verifyPin(oldPin)
                          : null,
                      onPinCreated: (pin) => _viewModel.saveNewPin(pin),
                      onSuccess: () {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Mã PIN 6 chữ số đã được cập nhật và mã hóa thành công!',
                              style: TextStyle(fontSize: 16),
                            ),
                            backgroundColor: AppColors.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    );
                  },
                  onSelectTimeout: _viewModel.setAutoLockTimeout,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),

                // 3. Mã Hóa & Quyền Riêng Tư
                EncryptionPrivacyCard(
                  state: state,
                  onCopyUuid: _viewModel.copyGuestUuid,
                  onTogglePrivacyScreen: _viewModel.togglePrivacyScreen,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),

                // 4. Đồng Bộ Đám Mây Supabase
                CloudSyncCard(
                  state: state,
                  onSyncNow: _viewModel.syncCloudNow,
                  onToggleAutoSync: _viewModel.toggleAutoCloudSync,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),

                // 5. Sao Lưu & Khôi Phục Dữ Liệu
                BackupRestoreCard(
                  state: state,
                  onExportBackup: _viewModel.exportBackup,
                  onRestoreBackup: _viewModel.restoreBackup,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),

                // 6. Gói dịch vụ Sổ Tay Y Tế nâng cao
                CleanCard(
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.paywall),
                  padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      PastelIconBadge(
                        icon: Icons.workspace_premium_outlined,
                        iconColor: AppColors.primary,
                        backgroundColor: AppColors.iceAccentCream,
                        size: 48,
                        iconSize: 24,
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gói Sổ Tay Y Tế Nâng Cao',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextNavy,
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Xem quyền lợi đồng bộ đám mây và lưu nhiều hồ sơ',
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
                      SizedBox(width: 8),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 22,
                            color: AppColors.primary,
                          ),
                          Text(
                            'Mở',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // 7. Phiên đăng nhập & Vùng Thao Tác Nguy Hiểm
                CleanCard(
                  padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PastelIconBadge(
                            icon: Icons.devices_rounded,
                            iconColor: AppColors.primary,
                            backgroundColor: AppColors.iceAccentCream,
                            size: 44,
                            iconSize: 22,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Phiên đăng nhập hiện tại',
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.iceTextNavy,
                                    height: 1.4,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Khi đăng xuất, dữ liệu bệnh án trên máy vẫn được giữ an toàn.',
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
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () => _showLogoutConfirmDialog(context),
                          icon: const Icon(
                            Icons.logout_rounded,
                            size: 22,
                            color: AppColors.error,
                          ),
                          label: const Text(
                            'Đăng xuất khỏi thiết bị',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                              height: 1.4,
                            ),
                          ),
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
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppLayoutTokens.cardGap),
                DangerZoneWipeCard(
                  state: state,
                  onWipeData: () async {
                    await _viewModel.wipeAllLocalData();
                    if (context.mounted && sl.isRegistered<AuthRepository>()) {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.login,
                        (route) => false,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          bottomNavigationBar: widget.showBottomNav
              ? IceBottomNavBar(
                  selectedIndex: 4,
                  onSelectTab: _onBottomNavSelect,
                )
              : null,
        );
      },
    );
  }

  Future<void> _showLogoutConfirmDialog(BuildContext context) async {
    final confirmed = await SeniorConfirmDialog.show(
      context,
      title: 'Đăng xuất tài khoản?',
      message:
          'Bạn có chắc chắn muốn đăng xuất không? Lần sau mở ứng dụng bạn sẽ cần nhập lại mật khẩu hoặc Face ID.',
      cancelLabel: 'Không, ở lại',
      confirmLabel: 'Có, đăng xuất',
      confirmColor: AppColors.error,
      icon: Icons.logout_rounded,
      confirmIcon: Icons.logout_rounded,
    );
    if (confirmed && context.mounted) {
      if (sl.isRegistered<AuthRepository>()) {
        await sl<AuthRepository>().logout();
      }
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.login,
          (route) => false,
        );
      }
    }
  }
}
