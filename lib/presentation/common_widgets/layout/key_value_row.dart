import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Dòng hiển thị cặp Nhãn – Giá trị căn lề trái thẳng hàng theo trục đứng,
/// cỡ chữ 16px - 17px rõ nét, chống tràn chữ tuyệt đối trên màn hình 360px.
class KeyValueRow extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? valueWidget;
  final IconData? leadingIcon;
  final Color labelColor;
  final Color valueColor;
  final FontWeight valueWeight;
  final EdgeInsetsGeometry padding;
  final int maxLines;

  const KeyValueRow({
    super.key,
    required this.label,
    this.value,
    this.valueWidget,
    this.leadingIcon,
    this.labelColor = AppColors.iceTextSlate,
    this.valueColor = AppColors.iceTextNavy,
    this.valueWeight = FontWeight.w600,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
    this.maxLines = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                Icon(
                  leadingIcon,
                  size: 18,
                  color: labelColor,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: labelColor,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          valueWidget ??
              Text(
                value ?? '--',
                textAlign: TextAlign.left,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: valueWeight,
                  color: valueColor,
                  height: 1.45,
                ),
              ),
        ],
      ),
    );
  }
}
