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

/// Tab "Thêm" được tinh giản còn 1 màn hình rõ ràng, thân thiện với người lớn tuổi
/// và người không rành công nghệ:
/// - Trên cùng: 1 thẻ tóm tắt "Hồ sơ của tôi" (bấm vào để xem/sửa chỉ số & người thân)
/// - Bên dưới: 5 mục chức năng bằng tiếng Việt thuần, không lặp, không thuật ngữ khó hiểu.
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
                  16,
                  AppLayoutTokens.screenPadding,
                  120 + bottomPadding,
                ),
                sliver: SliverList.list(
                  children: [
                    // 1. Thẻ tóm tắt Hồ sơ của tôi (chạm để mở chi tiết)
                    _MyProfileSummaryCard(
                      fullName: activeProfile.fullName,
                      avatarAsset: activeProfile.heroImageAsset,
                      bloodType: activeProfile.bloodType,
                      familyCount: state.familyMembers.length,
                      isPrimary: isPrimary,
                      onTap: _openPersonalHealthProfile,
                    ),
                    const SizedBox(height: 24),

                    // 2. Danh mục 5 tính năng chính bằng tiếng Việt thuần
                    const Text(
                      'Bạn muốn mở mục nào?',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _SimpleDirectoryCard(
                      title: 'Thẻ Cấp Cứu Khẩn Cấp',
                      subtitle: 'Nhóm máu, dị ứng & gọi nhanh người thân',
                      icon: Icons.medical_information_outlined,
                      accentColor: AppColors.iceDangerText,
                      accentBg: AppColors.iceDangerBg,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.emergencyCard,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _SimpleDirectoryCard(
                      title: 'Lịch Sử Khám Bệnh',
                      subtitle: 'Xem lại các đợt khám và đơn thuốc trước đây',
                      icon: Icons.menu_book_rounded,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.timeline,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _SimpleDirectoryCard(
                      title: 'Giấy Tờ & Ảnh Toa Thuốc',
                      subtitle: 'Lưu phiếu xét nghiệm, X-Quang & chụp toa thuốc',
                      icon: Icons.folder_shared_rounded,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.documents,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _SimpleDirectoryCard(
                      title: 'Báo Cáo Gửi Bác Sĩ',
                      subtitle: 'Xem biểu đồ huyết áp và tải file báo cáo',
                      icon: Icons.monitor_heart_outlined,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.vitalReports,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _SimpleDirectoryCard(
                      title: 'Cài Đặt & Bảo Mật Máy',
                      subtitle: 'Khóa mã PIN, sao lưu dữ liệu và tài khoản',
                      icon: Icons.settings_outlined,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.securitySettings,
                      ),
                    ),
                    const SizedBox(height: 24),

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
      padding: const EdgeInsets.all(16),
      borderColor: AppColors.primary,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.iceAccentCream,
              border: Border.all(color: AppColors.primary, width: 1.5),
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
                    fontSize: 14,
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
                    fontSize: 20,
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
          const Column(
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
    );
  }
}

class _SimpleDirectoryCard extends StatelessWidget {
  const _SimpleDirectoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.accentColor = AppColors.primary,
    this.accentBg = AppColors.iceAccentCream,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color accentColor;
  final Color accentBg;

  @override
  Widget build(BuildContext context) {
    final isDanger = accentColor == AppColors.iceDangerText;

    return CleanCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderColor: isDanger ? AppColors.iceDangerText : AppColors.checkboxBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accentBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDanger
                    ? AppColors.iceDangerText
                    : AppColors.iceBorderCream,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 26, color: accentColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDanger
                        ? AppColors.iceDangerText
                        : AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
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
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_forward_rounded,
                size: 22,
                color: accentColor,
              ),
              Text(
                'Mở',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
