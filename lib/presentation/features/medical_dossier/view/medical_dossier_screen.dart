import 'package:flutter/material.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/user_session_manager.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/datasources/local/elder_care_local_datasource.dart';
import '../../../../data/repositories/elder_care_repository_impl.dart';
import '../../../../domain/repositories/elder_care_repository.dart';
import '../../../common_widgets/layout/app_layout_tokens.dart';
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

  const MedicalDossierScreen({
    super.key,
    this.showBottomNav = false,
    this.onBack,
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
      initialHeight: activeProfile.heightText.replaceAll(' cm', ''),
      initialWeight: activeProfile.weightText.replaceAll(' kg', ''),
      initialEmergencyContact: activeProfile.contact,
      initialRegion: activeProfile.region != 'Chưa cập nhật'
          ? activeProfile.region
          : '',
      initialAvatarUrl: activeProfile.heroImageAsset,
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
        return Scaffold(
          backgroundColor: AppColors.iceBackground,
          appBar: MedVaultGlassAppBar(
            title: 'Hồ Sơ & Bệnh Án',
            onBack: widget.onBack ??
                (canPop ? () => Navigator.of(context).maybePop() : null),
            trailing: canPop || widget.onBack != null
                ? null
                : _OutlinedHeaderButton(
                    icon: Icons.folder_outlined,
                    label: 'Tài liệu',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.documents),
                  ),
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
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
                bottomPad + 32,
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
                  subtitle: 'Hồ sơ: ${activeProfile.fullName}',
                  icon: Icons.analytics_outlined,
                  iconColor: AppColors.primary,
                  trailing: _OutlinedHeaderButton(
                    icon: Icons.picture_as_pdf_outlined,
                    label: 'Xuất PDF',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.vitalReports),
                  ),
                  child: SeniorCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _VitalMetricBox(
                                label: 'Huyết áp gần nhất',
                                value: tState.latestBloodPressure ?? '--/--',
                                unit: 'mmHg',
                                icon: Icons.monitor_heart_outlined,
                                accent: AppColors.reportTeal,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _VitalMetricBox(
                                label: 'Nhịp tim gần nhất',
                                value: tState.latestHeartRate ?? '--',
                                unit: 'nhịp/phút',
                                icon: Icons.favorite_border_rounded,
                                accent: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _VitalMetricBox(
                                label: 'Nhóm máu',
                                value: activeProfile.bloodType,
                                unit: 'Hệ ABO/Rh',
                                icon: Icons.water_drop_outlined,
                                accent: AppColors.iceCriticalBadge,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _VitalMetricBox(
                                label: 'Chỉ số BMI',
                                value: activeProfile.bmiValue,
                                unit: activeProfile.bmiStatusLabel,
                                icon: Icons.accessibility_new_rounded,
                                accent: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.iceBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.checkboxBorder,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            'Chiều cao: ${activeProfile.heightText}  •  Cân nặng: ${activeProfile.weightText}  •  Đã lưu: ${tState.records.length} hồ sơ',
                            textAlign: TextAlign.left,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.iceTextNavy,
                              height: 1.45,
                            ),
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
                  subtitle: 'Thông tin quan trọng cần trình bác sĩ khi đi khám',
                  icon: Icons.assignment_late_rounded,
                  iconColor: SeniorTokens.warningAmberText,
                  iconBgColor: SeniorTokens.warningAmberBg,
                  trailing: _OutlinedHeaderButton(
                    icon: Icons.edit_rounded,
                    label: 'Cập nhật tiền sử',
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
                      const SizedBox(height: 16),
                      SeniorCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HistoryGroupBlock(
                              icon: Icons.coronavirus_rounded,
                              iconColor: AppColors.iceDangerText,
                              title: 'Tiền sử dị ứng thuốc / thực phẩm',
                              items: activeProfile.allergies
                                  .map((a) => a.title)
                                  .toList(),
                              emptyText:
                                  'Không có ghi nhận dị ứng thuốc hay thức ăn.',
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(
                                height: 1,
                                thickness: 1.5,
                                color: AppColors.divider,
                              ),
                            ),
                            _HistoryGroupBlock(
                              icon: Icons.medical_information_rounded,
                              iconColor: AppColors.primary,
                              title: 'Bệnh lý nền mạn tính từ trước đến nay',
                              items: activeProfile.chronicConditions
                                  .map((c) => c.title)
                                  .toList(),
                              emptyText: 'Chưa khai báo bệnh nền mạn tính.',
                            ),
                            if (activeProfile.immunizations.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Divider(
                                  height: 1,
                                  thickness: 1.5,
                                  color: AppColors.divider,
                                ),
                              ),
                              _HistoryGroupBlock(
                                icon: Icons.vaccines_rounded,
                                iconColor: SeniorTokens.callActionGreen,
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
                  subtitle: 'Sắp xếp từ lần khám mới nhất đến cũ nhất',
                  icon: Icons.history_edu_rounded,
                  iconColor: AppColors.primary,
                  bottomSpacing: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Primary CTA duy nhất trên màn hình (10% màu nhấn)
                      SeniorActionButton(
                        label: 'Thêm hồ sơ đợt khám mới',
                        icon: Icons.add_circle_rounded,
                        variant: SeniorButtonVariant.primary,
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
                      const SizedBox(height: 16),

                      // Ô tìm kiếm bệnh án cỡ chữ 16px, bo góc 12px, viền 1.5px
                      TextField(
                        controller: _timelineVm.searchController,
                        onChanged: _timelineVm.updateSearchQuery,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextNavy,
                          height: 1.45,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.surfaceLight,
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 24,
                            color: AppColors.primary,
                          ),
                          hintText: 'Tìm theo tên bệnh, bệnh viện, bác sĩ...',
                          hintStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.45,
                          ),
                          contentPadding: const EdgeInsets.all(16),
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
                              selectedColor: AppColors.iceAccentCream,
                              backgroundColor: AppColors.surfaceLight,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.checkboxBorder,
                                  width: 1.5,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              label: Text(
                                f.label,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.iceTextNavy,
                                  height: 1.4,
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
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.iceAccentCream,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.iceBorderCream,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                hasAnyRecord
                    ? Icons.search_off_rounded
                    : Icons.folder_open_rounded,
                size: 28,
                color: AppColors.primary,
              ),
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
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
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
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 22, color: AppColors.primary),
      label: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
          height: 1.4,
        ),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surfaceLight,
        foregroundColor: AppColors.primary,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _VitalMetricBox extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color accent;

  const _VitalMetricBox({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.checkboxBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: accent),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.left,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            unit,
            textAlign: TextAlign.left,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: accent,
              height: 1.4,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 24, color: iconColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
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
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.45,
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
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.iceBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: iconColor,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      text,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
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
