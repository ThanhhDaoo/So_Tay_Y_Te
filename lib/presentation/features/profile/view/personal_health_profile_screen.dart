import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/safe_avatar_image.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../viewmodel/profile_viewmodel.dart';
import 'widgets/add_family_member_sheet.dart';
import 'widgets/edit_personal_profile_sheet.dart';
import 'widgets/medical_history_sheet.dart';
import 'widgets/profile_allergy_warning_card.dart';
import 'widgets/profile_chronic_conditions_card.dart';
import 'widgets/profile_family_switcher.dart';
import 'widgets/profile_immunization_card.dart';
import 'widgets/profile_patient_hero_card.dart';
import 'widgets/profile_security_actions_bar.dart';
import 'widgets/profile_vault_pro_banner.dart';
import 'widgets/profile_vitals_bento_grid.dart';

/// Màn hình chi tiết Hồ sơ sức khỏe & Gia đình (được tách khỏi tab "Thêm"
/// để tab "Thêm" gọn nhẹ, dễ dùng với người không rành công nghệ).
class PersonalHealthProfileScreen extends StatefulWidget {
  const PersonalHealthProfileScreen({
    super.key,
    this.viewModel,
  });

  final ProfileViewModel? viewModel;

  @override
  State<PersonalHealthProfileScreen> createState() =>
      _PersonalHealthProfileScreenState();
}

class _PersonalHealthProfileScreenState
    extends State<PersonalHealthProfileScreen> {
  late final ProfileViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? ProfileViewModel();
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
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

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      appBar: MedVaultGlassAppBar(
        title: 'Hồ Sơ Sức Khỏe',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final state = _viewModel.state;
          final activeProfile = state.activeProfile;
          final isPrimary = activeProfile.id == 'primary';

          return SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 32 + bottomPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                ProfileFamilySwitcher(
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
                      _showSnack('Đã thêm hồ sơ: $name ($rel).');
                    },
                  ),
                  onVaultProTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.paywall),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppLayoutTokens.screenPadding,
                    16,
                    AppLayoutTokens.screenPadding,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                              _showSnack(
                                'Đã cập nhật ảnh đại diện thành công!',
                              );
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
                            initialOrganDonor: activeProfile.organDonor,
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
                            initialCccdNumber: activeProfile.cccdNumber,
                            initialBhytNumber: activeProfile.bhytNumber,
                            initialBhytFacility: activeProfile.bhytFacility,
                            onAvatarChanged: (newPath) async {
                              if (isPrimary) {
                                await _viewModel.updateAvatar(newPath);
                              } else {
                                await _viewModel.updateFamilyMemberAvatar(
                                  activeProfile.id,
                                  newPath,
                                );
                              }
                              _showSnack(
                                'Đã cập nhật ảnh đại diện thành công!',
                              );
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
                              cccdNumber,
                              bhytNumber,
                              bhytFacility,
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
                                  cccdNumber: cccdNumber,
                                  bhytNumber: bhytNumber,
                                  bhytFacility: bhytFacility,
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
                                  cccdNumber: cccdNumber,
                                  bhytNumber: bhytNumber,
                                  bhytFacility: bhytFacility,
                                );
                              }
                            },
                          );
                        },
                      ),
                      const SizedBox(height: AppLayoutTokens.sectionGap),
                      ProfileVitalsBentoGrid(profile: activeProfile),
                      const SizedBox(height: AppLayoutTokens.sectionGap),
                      SectionContainer(
                        title: 'Tiền sử & Cảnh báo sức khỏe',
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
                                chronicConditions: activeProfile
                                    .chronicConditions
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
            ),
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
