import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/safe_avatar_image.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../../emergency_card/view/widgets/ice_bottom_nav_bar.dart';
import '../../main_shell/view/main_shell_screen.dart';
import '../viewmodel/profile_viewmodel.dart';
import 'widgets/add_family_member_sheet.dart';
import 'widgets/edit_personal_profile_sheet.dart';
import 'widgets/medical_history_sheet.dart';
import 'widgets/profile_allergy_warning_card.dart';
import 'widgets/profile_chronic_conditions_card.dart';
import 'widgets/profile_family_switcher.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_immunization_card.dart';
import 'widgets/profile_patient_hero_card.dart';
import 'widgets/profile_security_actions_bar.dart';
import 'widgets/profile_vault_pro_banner.dart';
import 'widgets/profile_vitals_bento_grid.dart';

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

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _onSelectBottomTab(int index) {
    if (index == 3) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MainShellScreen(initialIndex: index),
      ),
    );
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
          final primaryMember = state.familyMembers.firstWhere(
            (m) => m.id == 'primary',
            orElse: () => state.familyMembers.first,
          );
          final activeChip = state.familyMembers.firstWhere(
            (m) => m.id == state.selectedMemberId,
            orElse: () => state.familyMembers.first,
          );

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: ProfileHeader(
                  activeMemberName: activeChip.name,
                  activeAvatarAsset: activeChip.avatarAsset,
                  isViewingFamilyMember: !isPrimary,
                  primaryMemberName: primaryMember.name,
                  onProfileTap: () {
                    if (!isPrimary) {
                      _viewModel.selectMember('primary');
                      _showSnack(
                        'Đã quay lại hồ sơ gốc: ${primaryMember.name}',
                      );
                    } else {
                      _showSnack(
                        'Đang xem hồ sơ gốc: ${activeProfile.fullName}',
                      );
                    }
                  },
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.only(top: 16),
                sliver: SliverToBoxAdapter(
                  child: ProfileFamilySwitcher(
                    members: state.familyMembers,
                    selectedMemberId: state.selectedMemberId,
                    onSelectMember: _viewModel.selectMember,
                    onAddMemberTap: () => AddFamilyMemberSheet.show(
                      context,
                      onAdd: (name, rel, blood, [dob]) async {
                        await _viewModel.addFamilyMember(
                          name: name,
                          relationship: rel,
                          bloodType: blood,
                          dob: dob,
                        );
                        _showSnack(
                          'Đã thêm hồ sơ: $name ($rel). Chạm "Về hồ sơ gốc" để quay lại tài khoản của bạn.',
                        );
                      },
                    ),
                    onVaultProTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.paywall),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppLayoutTokens.screenPadding,
                  16,
                  AppLayoutTokens.screenPadding,
                  112 + bottomPadding,
                ),
                sliver: SliverList.list(
                  children: [
                    // Khu vực 1: Danh Mục Sổ Y Tế & Cài Đặt (mục "Thêm" trên Bottom Bar)
                    SectionContainer(
                      title: 'Danh Mục Sổ Y Tế & Cài Đặt',
                      subtitle:
                          'Mở nhanh bệnh án, kho tài liệu, báo cáo sinh hiệu và bảo mật',
                      icon: Icons.dashboard_customize_outlined,
                      bottomSpacing: AppLayoutTokens.sectionGap,
                      child: Column(
                        children: [
                          _MedicalHubDirectoryCard(
                            title: 'Sổ Bệnh Án & Lịch Sử Khám',
                            subtitle:
                                'Xem lại toàn bộ đợt khám bệnh, chẩn đoán và đơn thuốc',
                            icon: Icons.menu_book_rounded,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.timeline,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _MedicalHubDirectoryCard(
                            title: 'Kho Tài Liệu Y Tế',
                            subtitle:
                                'Lưu trữ xét nghiệm, X-Quang & quét đơn thuốc OCR',
                            icon: Icons.folder_shared_rounded,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.documents,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _MedicalHubDirectoryCard(
                            title: 'Báo Cáo Sinh Hiệu',
                            subtitle:
                                'Theo dõi biểu đồ huyết áp & xuất PDF trình bác sĩ',
                            icon: Icons.monitor_heart_outlined,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.vitalReports,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _MedicalHubDirectoryCard(
                            title: 'Thẻ Cấp Cứu Khẩn Cấp (ICE)',
                            subtitle:
                                'Nhóm máu, dị ứng thuốc & số điện thoại cấp cứu nhanh',
                            icon: Icons.medical_information_outlined,
                            accentColor: AppColors.iceDangerText,
                            accentBg: AppColors.iceDangerBg,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.emergencyCard,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _MedicalHubDirectoryCard(
                            title: 'Cài Đặt Bảo Mật',
                            subtitle:
                                'Khóa mã PIN, Face ID, sao lưu & đồng bộ đám mây',
                            icon: Icons.security_rounded,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.securitySettings,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Khu vực 2: Thẻ định danh bệnh nhân
                    ProfilePatientHeroCard(
                      profile: activeProfile,
                      isPrimary: isPrimary,
                      onDeleteTap: !isPrimary
                          ? () => _confirmDeleteFamilyMember(
                                context,
                                activeProfile.id,
                                activeProfile.fullName,
                              )
                          : null,
                      onPickAvatar: () {
                        if (state.isEditLocked) {
                          _showSnack(
                            'Hồ sơ đang bật khóa chỉnh sửa. Hãy bấm Mở khóa ở cuối trang để cập nhật.',
                          );
                          return;
                        }
                        pickAndSaveAvatar(
                          context,
                          onAvatarSaved: (localPath) async {
                            if (isPrimary) {
                              await _viewModel.updateAvatar(localPath);
                            } else {
                              await _viewModel.updateFamilyMemberAvatar(
                                activeProfile.id,
                                localPath,
                              );
                            }
                            _showSnack('Đã cập nhật ảnh đại diện thành công!');
                          },
                        );
                      },
                      onEditTap: () {
                        if (state.isEditLocked) {
                          _showSnack(
                            'Hồ sơ đang bật khóa chỉnh sửa. Hãy bấm Mở khóa ở cuối trang để cập nhật.',
                          );
                          return;
                        }
                        EditPersonalProfileSheet.show(
                          context,
                          sheetTitle: isPrimary
                              ? 'Cập Nhật Hồ Sơ Gốc'
                              : 'Cập Nhật Hồ Sơ: ${activeProfile.fullName}',
                          initialFullName: activeProfile.fullName,
                          initialDob: activeProfile.dob,
                          initialGender: activeProfile.gender,
                          initialBloodType: activeProfile.bloodType,
                          initialHeight:
                              activeProfile.heightText.replaceAll(' cm', ''),
                          initialWeight:
                              activeProfile.weightText.replaceAll(' kg', ''),
                          initialEmergencyContact: activeProfile.contact,
                          initialRegion: (activeProfile.region !=
                                      'Chưa cập nhật' &&
                                  !activeProfile.region.contains('@'))
                              ? activeProfile.region
                              : '',
                          initialAvatarUrl: activeProfile.heroImageAsset,
                          onAvatarChanged: (newPath) async {
                            if (isPrimary) {
                              await _viewModel.updateAvatar(newPath);
                            } else {
                              await _viewModel.updateFamilyMemberAvatar(
                                activeProfile.id,
                                newPath,
                              );
                            }
                            _showSnack('Đã cập nhật ảnh đại diện thành công!');
                          },
                          initialAllergies: activeProfile.allergies
                              .map((a) => a.title)
                              .join(', '),
                          initialChronicConditions: activeProfile
                              .chronicConditions
                              .map((c) => c.title)
                              .join(', '),
                          onSave: ({
                            required fullName,
                            allergies,
                            bloodType,
                            chronicConditions,
                            dateOfBirth,
                            emergencyContact,
                            gender,
                            height,
                            organDonor,
                            weight,
                            region,
                            avatarUrl,
                          }) async {
                            if (isPrimary) {
                              await _viewModel.updateCurrentUserProfile(
                                fullName: fullName,
                                dateOfBirth: dateOfBirth,
                                gender: gender,
                                bloodType: bloodType,
                                height: height,
                                weight: weight,
                                emergencyContact: emergencyContact,
                                allergies: allergies,
                                chronicConditions: chronicConditions,
                                organDonor: organDonor,
                                region: region,
                                avatarUrl: avatarUrl,
                              );
                            } else {
                              await _viewModel.updateFamilyMemberProfile(
                                memberId: activeProfile.id,
                                fullName: fullName,
                                dateOfBirth: dateOfBirth,
                                gender: gender,
                                bloodType: bloodType,
                                height: height,
                                weight: weight,
                                emergencyContact: emergencyContact,
                                allergies: allergies,
                                chronicConditions: chronicConditions,
                                avatarUrl: avatarUrl,
                              );
                            }
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppLayoutTokens.sectionGap),

                    // Khu vực 3: Chỉ số cơ thể
                    ProfileVitalsBentoGrid(profile: activeProfile),
                    const SizedBox(height: AppLayoutTokens.sectionGap),

                    // Khu vực 4: Tiền sử & Cảnh báo lâm sàng
                    SectionContainer(
                      title: 'Tiền sử & Cảnh báo lâm sàng',
                      icon: Icons.assignment_ind_outlined,
                      bottomSpacing: AppLayoutTokens.sectionGap,
                      child: Column(
                        children: [
                          ProfileAllergyWarningCard(
                            allergies: activeProfile.allergies,
                          ),
                          const SizedBox(height: AppLayoutTokens.cardGap),
                          ProfileChronicConditionsCard(
                            conditions: activeProfile.chronicConditions,
                            onDetailTap: () => MedicalHistorySheet.show(
                              context,
                              patientName: activeProfile.fullName,
                              chronicConditions: activeProfile.chronicConditions
                                  .map((c) => c.title)
                                  .toList(),
                            ),
                          ),
                          const SizedBox(height: AppLayoutTokens.cardGap),
                          ProfileImmunizationCard(
                            immunizations: activeProfile.immunizations,
                          ),
                        ],
                      ),
                    ),

                    // Khu vực 5: Gói nâng cấp & Bảo vệ hồ sơ
                    SectionContainer(
                      title: 'Gói dịch vụ & Tiện ích hồ sơ',
                      icon: Icons.verified_user_outlined,
                      bottomSpacing: 0,
                      child: Column(
                        children: [
                          ProfileVaultProBanner(
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.paywall),
                          ),
                          const SizedBox(height: AppLayoutTokens.cardGap),
                          ProfileSecurityActionsBar(
                            isEditLocked: state.isEditLocked,
                            onToggleLock: _viewModel.toggleEditLock,
                            onExportPdf: () => Navigator.of(context)
                                .pushNamed(AppRoutes.vitalReports),
                            onShareEmergency: () => Navigator.of(context)
                                .pushNamed(AppRoutes.emergencyCard),
                          ),
                        ],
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

  Future<void> _confirmDeleteFamilyMember(
    BuildContext context,
    String memberId,
    String memberName,
  ) async {
    final confirmed = await SeniorConfirmDialog.show(
      context,
      title: 'Xóa hồ sơ thành viên?',
      message:
          'Bạn có chắc chắn muốn xóa hồ sơ của "$memberName" không? Hồ sơ gốc của bạn vẫn được giữ nguyên an toàn.',
      cancelLabel: 'Không, giữ lại',
      confirmLabel: 'Có, xóa hồ sơ này',
    );
    if (confirmed && mounted) {
      await _viewModel.deleteFamilyMember(memberId);
      if (mounted) {
        _showSnack('Đã xóa hồ sơ thành viên "$memberName" thành công!');
      }
    }
  }
}

class _MedicalHubDirectoryCard extends StatelessWidget {
  const _MedicalHubDirectoryCard({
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
    return CleanCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderColor: accentColor == AppColors.iceDangerText
          ? AppColors.iceDangerText
          : AppColors.checkboxBorder,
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
                color: accentColor == AppColors.iceDangerText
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
                    color: accentColor == AppColors.iceDangerText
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
