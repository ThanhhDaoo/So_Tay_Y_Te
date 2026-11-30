import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/safe_avatar_image.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../../emergency_card/view/widgets/ice_bottom_nav_bar.dart';
import '../../main_shell/view/main_shell_screen.dart';
import '../viewmodel/profile_viewmodel.dart';
import 'personal_health_profile_screen.dart';
import 'widgets/profile_header.dart';

/// Tab "Thêm" phong cách Modern Healthcare UI (mềm mại, kiểu Apple Health):
/// - Card trắng không viền cứng, tách lớp tự nhiên trên nền ấm #F6F6F4 với đổ bóng siêu mịn
/// - Thẻ Hồ sơ cá nhân & Thẻ Cấp Cứu nổi bật toàn chiều ngang
/// - 4 tính năng ngang tầm xếp lưới 2 cột rộng rãi với icon nền Pastel 48px
/// - Nút Đăng xuất kiểu Outlined giữ viền 1.5px rõ nét.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.showBottomNav = true,
  });

  final bool showBottomNav;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _onSelectBottomTab(int index) {
    if (index == 3) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MainShellScreen(initialIndex: index),
      ),
    );
  }

  void _openPersonalHealthProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PersonalHealthProfileScreen(viewModel: _viewModel),
      ),
    );
  }

  Future<void> _confirmAndLogout() async {
    final confirmed = await SeniorConfirmDialog.show(
      context,
      title: 'Đăng xuất khỏi thiết bị?',
      message:
          'Bạn có chắc chắn muốn đăng xuất không? Dữ liệu bệnh án trên máy vẫn được giữ nguyên an toàn.',
      cancelLabel: 'Không, ở lại',
      confirmLabel: 'Có, đăng xuất',
      confirmColor: AppColors.error,
      icon: Icons.logout_rounded,
      confirmIcon: Icons.logout_rounded,
    );
    if (confirmed && mounted) {
      if (sl.isRegistered<AuthRepository>()) {
        await sl<AuthRepository>().logout();
      }
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.login,
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      extendBody: true,
      bottomNavigationBar: widget.showBottomNav
          ? IceBottomNavBar(
              selectedIndex: 3,
              onSelectTab: _onSelectBottomTab,
            )
          : null,
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final state = _viewModel.state;
          final activeProfile = state.activeProfile;
          final isPrimary = activeProfile.id == 'primary';

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: ProfileHeader(
                  activeMemberName: activeProfile.fullName,
                  activeAvatarAsset: activeProfile.heroImageAsset,
                  isViewingFamilyMember: !isPrimary,
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppLayoutTokens.screenPadding,
                  20,
                  AppLayoutTokens.screenPadding,
                  120 + bottomPadding,
                ),
                sliver: SliverList.list(
                  children: [
                    // 1. Thẻ tóm tắt Hồ sơ của tôi (Full-width, không viền cứng)
                    _MyProfileSummaryCard(
                      fullName: activeProfile.fullName,
                      avatarAsset: activeProfile.heroImageAsset,
                      bloodType: activeProfile.bloodType,
                      familyCount: state.familyMembers.length,
                      isPrimary: isPrimary,
                      onTap: _openPersonalHealthProfile,
                    ),
                    const SizedBox(height: 16),

                    // 2. Thẻ Cấp Cứu Khẩn Cấp nổi bật (Full-width, điểm nhấn Pastel đỏ dịu)
                    _EmergencyFeaturedCard(
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.emergencyCard,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 3. Lưới 2 cột cho 4 chức năng ngang tầm
                    const Text(
                      'Tiện ích sổ tay y tế',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),

                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _GridFeatureTile(
                              title: 'Lịch Sử Khám',
                              subtitle: 'Đợt khám & đơn thuốc cũ',
                              icon: Icons.menu_book_rounded,
                              iconColor: AppColors.primary,
                              pastelBg: AppColors.iceAccentCream,
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.timeline,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _GridFeatureTile(
                              title: 'Giấy Tờ Y Tế',
                              subtitle: 'Xét nghiệm & ảnh toa thuốc',
                              icon: Icons.folder_shared_rounded,
                              iconColor: AppColors.reportTeal,
                              pastelBg: AppColors.reportTealSoft,
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.documents,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _GridFeatureTile(
                              title: 'Báo Cáo Bác Sĩ',
                              subtitle: 'Biểu đồ & file sức khỏe',
                              icon: Icons.monitor_heart_outlined,
                              iconColor: AppColors.warning,
                              pastelBg: AppColors.iceAllergyBg,
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.vitalReports,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _GridFeatureTile(
                              title: 'Cài Đặt & Khóa',
                              subtitle: 'Mã PIN, sao lưu & gói Pro',
                              icon: Icons.settings_outlined,
                              iconColor: AppColors.primary,
                              pastelBg: AppColors.iceAccentCream,
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.securitySettings,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 4. Nút Đăng xuất (Outlined button giữ viền 1.5px rõ nét)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _confirmAndLogout,
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 22,
                          color: AppColors.error,
                        ),
                        label: const Text(
                          'Đăng xuất tài khoản',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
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
            ],
          );
        },
      ),
    );
  }
}

class _MyProfileSummaryCard extends StatelessWidget {
  const _MyProfileSummaryCard({
    required this.fullName,
    required this.avatarAsset,
    required this.bloodType,
    required this.familyCount,
    required this.isPrimary,
    required this.onTap,
  });

  final String fullName;
  final String avatarAsset;
  final String bloodType;
  final int familyCount;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final safeBlood = bloodType.trim().isNotEmpty && bloodType != 'Chưa rõ'
        ? 'Nhóm máu $bloodType'
        : 'Chạm để xem & sửa thông tin';

    return CleanCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.iceAccentCream,
            ),
            child: ClipOval(
              child: buildSafeAvatarImage(
                imageSource: avatarAsset,
                fallbackAsset: 'assets/images/img_profile_avatar.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPrimary ? 'Hồ sơ của tôi' : 'Đang xem hồ sơ người thân',
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  fullName,
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  familyCount > 1
                      ? '$safeBlood • $familyCount hồ sơ gia đình'
                      : safeBlood,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const PastelIconBadge(
            icon: Icons.arrow_forward_rounded,
            iconColor: AppColors.primary,
            backgroundColor: AppColors.iceAccentCream,
            size: 44,
            iconSize: 22,
            isCircle: true,
          ),
        ],
      ),
    );
  }
}

class _EmergencyFeaturedCard extends StatelessWidget {
  const _EmergencyFeaturedCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const PastelIconBadge(
            icon: Icons.medical_information_outlined,
            iconColor: AppColors.iceDangerText,
            backgroundColor: AppColors.iceDangerBg,
            size: 48,
            iconSize: 26,
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thẻ Cấp Cứu Khẩn Cấp',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceDangerText,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Nhóm máu, dị ứng & gọi nhanh người thân',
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
          const SizedBox(width: 8),
          const PastelIconBadge(
            icon: Icons.arrow_forward_rounded,
            iconColor: AppColors.iceDangerText,
            backgroundColor: AppColors.iceDangerBg,
            size: 44,
            iconSize: 22,
            isCircle: true,
          ),
        ],
      ),
    );
  }
}

class _GridFeatureTile extends StatelessWidget {
  const _GridFeatureTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.pastelBg,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color pastelBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          PastelIconBadge(
            icon: icon,
            iconColor: iconColor,
            backgroundColor: pastelBg,
            size: 48,
            iconSize: 24,
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.iceTextSlate,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
