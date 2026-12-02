import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import '../layout/app_layout_tokens.dart';

/// Bộ UI Kit Sổ Tay Y Tế phong cách Modern Healthcare (Apple Health) cho người lớn tuổi (45-70 tuổi):
/// - Card trắng trên nền trung tính ấm (#F6F6F4), không viền cứng, đổ bóng siêu mịn 5% blur 16px
/// - Icon nằm trong khung Pastel (44-48px) đồng tông mềm mại
/// - Giữ nguyên viền 1.5px cho ô nhập liệu (Input) và nút bấm phụ (OutlinedButton)
/// - Cỡ chữ lớn tương phản dịu mắt (#1E293B / #475569), padding Card 20px-24px.
class SeniorTokens {
  SeniorTokens._();

  static const double sectionGap = 24.0;
  static const double cardPadding = 20.0;
  static const double cardRadius = 16.0;
  static const double buttonRadius = 14.0;
  static const double minButtonHeight = 52.0;
  static const double iconSize = 24.0;
  static const double iconSizeLarge = 28.0;

  static const double bodyFontSize = 16.0;
  static const double cardTitleFontSize = 20.0;
  static const double sectionTitleFontSize = 20.0;
  static const double vitalMetricFontSize = 30.0;

  static const Color callActionGreen = AppColors.reportTeal;
  static const Color callActionGreenSoft = AppColors.reportTealSoft;
  static const Color warningAmberBg = AppColors.iceAllergyBg;
  static const Color warningAmberBorder = AppColors.iceAllergyBorder;
  static const Color warningAmberText = AppColors.iceCriticalBadge;
  static const Color highBpRedBg = AppColors.iceDangerBg;
  static const Color highBpRedText = AppColors.iceDangerText;
}

/// Khung Icon nền Pastel mềm mại kích thước 44-48px (tròn hoặc bo góc 14px), không viền cứng.
class PastelIconBadge extends StatelessWidget {
  final IconData? icon;
  final String? svgAsset;
  final Color iconColor;
  final Color? backgroundColor;
  final double size;
  final double iconSize;
  final bool isCircle;

  const PastelIconBadge({
    super.key,
    this.icon,
    this.svgAsset,
    this.iconColor = AppColors.primary,
    this.backgroundColor,
    this.size = 46.0,
    this.iconSize = 24.0,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = backgroundColor ?? iconColor.withValues(alpha: 0.12);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: effectiveBg,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: svgAsset != null
          ? SvgPicture.asset(
              svgAsset!,
              width: iconSize,
              height: iconSize,
              colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            )
          : Icon(icon, size: iconSize, color: iconColor),
    );
  }
}

/// Nút Quay lại có chữ tiếng Việt rõ ràng và vùng chạm lớn (>= 48px) kiểu Outlined viền 1.5px.
class SeniorBackButton extends StatelessWidget {
  final VoidCallback onTap;
  final String label;

