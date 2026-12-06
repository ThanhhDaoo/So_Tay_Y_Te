import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Hero Header phong cách Y tế thương mại (Long Châu / Vinmec):
/// - Nền xanh Sapphire chuyển sắc tạo điểm nhấn thương hiệu ngay đầu màn hình
/// - Avatar + Lời chào + Nút Cấp cứu ICE 1 chạm gọn gàng
/// - Thanh Hỏi Trợ lý Y tế AI nổi cắt mép header
/// - Lưới 4 Tiện ích nhanh (Quick Actions) đưa lên vùng vàng đầu trang.
class HomeUserTimeHeader extends StatelessWidget {
  final String fullName;
  final String ageLabel;
  final String genderLabel;
  final String? avatarPath;
  final VoidCallback onOpenEmergencyCard;
  final VoidCallback onTapProfile;
  final VoidCallback onOpenAssistant;
  final VoidCallback onScanBp;
  final VoidCallback onOpenTimeline;
  final VoidCallback onOpenDoctors;
  final VoidCallback onOpenReports;
  final VoidCallback? onAddRecord;
  final VoidCallback? onOpenDocuments;
  final VoidCallback? onOpenHealthVideos;
  final VoidCallback? onOpenNutrition;

  const HomeUserTimeHeader({
    super.key,
    required this.fullName,
    required this.ageLabel,
    required this.genderLabel,
    this.avatarPath,
    required this.onOpenEmergencyCard,
    required this.onTapProfile,
    required this.onOpenAssistant,
    required this.onScanBp,
    required this.onOpenTimeline,
    required this.onOpenDoctors,
    required this.onOpenReports,
    this.onAddRecord,
    this.onOpenDocuments,
    this.onOpenHealthVideos,
    this.onOpenNutrition,
  });

