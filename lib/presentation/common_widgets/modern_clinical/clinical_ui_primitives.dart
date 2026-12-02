import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';

/// Nút bấm hiện đại chuẩn ứng dụng Y tế thương mại:
/// - Primary: nền chuyển sắc hoặc xanh Sapphire đậm, bo mềm, không viền cứng
/// - Tonal: nền pastel nhẹ đồng tông, chữ đậm tương phản cao, không viền 1.5px thô.
class ClinicalActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double minHeight;

  const ClinicalActionButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isPrimary = true,
    this.backgroundColor,
    this.foregroundColor,
    this.minHeight = 50,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ??
        (isPrimary ? AppColors.heroBlueStart : AppColors.tonalBlueBg);
    final fg = foregroundColor ??
        (isPrimary ? Colors.white : AppColors.heroBlueStart);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: fg,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ô thao tác nhanh dạng lưới 4 cột (giống thanh tiện ích trên app Long Châu / Vinmec):
/// Icon squircle mềm nổi bật + nhãn 2 dòng gọn gàng, vùng chạm lớn dễ bấm.
class ClinicalQuickActionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? svgAsset;
  final Color accentColor;
  final Color? badgeBgColor;
  final VoidCallback onTap;

  const ClinicalQuickActionTile({
    super.key,
    required this.label,
    required this.icon,
    this.svgAsset,
    required this.accentColor,
    this.badgeBgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = badgeBgColor ?? accentColor.withValues(alpha: 0.12);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: svgAsset != null
                    ? SvgPicture.asset(
                        svgAsset!,
                        width: 24,
                        height: 24,
                        colorFilter: ColorFilter.mode(
                          accentColor,
                          BlendMode.srcIn,
                        ),
                      )
                    : Icon(icon, size: 25, color: accentColor),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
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

/// Hàng tiêu đề Section gọn 1 dòng kiểu ứng dụng thương mại:
/// Tiêu đề đậm bên trái + nút hành động chữ xanh kèm mũi tên bên phải.
class ClinicalSectionHeaderRow extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final IconData? actionIcon;

  const ClinicalSectionHeaderRow({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
    this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
              color: AppColors.iceTextNavy,
              height: 1.3,
            ),
          ),
        ),
        if (actionLabel != null && onActionTap != null) ...[
          const SizedBox(width: 8),
          InkWell(
            onTap: onActionTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (actionIcon != null) ...[
                    Icon(
                      actionIcon,
                      size: 16,
                      color: AppColors.heroBlueStart,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    actionLabel!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.heroBlueStart,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.heroBlueStart,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Pill trạng thái y tế bo tròn mềm mại, độ tương phản cao.
class ClinicalStatusPill extends StatelessWidget {
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final IconData? icon;

  const ClinicalStatusPill({
    super.key,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: foregroundColor,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thanh thước đo phân vùng huyết áp trực quan (Thấp • Bình thường • Hơi cao • Cao).
/// Giúp người dùng liếc mắt là biết mình đang ở vùng nào.
class ClinicalBpZoneGaugeBar extends StatelessWidget {
  /// Tỷ lệ vị trí hiện tại trên thước đo [0.0 .. 1.0]. Null nếu chưa có số đo hôm nay.
  final double? normalizedPosition;
  final Color markerColor;

  const ClinicalBpZoneGaugeBar({
    super.key,
    required this.normalizedPosition,
    this.markerColor = AppColors.reportTeal,
  });

  @override
  Widget build(BuildContext context) {
    final pos = normalizedPosition?.clamp(0.04, 0.96);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 18,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 18,
                        child: Container(
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFF60A5FA),
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        flex: 34,
                        child: Container(
                          height: 7,
                          color: AppColors.reportZoneGreen,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        flex: 22,
                        child: Container(
                          height: 7,
                          color: AppColors.reportZoneYellow,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        flex: 26,
                        child: Container(
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.reportZoneRed,
                            borderRadius: BorderRadius.horizontal(
                              right: Radius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (pos != null)
                    Positioned(
                      left: (width * pos - 8).clamp(0.0, width - 16),
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: markerColor,
                            width: 3.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x260F172A),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        const Row(
          children: [
            Expanded(
              flex: 18,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Thấp',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                  ),
                ),
              ),
            ),
            SizedBox(width: 3),
            Expanded(
              flex: 34,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: Text(
                  'Bình thường',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.reportTeal,
                  ),
                ),
              ),
            ),
            SizedBox(width: 3),
            Expanded(
              flex: 22,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: Text(
                  'Hơi cao',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                  ),
                ),
              ),
            ),
            SizedBox(width: 3),
            Expanded(
              flex: 26,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  'Cao',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceDangerText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Header thương mại gọn gàng cho các màn hình tính năng (Đơn thuốc, Hồ sơ, Cấp cứu, Thêm):
/// - Nền chuyển sắc tinh tế, bo cong đáy mềm mại, không lặp logo thừa, không nhảy 2 tầng 144px.
class ClinicalFeatureHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Color> gradientColors;
  final VoidCallback? onBack;
  final Widget? trailing;

  const ClinicalFeatureHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.gradientColors = const [
      AppColors.heroBlueDeep,
      AppColors.heroBlueStart,
      AppColors.heroBlueEnd,
    ],
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F294A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBack != null) ...[
            Material(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onBack,
                borderRadius: BorderRadius.circular(12),
                child: const SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 19,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1.25,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            trailing!,
          ],
        ],
      ),
    );
  }
}
