import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Khối định danh bệnh nhân & thời gian thực trên Trang chủ Sổ Tay Y Tế:
/// Phong cách Modern Healthcare (Apple Health): thẻ trắng đổ bóng siêu mịn, không viền cứng.
class HomeUserTimeHeader extends StatefulWidget {
  final String fullName;
  final String ageLabel;
  final String genderLabel;
  final String? avatarPath;
  final VoidCallback onOpenEmergencyCard;
  final VoidCallback onTapProfile;

  const HomeUserTimeHeader({
    super.key,
    required this.fullName,
    required this.ageLabel,
    required this.genderLabel,
    this.avatarPath,
    required this.onOpenEmergencyCard,
    required this.onTapProfile,
  });

  @override
  State<HomeUserTimeHeader> createState() => _HomeUserTimeHeaderState();
}

class _HomeUserTimeHeaderState extends State<HomeUserTimeHeader> {
  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  String _weekdayVi(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Thứ Hai';
      case DateTime.tuesday:
        return 'Thứ Ba';
      case DateTime.wednesday:
        return 'Thứ Tư';
      case DateTime.thursday:
        return 'Thứ Năm';
      case DateTime.friday:
        return 'Thứ Sáu';
      case DateTime.saturday:
        return 'Thứ Bảy';
      case DateTime.sunday:
      default:
        return 'Chủ Nhật';
    }
  }

  String _normalizeGender(String raw) {
    final g = raw.toLowerCase();
    if (g.contains('nữ') || g.contains('female')) return 'Nữ';
    if (g.contains('nam') || g.contains('male')) return 'Nam';
    return 'Chưa rõ';
  }

  IconData _genderFallbackIcon(String raw) {
    final g = raw.toLowerCase();
    if (g.contains('nữ') || g.contains('female')) return Icons.face_3_outlined;
    if (g.contains('nam') || g.contains('male')) return Icons.face_6_outlined;
    return Icons.person_outline_rounded;
  }

  Widget _buildPortrait() {
    final path = widget.avatarPath;
    ImageProvider? provider;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('assets/')) {
        provider = AssetImage(path);
      } else if (!path.startsWith('http') && File(path).existsSync()) {
        provider = FileImage(File(path));
      }
    }

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.iceAccentCream,
        borderRadius: BorderRadius.circular(14),
        image: provider != null
            ? DecorationImage(image: provider, fit: BoxFit.cover)
            : null,
      ),
      child: provider == null
          ? Icon(
              _genderFallbackIcon(widget.genderLabel),
              size: 28,
              color: AppColors.primary,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_weekdayVi(_now.weekday)}, ${_now.day.toString().padLeft(2, '0')}/${_now.month.toString().padLeft(2, '0')}/${_now.year}';
    final timeText =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';
    final genderText = _normalizeGender(widget.genderLabel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SeniorCard(
          padding: const EdgeInsets.all(AppLayoutTokens.heroCardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: widget.onTapProfile,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPortrait(),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Xin chào,',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: AppColors.iceTextSlate,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.fullName,
                              textAlign: TextAlign.left,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextNavy,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.ageLabel} • Giới tính: $genderText',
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
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: AppColors.iceDangerBg,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: widget.onOpenEmergencyCard,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 52),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.iceDangerText,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/ic_nav_ice.svg',
                              width: 22,
                              height: 22,
                              colorFilter: const ColorFilter.mode(
                                AppColors.iceDangerText,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Flexible(
                              child: Text(
                                'Mở Thẻ Cấp Cứu (ICE)',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.iceDangerText,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SeniorCard(
          padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const PastelIconBadge(
                    icon: Icons.wb_sunny_outlined,
                    iconColor: AppColors.primary,
                    backgroundColor: AppColors.iceAccentCream,
                    size: 44,
                    iconSize: 22,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Sổ Tay Y Tế • Nhật ký hôm nay',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    timeText,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                      color: AppColors.iceTextNavy,
                      height: 1.3,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      dateText,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.iceTextSlate,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Đo huyết áp và uống thuốc đúng giờ mỗi ngày',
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
    );
  }
}
