import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/clean_card.dart';

/// Thẻ bật/tắt hiển thị thẻ ICE trên màn hình khóa 24/7.
class IceLockScreenWidgetCard extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback onToggle;

  const IceLockScreenWidgetCard({
    super.key,
    required this.isEnabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      onTap: onToggle,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.iceAccentCream,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              'assets/icons/ic_lockscreen_phone.svg',
              width: 18,
              height: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Widget Màn Hình Khóa',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Hiển thị thẻ ICE ngoài màn hình khóa 24/7',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.iceTextSlate,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isEnabled ? 'Trạng thái: Đang bật' : 'Trạng thái: Đang tắt',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isEnabled
                        ? AppColors.reportTeal
                        : AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            toggled: isEnabled,
            label: 'Bật tắt Widget Màn Hình Khóa',
            child: Switch(
              value: isEnabled,
              activeThumbColor: Colors.white,
              activeTrackColor: AppColors.primary,
              inactiveThumbColor: AppColors.iceTextSlate,
              inactiveTrackColor: AppColors.surfaceWarm,
              onChanged: (_) => onToggle(),
            ),
          ),
        ],
      ),
    );
  }
}
