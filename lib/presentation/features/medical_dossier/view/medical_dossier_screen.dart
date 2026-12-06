import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/user_session_manager.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/datasources/local/elder_care_local_datasource.dart';
import '../../../../data/repositories/elder_care_repository_impl.dart';
import '../../../../domain/repositories/elder_care_repository.dart';
import '../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../../profile/view/widgets/edit_personal_profile_sheet.dart';
import '../../profile/view/widgets/profile_family_switcher.dart';
import '../../profile/viewmodel/profile_state.dart';
import '../../profile/viewmodel/profile_viewmodel.dart';
import '../../timeline/view/widgets/timeline_record_card.dart';
import '../../timeline/viewmodel/timeline_state.dart';
import '../../timeline/viewmodel/timeline_viewmodel.dart';
import 'widgets/special_history_notice_card.dart';

/// Trang Hồ sơ & Bệnh án chuẩn Trợ năng cho người lớn tuổi (45-70 tuổi):
/// (1) Tổng quan sức khỏe
/// (2) Tiền sử bệnh án & Lưu ý đặc biệt
/// (3) Dòng thời gian bệnh án
class MedicalDossierScreen extends StatefulWidget {
  final bool showBottomNav;
  final VoidCallback? onBack;
  final VoidCallback? onOpenAssistant;

  const MedicalDossierScreen({
    super.key,
    this.showBottomNav = false,
    this.onBack,
    this.onOpenAssistant,
  });

  @override
  State<MedicalDossierScreen> createState() => _MedicalDossierScreenState();
}

class _MedicalDossierScreenState extends State<MedicalDossierScreen> {
  late final ProfileViewModel _profileVm;
  late final TimelineViewModel _timelineVm;
  String _specialHistoryNote = '';
  int _lastGlobalVer = AppSessionNotifier.instance.medicalRecordsVersion;

  @override
  void initState() {
    super.initState();
    _profileVm = ProfileViewModel();
    _timelineVm = TimelineViewModel();
    _loadSpecialNote();
    AppSessionNotifier.instance.addListener(_onSessionUpdated);
  }

  void _onSessionUpdated() {
    final ver = AppSessionNotifier.instance.medicalRecordsVersion;
    if (ver != _lastGlobalVer) {
      _lastGlobalVer = ver;
      _loadSpecialNote();
    }
  }

  ElderCareRepository? _resolveElderRepo() {
    if (sl.isRegistered<ElderCareRepository>()) {
      return sl<ElderCareRepository>();
    }
    if (sl.isRegistered<DatabaseHelper>()) {
      return ElderCareRepositoryImpl(
        localDataSource:
            ElderCareLocalDataSourceImpl(databaseHelper: sl<DatabaseHelper>()),
      );
    }
    return null;
  }

  Future<void> _loadSpecialNote() async {
    final repo = _resolveElderRepo();
    if (repo == null) return;
    final note = await repo.getSpecialHistoryNote(
      memberId: AppSessionNotifier.instance.activeMemberId,
    );
    if (mounted) {
      setState(() => _specialHistoryNote = note);
    }
  }