  const SeniorBackButton({
    super.key,
    required this.onTap,
    this.label = 'Quay lại',
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(SeniorTokens.buttonRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(SeniorTokens.buttonRadius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 96),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(SeniorTokens.buttonRadius),
                border: Border.all(
                  color: AppColors.checkboxBorder,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.arrow_back_rounded,
                    size: 22,
                    color: AppColors.iceTextNavy,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hộp thoại xác nhận an toàn bằng tiếng Việt gần gũi với 2 nút to rõ (chiều ngang 100%, cao 52px).
class SeniorConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String cancelLabel = 'Không, giữ lại',
    String confirmLabel = 'Có, xóa đi',
    Color confirmColor = AppColors.error,
    IconData icon = Icons.warning_amber_rounded,
    IconData confirmIcon = Icons.delete_outline_rounded,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: const Color(0x1A1E293B),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
        actionsPadding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            PastelIconBadge(
              icon: icon,
              iconColor: confirmColor,
              size: 42,
              iconSize: 22,
              isCircle: true,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.iceTextNavy,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          textAlign: TextAlign.left,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: AppColors.iceTextSlate,
            height: 1.5,
          ),
        ),
        actions: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.iceBackground,
                      foregroundColor: AppColors.iceTextNavy,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      cancelLabel,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: confirmColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      confirmLabel,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

/// Thanh tiêu đề đồng bộ Sapphire Blue thương mại cho toàn bộ trang con:
/// - Gọn 1 hàng (68px + status bar), nút quay lại tròn mờ tinh tế, chữ trắng sắc nét.
class MedVaultGlassAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final String eyebrow;
  final VoidCallback? onBack;
  final Widget? trailing;
  final String backLabel;

  const MedVaultGlassAppBar({
    super.key,
    required this.title,
    this.eyebrow = 'Sổ Tay Y Tế',
    this.onBack,
    this.trailing,
    this.backLabel = 'Quay lại',
  });

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          AppLayoutTokens.screenPadding,
          topPadding + 10,
          AppLayoutTokens.screenPadding,
          14,
        ),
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
            bottom: Radius.circular(22),
          ),
          boxShadow: [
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
              Semantics(
                button: true,
                label: backLabel,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(12),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ] else ...[
              Container(
                width: 36,
                height: 36,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Image.asset(
                  'assets/images/img_sotayyte_logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.left,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Khối chức năng (Section) gọn gàng kiểu Long Châu:
/// Tiêu đề & nút hành động nằm cùng 1 hàng ngang, không rớt dòng lủng củng.
class SeniorSectionBlock extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? iconAsset;
  final Color iconColor;
  final Color? iconBgColor;
  final Widget? trailing;
  final Widget child;
  final double bottomSpacing;

  const SeniorSectionBlock({
    super.key,
    required this.title,
    this.icon,
    this.iconAsset,
    required this.child,
    this.subtitle,
    this.iconColor = AppColors.primary,
    this.iconBgColor,
    this.trailing,
    this.bottomSpacing = SeniorTokens.sectionGap,
  });

  @override
  Widget build(BuildContext context) {
    final hasLeading = iconAsset != null || icon != null;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (hasLeading) ...[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: iconBgColor ?? iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: iconAsset != null
                      ? SvgPicture.asset(
                          iconAsset!,
                          width: 16,
                          height: 16,
                          colorFilter: ColorFilter.mode(
                            iconColor,
                            BlendMode.srcIn,
                          ),
                        )
                      : Icon(icon, size: 17, color: iconColor),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: AppColors.iceTextNavy,
                    height: 1.3,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              textAlign: TextAlign.left,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Thẻ nền trắng tinh khiết (#FFFFFF), bo góc 16px, đổ bóng siêu mịn 5% blur 16px,
/// bỏ khung viền cứng trên Card thông thường (chỉ dùng viền khi có màu cảnh báo ngữ nghĩa).
class SeniorCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final Gradient? gradient;
  final VoidCallback? onTap;

  const SeniorCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(SeniorTokens.cardPadding),
    this.backgroundColor = AppColors.surfaceLight,
    this.borderColor,
    this.borderWidth = 1.5,
    this.gradient,
    this.onTap,
  });

  bool get _hasSemanticBorder {
    if (borderColor == null) return false;
    return borderColor != AppColors.checkboxBorder &&
        borderColor != AppColors.iceCardBorder &&
        borderColor != AppColors.divider;
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(SeniorTokens.cardRadius);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: _hasSemanticBorder
            ? Border.all(
                color: borderColor!,
                width: borderWidth,
              )
            : null,
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
  }
}

enum SeniorButtonVariant {
  primary,
  secondaryOutline,
  softTonal,
  callNow,
  amberHighlight,
}

/// Nút bấm chuẩn (>= 52px), bo góc 12px, chữ 16.5px SemiBold căn giữa.
/// Nút chính không viền; nút phụ kiểu Soft Tonal hoặc Outlined rõ nét.
class SeniorActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final SeniorButtonVariant variant;
  final bool expand;
  final double minHeight;

  const SeniorActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.variant = SeniorButtonVariant.primary,
    this.expand = true,
    this.minHeight = SeniorTokens.minButtonHeight,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, iconTint, border) = switch (variant) {
      SeniorButtonVariant.primary => (
          AppColors.heroBlueStart,
          Colors.white,
          Colors.white,
          BorderSide.none,
        ),
      SeniorButtonVariant.callNow => (
          AppColors.reportTeal,
          Colors.white,
          Colors.white,
          BorderSide.none,
        ),
      SeniorButtonVariant.softTonal => (
          AppColors.tonalBlueBg,
          AppColors.heroBlueStart,
          AppColors.heroBlueStart,
          BorderSide.none,
        ),
      SeniorButtonVariant.amberHighlight => (
          AppColors.tonalAmberBg,
          AppColors.iceCriticalBadge,
          AppColors.iceCriticalBadge,
          BorderSide.none,
        ),
      SeniorButtonVariant.secondaryOutline => (
          AppColors.tonalBlueBg,
          AppColors.heroBlueStart,
          AppColors.heroBlueStart,
          BorderSide.none,
        ),
    };

    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: Size(expand ? double.infinity : 120, minHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SeniorTokens.buttonRadius),
          side: border,
        ),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: iconTint),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w600,
                color: fg,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Nút phụ kiểu Soft Tonal pill gọn gàng (không viền 1.5px thô).
class SeniorLabeledIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color? backgroundColor;

  const SeniorLabeledIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.heroBlueStart,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor ?? AppColors.tonalBlueBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 38),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                      height: 1.25,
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

/// Thẻ tiện ích sức khỏe lưới 2 cột kiểu Apple Health:
/// Nền trắng sạch, đổ bóng mịn (không viền cứng), icon nền Pastel 48px, padding 20px.
class SeniorBigGridCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? svgAsset;
  final Color accentColor;
  final Color? cardTint;
  final VoidCallback onTap;

  const SeniorBigGridCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.svgAsset,
    this.accentColor = AppColors.primary,
    this.cardTint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SeniorCard(
      onTap: onTap,
      backgroundColor: AppColors.surfaceLight,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          PastelIconBadge(
            icon: icon,
            svgAsset: svgAsset,
            iconColor: accentColor,
            backgroundColor: cardTint ?? accentColor.withValues(alpha: 0.12),
            size: 48,
            iconSize: 24,
          ),
          const SizedBox(height: 16),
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
    );
  }
}

