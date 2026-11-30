import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import '../layout/app_layout_tokens.dart';

/// Bộ UI Kit Sổ Tay Y Tế chuẩn Trợ năng (Accessibility) cho người lớn tuổi (45-70 tuổi):
/// - Hệ thống 8pt Grid (8, 16, 24, 32px)
/// - Thẻ bo góc 16px, Nút & Ô nhập bo góc 12px, viền rõ nét 1.5px thay cho bóng mờ/gradient
/// - Cỡ chữ lớn: Chỉ số 28-32px Bold, Tiêu đề 20-24px SemiBold, Nội dung >= 16px, không nhỏ dưới 14px
/// - Vùng chạm >= 48-56px, mọi icon đều kèm nhãn tiếng Việt rõ ràng.
class SeniorTokens {
  SeniorTokens._();

  static const double sectionGap = 24.0;
  static const double cardPadding = 16.0;
  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;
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

/// Nút Quay lại có chữ tiếng Việt rõ ràng và vùng chạm lớn (>= 48px) cho người lớn tuổi.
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
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
        ),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28, color: confirmColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          textAlign: TextAlign.left,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.iceTextNavy,
            height: 1.45,
          ),
        ),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () => Navigator.of(ctx).pop(false),
                icon: const Icon(Icons.close_rounded, size: 22),
                label: Text(
                  cancelLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceLight,
                  foregroundColor: AppColors.iceTextNavy,
                  minimumSize: const Size(double.infinity, 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  side: const BorderSide(
                    color: AppColors.checkboxBorder,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(ctx).pop(true),
                icon: Icon(
                  confirmIcon,
                  size: 22,
                  color: Colors.white,
                ),
                label: Text(
                  confirmLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: confirmColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

/// Thanh tiêu đề nền trắng sạch sẽ, viền 1.5px rõ nét (bỏ hiệu ứng kính mờ).
/// Chống tràn chữ tuyệt đối trên màn hình 360px nhờ tách dòng tự động khi có cả nút Quay lại và nút Phụ.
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

  bool get _useTwoRows => onBack != null && trailing != null;

  @override
  Size get preferredSize => Size.fromHeight(_useTwoRows ? 144 : 88);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        topPadding + 8,
        AppLayoutTokens.screenPadding,
        12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          bottom: BorderSide(
            color: AppColors.checkboxBorder,
            width: 1.5,
          ),
        ),
      ),
      child: _useTwoRows
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SeniorBackButton(onTap: onBack!, label: backLabel),
                    const Spacer(),
                    Flexible(child: trailing!),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.35,
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (onBack != null) ...[
                  SeniorBackButton(onTap: onBack!, label: backLabel),
                  const SizedBox(width: 12),
                ] else ...[
                  Image.asset(
                    'assets/images/img_sotayyte_logo.png',
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.left,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.35,
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing!,
                ],
              ],
            ),
    );
  }
}

/// Khối chức năng (Section) căn lề trái thẳng hàng, tiêu đề 20px SemiBold, phụ đề 16px dễ đọc.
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
    Widget? leading;
    if (iconAsset != null) {
      leading = Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBgColor ?? AppColors.iceAccentCream,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.iceBorderCream, width: 1.5),
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          iconAsset!,
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
        ),
      );
    } else if (icon != null) {
      leading = Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBgColor ?? AppColors.iceAccentCream,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.iceBorderCream, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 20, color: iconColor),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leading != null) ...[
                leading,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: SeniorTokens.sectionTitleFontSize,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextSlate,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (trailing != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: trailing!,
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Thẻ nền trắng tinh khiết (#FFFFFF), bo góc 16px, viền rõ nét 1.5px, không đổ bóng mờ hay gradient.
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

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(SeniorTokens.cardRadius);
    final effectiveWidth = borderWidth < 1.5 ? 1.5 : borderWidth;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? AppColors.checkboxBorder,
          width: effectiveWidth,
        ),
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
  callNow,
  amberHighlight,
}

/// Nút bấm chuẩn (>= 52px), bo góc 12px, chữ 17px SemiBold căn giữa, chống cắt chữ trên màn hình nhỏ.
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
          AppColors.primary,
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
      SeniorButtonVariant.amberHighlight => (
          AppColors.surfaceLight,
          AppColors.primary,
          AppColors.primary,
          const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      SeniorButtonVariant.secondaryOutline => (
          AppColors.surfaceLight,
          AppColors.primary,
          AppColors.primary,
          const BorderSide(color: AppColors.primary, width: 1.5),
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

/// Nút phụ kiểu Outlined bo góc 12px, cao >= 48px, kèm icon và nhãn tiếng Việt 16px rõ nét.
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
    this.color = AppColors.primary,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor ?? AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(SeniorTokens.buttonRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SeniorTokens.buttonRadius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SeniorTokens.buttonRadius),
              border: Border.all(
                color: color.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                      height: 1.35,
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

/// Thẻ tiện ích sức khỏe (lưới tối đa 2 cột rộng rãi hoặc xếp dọc), căn lề trái, chữ to rõ.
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
      padding: const EdgeInsets.all(16),
      borderColor: AppColors.checkboxBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.iceAccentCream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.iceBorderCream, width: 1.5),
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
                : Icon(icon, size: 24, color: accentColor),
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 4),
          Text(
            subtitle,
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
    );
  }
}

/// Ô nhập chỉ số y tế bằng nút bấm vật lý rõ ràng (Giảm / Tăng >= 48px), chữ số 30px Bold.
/// Tách dòng thông minh giúp không bao giờ tràn màn hình 360px.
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
          side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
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
            fillColor: AppColors.surfaceLight,
            suffixText: unit,
            suffixStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.checkboxBorder,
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
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  final parsed = int.tryParse(ctrl.text.trim());
                  Navigator.pop(ctx, parsed);
                },
                child: const Text(
                  'Xác nhận số này',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.iceTextNavy,
                  minimumSize: const Size(double.infinity, 52),
                  side: const BorderSide(
                    color: AppColors.checkboxBorder,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Đóng lại',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.checkboxBorder, width: 1.5),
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

/// Thanh điều hướng dưới tối giản còn đúng 3 mục quan trọng nhất:
/// [Trang chủ] • [Thuốc uống] • [Thêm]
/// Đủ rộng để hiển thị cả Icon lớn (26px) và Chữ to (16px SemiBold) không bị cắt trên màn hình 360px.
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
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          top: BorderSide(
            color: AppColors.checkboxBorder,
            width: 1.5,
          ),
        ),
      ),
      child: SizedBox(
        height: 72,
        child: Row(
          children: List.generate(_items.length, (i) {
            final item = _items[i];
            final isSelected = selectedIndex == item.shellIndex ||
                (item.shellIndex == 3 && selectedIndex == 1);
            final iconColor =
                isSelected ? AppColors.primary : AppColors.iceTextNavy;
            final labelColor =
                isSelected ? AppColors.primary : AppColors.iceTextNavy;

            return Expanded(
              child: InkWell(
                onTap: () => onSelectTab(item.shellIndex),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (isSelected)
                      Positioned(
                        top: 0,
                        child: Container(
                          width: 48,
                          height: 3,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 28,
                            height: 28,
                            child: Center(
                              child: item.svg != null
                                  ? SvgPicture.asset(
                                      item.svg!,
                                      width: 24,
                                      height: 24,
                                      colorFilter: ColorFilter.mode(
                                        iconColor,
                                        BlendMode.srcIn,
                                      ),
                                    )
                                  : Icon(
                                      isSelected ? item.activeIcon : item.icon,
                                      size: 26,
                                      color: iconColor,
                                    ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: labelColor,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
