import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../main_shell/view/main_shell_screen.dart';
import '../../profile/view/widgets/edit_personal_profile_sheet.dart';
import '../viewmodel/emergency_card_state.dart';
import '../viewmodel/emergency_card_viewmodel.dart';
import 'widgets/ice_bottom_nav_bar.dart';
import 'widgets/ice_call_actions_section.dart';
import 'widgets/ice_emergency_banner.dart';
import 'widgets/ice_header.dart';
import 'widgets/ice_lockscreen_widget_card.dart';
import 'widgets/ice_medical_handover_card.dart';
import 'widgets/ice_qr_module_card.dart';

/// Màn hình Thẻ Cấp Cứu Khẩn Cấp (ICE) chuẩn Trợ năng cho người 45-70 tuổi.
class EmergencyCardScreen extends StatefulWidget {
  final bool showBottomNav;
  final bool readOnlyLockMode;

  const EmergencyCardScreen({
    super.key,
    this.showBottomNav = true,
    this.readOnlyLockMode = false,
  });

  @override
  State<EmergencyCardScreen> createState() => _EmergencyCardScreenState();
}

class _EmergencyCardScreenState extends State<EmergencyCardScreen> {
  late final EmergencyCardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EmergencyCardViewModel()..addListener(_onViewModelChanged);
    _viewModel.loadProfile();
  }

  @override
  void dispose() {
    _viewModel
      ..removeListener(_onViewModelChanged)
      ..dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    final message = _viewModel.state.lastActionMessage;
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              height: 1.4,
            ),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    _viewModel.clearActionMessage();
  }

  String _buildEmergencyQrPayload(EmergencyCardState state) {
    final p = state.patient;
    final conditions = state.chronicConditions.map((c) => c.title).join(', ');
    final allergies = p.allergyItems.isNotEmpty
        ? p.allergyItems.join(', ')
        : state.allergyWarning.title;
    final meds = p.activeMedications.join(', ');
    final parts = <String>[
      'STYT-ICE',
      'BN: ${p.fullName}',
      'TT: ${p.demographics}',
      'Máu: ${p.bloodType} (${p.rhFactor})',
      'Cao/Nặng: ${p.height} / ${p.weight}',
      if (p.cccdNumber.isNotEmpty) 'CCCD: ${p.cccdNumber}',
      if (p.bhytNumber.isNotEmpty) 'BHYT: ${p.bhytNumber}',
      'Dị ứng: $allergies',
      'Bệnh nền: ${conditions.isNotEmpty ? conditions : "Không"}',
      if (meds.isNotEmpty) 'Thuốc: $meds',
      'ICE: ${state.primaryContact.phone.isNotEmpty ? state.primaryContact.phone : "115"}',
    ];
    return parts.join(' | ');
  }

  void _openEditCardSheet(EmergencyCardState state) {
    if (widget.readOnlyLockMode) return;
    final p = state.patient;
    final isPrimary = p.memberId == 'primary';
    EditPersonalProfileSheet.show(
      context,
      sheetTitle: isPrimary
          ? 'Cập Nhật Thẻ Cấp Cứu'
          : 'Cập Nhật Thẻ: ${p.fullName}',
      initialFullName: p.fullName,
      initialDob: p.dobRaw,
      initialGender: p.genderRaw,
      initialBloodType: p.bloodType == '--' ? 'Chưa rõ' : p.bloodType,
      initialHeight: p.heightRaw,
      initialWeight: p.weightRaw,
      initialEmergencyContact: state.primaryContact.phone,
      initialAllergies: p.allergiesRaw,
      initialChronicConditions: p.chronicConditionsRaw,
      initialOrganDonor: p.organDonorStatus,
      initialRegion: p.region,
      initialAvatarUrl: p.avatarAsset,
      initialCccdNumber: p.cccdNumber,
      initialBhytNumber: p.bhytNumber,
      initialBhytFacility: p.bhytFacility,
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
        await _viewModel.updateEmergencyProfile(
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final showBottomBar = widget.showBottomNav && !widget.readOnlyLockMode;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: AppColors.iceBackground,
          bottomNavigationBar: showBottomBar
              ? IceBottomNavBar(
                  selectedIndex: state.selectedNavIndex,
                  onSelectTab: (index) {
                    if (index == 2) return;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MainShellScreen(initialIndex: index),
                      ),
                    );
                  },
                )
              : null,
          body: Column(
            children: [
              IceHeader(
                readOnlyLockMode: widget.readOnlyLockMode,
                onBackToLock: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppLayoutTokens.screenPadding,
                    16,
                    AppLayoutTokens.screenPadding,
                    32 + (showBottomBar ? 0 : bottomPadding),
                  ),
                  children: [
                    // Cụm 1: Banner thông báo & Thẻ Thông Tin Người Bệnh Cấp Cứu hợp nhất
                    const IceEmergencyBanner(),
                    const SizedBox(height: AppLayoutTokens.cardGap),
                    IceMedicalHandoverCard(
                      state: state,
                      readOnlyLockMode: widget.readOnlyLockMode,
                      onEditTap: widget.readOnlyLockMode
                          ? null
                          : () => _openEditCardSheet(state),
                      onCallPrimary: _viewModel.callPrimaryContact,
                    ),
                    const SizedBox(height: AppLayoutTokens.sectionGap),

                    // Cụm 2: Hành động gọi cấp cứu 1 chạm
                    SectionContainer(
                      title: 'Gọi khẩn cấp 1 chạm',
                      icon: Icons.phone_in_talk_outlined,
                      bottomSpacing: AppLayoutTokens.sectionGap,
                      child: IceCallActionsSection(
                        primaryContact: state.primaryContact,
                        doctorContact: state.doctorContact,
                        hotline115: state.hotline115,
                        onCallPrimary: _viewModel.callPrimaryContact,
                        onCallDoctor: _viewModel.callDoctor,
                        onCall115: _viewModel.callEmergency115,
                      ),
                    ),

                    // Cụm 3: Mã QR Bác sĩ & Hiển thị màn hình khóa
                    SectionContainer(
                      title: 'Chia sẻ nhanh & Tiện ích',
                      icon: Icons.qr_code_scanner_rounded,
                      bottomSpacing: AppLayoutTokens.sectionGap,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IceQrModuleCard(
                            qrPayload: _buildEmergencyQrPayload(state),
                            onExpandQr: () => showFullScreenEmergencyQrDialog(
                              context,
                              qrPayload: _buildEmergencyQrPayload(state),
                            ),
                          ),
                          if (!widget.readOnlyLockMode) ...[
                            const SizedBox(height: AppLayoutTokens.cardGap),
                            IceLockScreenWidgetCard(
                              isEnabled: state.isLockScreenWidgetEnabled,
                              onToggle: _viewModel.toggleLockScreenWidget,
                            ),
                          ],
                        ],
                      ),
                    ),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: SvgPicture.asset(
                            'assets/icons/ic_verified_shield.svg',
                            width: 16,
                            height: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.verifiedFooterText,
                            textAlign: TextAlign.left,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: AppColors.iceTextSlate,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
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