/// Ô nhập chỉ số y tế nền trắng đổ bóng mịn (không viền cứng), nút bấm Tăng/Giảm Outlined viền 1.5px.
class SeniorNumberStepperField extends StatelessWidget {
  final String label;
  final String unit;
  final int value;
  final int min;
  final int max;
  final int step;
  final Color accentColor;
  final ValueChanged<int> onChanged;

  const SeniorNumberStepperField({
    super.key,
    required this.label,
    required this.unit,
    required this.value,
    required this.onChanged,
    this.min = 30,
    this.max = 260,
    this.step = 1,
    this.accentColor = AppColors.iceTextNavy,
  });

  Future<void> _openDirectInputDialog(BuildContext context) async {
    final ctrl = TextEditingController(text: '$value');
    final typed = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          '$label ($unit)',
          textAlign: TextAlign.left,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.iceTextNavy,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.iceBackground,
            suffixText: unit,
            suffixStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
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
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.heroBlueStart,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  final parsed = int.tryParse(ctrl.text.trim());
                  Navigator.pop(ctx, parsed);
                },
                child: const Text(
                  'Xác nhận số này',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.iceBackground,
                  foregroundColor: AppColors.iceTextNavy,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Đóng lại',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (typed != null) {
      onChanged(typed.clamp(min, max));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _openDirectInputDialog(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: 6,
                      children: [
                        Text(
                          '$value',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: accentColor,
                            height: 1.2,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            unit,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.iceTextSlate,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _StepIconBtn(
                icon: Icons.remove_rounded,
                semanticLabel: 'Giảm',
                onTap: value > min
                    ? () => onChanged((value - step).clamp(min, max))
                    : null,
              ),
              const SizedBox(width: 12),
              _StepIconBtn(
                icon: Icons.add_rounded,
                semanticLabel: 'Tăng',
                onTap: value < max
                    ? () => onChanged((value + step).clamp(min, max))
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepIconBtn extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;

  const _StepIconBtn({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minWidth: 64, minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: onTap != null
                  ? AppColors.primary
                  : AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: onTap != null
                    ? AppColors.primary
                    : AppColors.iceTextSlate,
              ),
              Text(
                semanticLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: onTap != null
                      ? AppColors.primary
                      : AppColors.iceTextSlate,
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

/// Thanh điều hướng dưới chuẩn 4 mục cân đối: [Trang chủ] • [Hồ sơ] • [Thuốc uống] • [Thêm]
/// Thiết kế tinh gọn kiểu ứng dụng Y tế thương mại (không viền cứng, chỉ báo mượt).
class SeniorBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelectTab;

  const SeniorBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelectTab,
  });

  static const _items = [
    (
      shellIndex: 0,
      svg: null,
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Trang chủ',
    ),
    (
      shellIndex: 1,
      svg: 'assets/icons/ic_timeline_history.svg',
      icon: Icons.folder_shared_outlined,
      activeIcon: Icons.folder_shared_rounded,
      label: 'Hồ sơ',
    ),
    (
      shellIndex: 2,
      svg: 'assets/icons/ic_nav_prescription.svg',
      icon: Icons.medication_outlined,
      activeIcon: Icons.medication_rounded,
      label: 'Thuốc uống',
    ),
    (
      shellIndex: 3,
      svg: null,
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
      label: 'Thêm',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottomPadding),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          top: BorderSide(
            color: AppColors.divider.withValues(alpha: 0.7),
            width: 0.8,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 20,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SizedBox(
        height: 68,
        child: Row(
          children: List.generate(_items.length, (i) {
            final item = _items[i];
            final isSelected = selectedIndex == item.shellIndex;
            final iconColor =
                isSelected ? AppColors.heroBlueStart : AppColors.iceTextSlate;
            final labelColor =
                isSelected ? AppColors.heroBlueStart : AppColors.iceTextSlate;

            return Expanded(
              child: InkWell(
                onTap: () => onSelectTab(item.shellIndex),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 6,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        padding: EdgeInsets.symmetric(
                          horizontal: isSelected ? 16 : 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.tonalBlueBg
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: item.svg != null
                            ? SvgPicture.asset(
                                item.svg!,
                                width: 22,
                                height: 22,
                                colorFilter: ColorFilter.mode(
                                  iconColor,
                                  BlendMode.srcIn,
                                ),
                              )
                            : Icon(
                                isSelected ? item.activeIcon : item.icon,
                                size: 24,
                                color: iconColor,
                              ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: labelColor,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