  String _weekdayVi(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Thứ 2';
      case DateTime.tuesday:
        return 'Thứ 3';
      case DateTime.wednesday:
        return 'Thứ 4';
      case DateTime.thursday:
        return 'Thứ 5';
      case DateTime.friday:
        return 'Thứ 6';
      case DateTime.saturday:
        return 'Thứ 7';
      case DateTime.sunday:
      default:
        return 'CN';
    }
  }

  String _normalizeGender(String raw) {
    final g = raw.toLowerCase();
    if (g.contains('nữ') || g.contains('female')) return 'Nữ';
    if (g.contains('nam') || g.contains('male')) return 'Nam';
    return '';
  }

  Widget _buildAvatar() {
    final path = avatarPath;
    ImageProvider? provider;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('assets/')) {
        provider = AssetImage(path);
      } else if (!path.startsWith('http') && File(path).existsSync()) {
        provider = FileImage(File(path));
      }
    }

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.5,
        ),
        image: provider != null
            ? DecorationImage(image: provider, fit: BoxFit.cover)
            : null,
      ),
      child: provider == null
          ? const Icon(
              Icons.person_rounded,
              size: 24,
              color: Colors.white,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final now = DateTime.now();
    final dateText =
        '${_weekdayVi(now.weekday)}, ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}';
    final gender = _normalizeGender(genderLabel);
    final metaLine = gender.isNotEmpty
        ? '$ageLabel • $gender • $dateText'
        : '$ageLabel • $dateText';

    return Stack(
      children: [
        // Nền xanh thương hiệu phía trên (phần bo cong đáy)
        Container(
          height: topPadding + 166,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.heroBlueDeep,
                AppColors.heroBlueStart,
                AppColors.heroBlueEnd,
              ],
            ),
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(28),
            ),
          ),
          child: Stack(
            children: [
              // Vòng tròn trang trí mờ tạo chiều sâu hiện đại
              Positioned(
                top: -36,
                right: -28,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: -24,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Nội dung Hero + Thanh tìm kiếm AI + Lưới Quick Actions 4 cột
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppLayoutTokens.screenPadding,
            topPadding + 12,
            AppLayoutTokens.screenPadding,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hàng 1: Định danh người dùng & Nút Cấp cứu ICE gọn sắc nét
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: onTapProfile,
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            _buildAvatar(),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Sổ Tay Y Tế • $metaLine',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 18.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.2,
                                      color: Colors.white,
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.coralAccent,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: onOpenEmergencyCard,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/ic_nav_ice.svg',
                              width: 16,
                              height: 16,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Cấp cứu',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Hàng 2: Thanh Hỏi Trợ lý Y tế AI nổi (kiểu Search Bar Long Châu)
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppColors.heroOverlapShadow,
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: onOpenAssistant,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.tonalBlueBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 19,
                              color: AppColors.heroBlueStart,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Hỏi Trợ lý Y tế hoặc tra bệnh án...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.iceTextSlate,
                                height: 1.3,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.heroBlueStart,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Hỏi AI',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Hàng 3: Lưới 8 tiện ích nhanh (2 hàng x 4 cột) dễ nhìn, 1 chạm cho người cao tuổi
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppColors.heroOverlapShadow,
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClinicalQuickActionTile(
                            label: 'Quét máy đo',
                            icon: Icons.document_scanner_rounded,
                            accentColor: AppColors.heroBlueStart,
                            badgeBgColor: AppColors.tonalBlueBg,
                            onTap: onScanBp,
                          ),
                        ),
                        Expanded(
                          child: ClinicalQuickActionTile(
                            label: 'Ghi lần khám',
                            icon: Icons.add_circle_outline_rounded,
                            accentColor: AppColors.coralAccent,
                            badgeBgColor: AppColors.tonalCoralBg,
                            onTap: onAddRecord ?? onOpenTimeline,
                          ),
                        ),
                        Expanded(
                          child: ClinicalQuickActionTile(
                            label: 'Bác sĩ riêng',
                            icon: Icons.medical_services_rounded,
                            svgAsset: 'assets/icons/ic_doctor_bag.svg',
                            accentColor: AppColors.tealAccent,
                            badgeBgColor: AppColors.tonalTealBg,
                            onTap: onOpenDoctors,
                          ),
                        ),
                        Expanded(
                          child: ClinicalQuickActionTile(
                            label: 'Biểu đồ',
                            icon: Icons.insights_rounded,
                            accentColor: AppColors.amberAccent,
                            badgeBgColor: AppColors.tonalAmberBg,
                            onTap: onOpenReports,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClinicalQuickActionTile(
                            label: 'Bệnh án cũ',
                            icon: Icons.assignment_rounded,
                            svgAsset: 'assets/icons/ic_timeline_history.svg',
                            accentColor: AppColors.indigoAccent,
                            badgeBgColor: AppColors.tonalIndigoBg,
                            onTap: onOpenTimeline,
                          ),
                        ),
                        Expanded(
                          child: ClinicalQuickActionTile(
                            label: 'Giấy tờ',
                            icon: Icons.folder_shared_rounded,
                            accentColor: AppColors.heroBlueStart,
                            badgeBgColor: AppColors.tonalBlueBg,
                            onTap: onOpenDocuments ?? onOpenTimeline,
                          ),
                        ),
                        Expanded(
                          child: ClinicalQuickActionTile(
                            label: 'Video tập',
                            icon: Icons.play_circle_filled_rounded,
                            accentColor: AppColors.tealAccent,
                            badgeBgColor: AppColors.tonalTealBg,
                            onTap: onOpenHealthVideos ?? onOpenReports,
                          ),
                        ),
                        Expanded(
                          child: ClinicalQuickActionTile(
                            label: 'Dinh dưỡng',
                            icon: Icons.spa_rounded,
                            accentColor: AppColors.amberAccent,
                            badgeBgColor: AppColors.tonalAmberBg,
                            onTap: onOpenNutrition ?? onOpenReports,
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
      ],
    );
  }
}