  Future<void> _saveSpecialNote(String note) async {
    final repo = _resolveElderRepo();
    if (repo == null) return;
    await repo.saveSpecialHistoryNote(
      note: note,
      memberId: AppSessionNotifier.instance.activeMemberId,
    );
    if (mounted) {
      setState(() => _specialHistoryNote = note);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã lưu Lưu ý đặc biệt về tiền sử bệnh!',
            style: TextStyle(fontSize: 16, height: 1.4),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    AppSessionNotifier.instance.removeListener(_onSessionUpdated);
    _profileVm.dispose();
    _timelineVm.dispose();
    super.dispose();
  }

  void _openEditMedicalHistorySheet(MemberMedicalProfile activeProfile) {
    final isPrimary = activeProfile.id == 'primary';
    EditPersonalProfileSheet.show(
      context,
      sheetTitle: isPrimary
          ? 'Cập Nhật Thể Trạng & Tiền Sử Bệnh'
          : 'Cập Nhật Hồ Sơ: ${activeProfile.fullName}',
      initialFullName: activeProfile.fullName,
      initialDob: activeProfile.dob,
      initialGender: activeProfile.gender,
      initialBloodType: activeProfile.bloodType,
      initialOrganDonor: activeProfile.organDonor,
      initialHeight: activeProfile.heightText.replaceAll(' cm', ''),
      initialWeight: activeProfile.weightText.replaceAll(' kg', ''),
      initialEmergencyContact: activeProfile.contact,
      initialRegion: activeProfile.region != 'Chưa cập nhật'
          ? activeProfile.region
          : '',
      initialAvatarUrl: activeProfile.heroImageAsset,
      initialCccdNumber: activeProfile.cccdNumber,
      initialBhytNumber: activeProfile.bhytNumber,
      initialBhytFacility: activeProfile.bhytFacility,
      initialAllergies:
          activeProfile.allergies.map((a) => a.title).join(', '),
      initialChronicConditions:
          activeProfile.chronicConditions.map((c) => c.title).join(', '),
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
          await _profileVm.updateCurrentUserProfile(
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
          await _profileVm.updateFamilyMemberProfile(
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
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: Listenable.merge([_profileVm, _timelineVm]),
      builder: (context, _) {
        final pState = _profileVm.state;
        final tState = _timelineVm.state;
        final activeProfile = pState.activeProfile;
        final records = tState.filteredRecords;

        final canPop = Navigator.of(context).canPop();
        final effectiveBack = widget.onBack ??
            (canPop ? () => Navigator.of(context).maybePop() : null);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: AppColors.iceBackground,
            body: Column(
              children: [
                ClinicalFeatureHeader(
                  title: 'Hồ Sơ & Bệnh Án',
                  subtitle: activeProfile.fullName,
                  onBack: effectiveBack,
                  trailing: effectiveBack != null
                      ? null
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.onOpenAssistant != null) ...[
                              Material(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                                child: InkWell(
                                  onTap: widget.onOpenAssistant,
                                  borderRadius: BorderRadius.circular(999),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.auto_awesome_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'AI',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Material(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.documents,
                                ),
                                borderRadius: BorderRadius.circular(999),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.folder_outlined,
                                        size: 17,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'Tài liệu',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.heroBlueStart,
                    onRefresh: () async {
                      await _profileVm.loadCurrentUserProfile();
                      await _timelineVm.loadRecords();
                      await _loadSpecialNote();
                    },
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        AppLayoutTokens.screenPadding,
                        16,
                        AppLayoutTokens.screenPadding,
                        bottomPad + 96,
                      ),
                      children: [
                if (pState.familyMembers.length > 1) ...[
                  ProfileFamilySwitcher(
                    members: pState.familyMembers,
                    selectedMemberId: pState.selectedMemberId,
                    onSelectMember: (id) {
                      _profileVm.selectMember(id);
                      _loadSpecialNote();
                    },
                    onAddMemberTap: () =>
                        Navigator.pushNamed(context, AppRoutes.profile),
                    onVaultProTap: () =>
                        Navigator.pushNamed(context, AppRoutes.paywall),
                  ),
                  const SizedBox(height: 24),
                ],

                // =============================================================
                // PHẦN (1): TỔNG QUAN SỨC KHỎE
                // =============================================================
                SeniorSectionBlock(
                  title: '1. Tổng quan sức khỏe',
                  icon: Icons.analytics_outlined,
                  iconColor: AppColors.heroBlueStart,
                  bottomSpacing: 20,
                  trailing: _OutlinedHeaderButton(
                    icon: Icons.picture_as_pdf_outlined,
                    label: 'Xuất PDF',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.vitalReports),
                  ),
                  child: SeniorCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _VitalGridCell(
                                  label: 'Huyết áp',
                                  value: tState.latestBloodPressure,
                                  emptyLabel: 'Chưa đo',
                                  unit: 'mmHg',
                                  icon: Icons.monitor_heart_rounded,
                                  accent: AppColors.tealAccent,
                                ),
                              ),
                              Container(width: 0.8, color: AppColors.divider),
                              Expanded(
                                child: _VitalGridCell(
                                  label: 'Nhịp tim',
                                  value: tState.latestHeartRate,
                                  emptyLabel: 'Chưa đo',
                                  unit: 'nhịp/phút',
                                  icon: Icons.favorite_rounded,
                                  accent: AppColors.heroBlueStart,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(height: 0.8, color: AppColors.divider),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _VitalGridCell(
                                  label: 'Nhóm máu',
                                  value: activeProfile.bloodType,
                                  emptyLabel: 'Chưa rõ',
                                  unit: 'Hệ ABO/Rh',
                                  icon: Icons.water_drop_rounded,
                                  accent: AppColors.coralAccent,
                                ),
                              ),
                              Container(width: 0.8, color: AppColors.divider),
                              Expanded(
                                child: _VitalGridCell(
                                  label: 'Chỉ số BMI',
                                  value: activeProfile.bmiValue == '--'
                                      ? null
                                      : activeProfile.bmiValue,
                                  emptyLabel: 'Chưa tính',
                                  unit: activeProfile.bmiStatusLabel,
                                  icon: Icons.accessibility_new_rounded,
                                  accent: AppColors.indigoAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(height: 0.8, color: AppColors.divider),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.straighten_rounded,
                                size: 16,
                                color: AppColors.heroBlueStart,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Cao ${activeProfile.heightText}  •  Nặng ${activeProfile.weightText}  •  ${tState.records.length} hồ sơ',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.iceTextSlate,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () =>
                                    _openEditMedicalHistorySheet(activeProfile),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.tonalBlueBg,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 14,
                                        color: AppColors.heroBlueStart,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Chỉnh sửa',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.heroBlueStart,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // =============================================================
                // PHẦN (2): TIỀN SỬ BỆNH ÁN & KHUNG LƯU Ý ĐẶC BIỆT
                // =============================================================
                SeniorSectionBlock(
                  title: '2. Tiền sử bệnh án & Lưu ý đặc biệt',
                  icon: Icons.assignment_late_rounded,
                  iconColor: AppColors.amberAccent,
                  iconBgColor: AppColors.tonalAmberBg,
                  bottomSpacing: 20,
                  trailing: _OutlinedHeaderButton(
                    icon: Icons.edit_rounded,
                    label: 'Chỉnh sửa',
                    onTap: () => _openEditMedicalHistorySheet(activeProfile),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SpecialHistoryNoticeCard(
                        customNote: _specialHistoryNote,
                        allergies: activeProfile.allergies
                            .map((a) => a.title)
                            .toList(),
                        chronicConditions: activeProfile.chronicConditions
                            .map((c) => c.title)
                            .toList(),
                        onSaveNote: _saveSpecialNote,
                      ),
                      const SizedBox(height: 12),
                      SeniorCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HistoryGroupBlock(
                              icon: Icons.coronavirus_rounded,
                              iconColor: AppColors.coralAccent,
                              title: 'Tiền sử dị ứng thuốc / thực phẩm',
                              items: activeProfile.allergies
                                  .map((a) => a.title)
                                  .toList(),
                              emptyText:
                                  'Không có ghi nhận dị ứng thuốc hay thức ăn.',
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(
                                height: 1,
                                thickness: 0.8,
                                color: AppColors.divider,
                              ),
                            ),
                            _HistoryGroupBlock(
                              icon: Icons.medical_information_rounded,
                              iconColor: AppColors.heroBlueStart,
                              title: 'Bệnh lý nền mạn tính từ trước đến nay',
                              items: activeProfile.chronicConditions
                                  .map((c) => c.title)
                                  .toList(),
                              emptyText: 'Chưa khai báo bệnh nền mạn tính.',
                            ),
                            if (activeProfile.immunizations.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(
                                  height: 1,
                                  thickness: 0.8,
                                  color: AppColors.divider,
                                ),
                              ),
                              _HistoryGroupBlock(
                                icon: Icons.vaccines_rounded,
                                iconColor: AppColors.tealAccent,
                                title: 'Lịch sử tiêm chủng đã ghi nhận',
                                items: activeProfile.immunizations
                                    .map((i) => '${i.title} (${i.subtitle})')
                                    .toList(),
                                emptyText: '',
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // =============================================================
                // PHẦN (3): DÒNG THỜI GIAN BỆNH ÁN (MỚI ĐẾN CŨ)
                // =============================================================
                SeniorSectionBlock(
                  title: '3. Dòng thời gian bệnh án',
                  icon: Icons.history_edu_rounded,
                  iconColor: AppColors.heroBlueStart,
                  bottomSpacing: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClinicalActionButton(
                        label: 'Thêm hồ sơ đợt khám mới',
                        icon: Icons.add_circle_rounded,
                        isPrimary: true,
                        minHeight: 50,
                        onPressed: () async {
                          final added = await Navigator.pushNamed(
                            context,
                            AppRoutes.addRecord,
                          );
                          if (added == true) {
                            _timelineVm.loadRecords();
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: _timelineVm.searchController,
                        onChanged: _timelineVm.updateSearchQuery,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextNavy,
                          height: 1.35,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.surfaceLight,
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: AppColors.heroBlueStart,
                          ),
                          hintText: 'Tìm theo tên bệnh, bệnh viện, bác sĩ...',
                          hintStyle: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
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
                      const SizedBox(height: 16),

                      // Hàng bộ lọc chuẩn nút 48px, bo góc 12px, viền 1.5px
                      SizedBox(
                        height: 48,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: tState.filters.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            final f = tState.filters[idx];
                            final selected = f.id == tState.selectedFilterId;
                            return ChoiceChip(
                              selected: selected,
                              showCheckmark: false,
                              onSelected: (_) => _timelineVm.selectFilter(f.id),
                              selectedColor: AppColors.tonalBlueBg,
                              backgroundColor: AppColors.surfaceLight,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                                side: BorderSide(
                                  color: selected
                                      ? AppColors.heroBlueStart.withValues(alpha: 0.35)
                                      : AppColors.divider,
                                  width: 1,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              label: Text(
                                f.label,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: selected
                                      ? AppColors.heroBlueStart
                                      : AppColors.iceTextNavy,
                                  height: 1.3,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildTimelineList(
                        records,
                        hasAnyRecord: tState.records.isNotEmpty,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  ),
);
      },
    );
  }

  Widget _buildTimelineList(
    List<TimelineRecordItem> records, {
    required bool hasAnyRecord,
  }) {
    if (records.isEmpty) {
      return SeniorCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PastelIconBadge(
              icon: hasAnyRecord
                  ? Icons.search_off_rounded
                  : Icons.folder_open_rounded,
              iconColor: AppColors.primary,
              backgroundColor: AppColors.iceAccentCream,
              size: 48,
              iconSize: 26,
            ),
            const SizedBox(height: 16),
            Text(
              hasAnyRecord
                  ? 'Không tìm thấy bệnh án khớp bộ lọc'
                  : 'Chưa có đợt khám nào trong dòng thời gian',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasAnyRecord
                  ? 'Bấm nút bên dưới để hiển thị lại toàn bộ hồ sơ bệnh án.'
                  : 'Hãy bấm "Thêm hồ sơ đợt khám mới" ở trên để lưu chẩn đoán, đơn thuốc và ảnh xét nghiệm.',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.45,
              ),
            ),
            if (hasAnyRecord) ...[
              const SizedBox(height: 16),
              SeniorActionButton(
                label: 'Xem lại tất cả bệnh án',
                icon: Icons.filter_alt_off_rounded,
                variant: SeniorButtonVariant.secondaryOutline,
                onPressed: () {
                  _timelineVm.searchController.clear();
                  _timelineVm.updateSearchQuery('');
                  _timelineVm.selectFilter('all');
                },
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < records.length; i++) ...[
          if (i == 0 || records[i].year != records[i - 1].year) ...[
            Padding(
              padding: EdgeInsets.only(bottom: 16, top: i == 0 ? 0 : 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.iceAccentCream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Năm ${records[i].year}',
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
          TimelineRecordCard(
            record: records[i],
            onOpenDetail: () async {
              final res = await Navigator.pushNamed(
                context,
                AppRoutes.recordDetail,
                arguments: records[i].id,
              );
              if (res == true) {
                _timelineVm.loadRecords();
              }
            },
            onViewAllDocs: () =>
                Navigator.pushNamed(context, AppRoutes.documents),
            onViewPrescription: () =>
                Navigator.pushNamed(context, AppRoutes.prescriptions),
          ),
          if (i < records.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _OutlinedHeaderButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _OutlinedHeaderButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.tonalBlueBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.heroBlueStart),
              const SizedBox(width: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.heroBlueStart,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VitalGridCell extends StatelessWidget {
  final String label;
  final String? value;
  final String emptyLabel;
  final String unit;
  final IconData icon;
  final Color accent;

  const _VitalGridCell({
    required this.label,
    required this.value,
    required this.emptyLabel,
    required this.unit,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null &&
        value!.trim().isNotEmpty &&
        value!.trim() != '--' &&
        value!.trim() != '--/--';

    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 15, color: accent),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextSlate,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              hasValue ? value! : emptyLabel,
              style: TextStyle(
                fontSize: hasValue ? 23 : 16.5,
                fontWeight: hasValue ? FontWeight.w700 : FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: hasValue ? AppColors.iceTextNavy : AppColors.dotMuted,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            unit,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: hasValue ? accent : AppColors.iceTextSlate,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryGroupBlock extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final List<String> items;
  final String emptyText;

  const _HistoryGroupBlock({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.items,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.iceTextNavy,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Text(
            emptyText,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map(
                  (text) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      text,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: iconColor,
                        height: 1.3,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
