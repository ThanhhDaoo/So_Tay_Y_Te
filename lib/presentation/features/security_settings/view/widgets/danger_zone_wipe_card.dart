import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../viewmodel/security_settings_state.dart';

class DangerZoneWipeCard extends StatelessWidget {
  final SecuritySettingsState state;
  final VoidCallback onWipeData;

  const DangerZoneWipeCard({
    super.key,
    required this.state,
    required this.onWipeData,
  });

  Future<void> _showConfirmDialog(BuildContext context) async {
    final confirmed = await SeniorConfirmDialog.show(
      context,
      title: 'Xóa sạch toàn bộ dữ liệu?',
      message:
          'Toàn bộ hồ sơ bệnh án, đơn thuốc, mã PIN và chỉ số sức khỏe lưu trên máy này sẽ bị xóa vĩnh viễn và không thể lấy lại.',
      cancelLabel: 'Không, giữ lại',
      confirmLabel: 'Có, xóa toàn bộ',
      confirmColor: AppColors.error,
    );
    if (confirmed) {
      onWipeData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWiping = state.currentOperation == SecurityOperation.wipingData;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secDangerBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.secDangerText,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.secDangerIconBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.secDangerText,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/icons/ic_sec_danger_warning.svg',
                  width: 20,
                  height: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vùng Thao Tác Nguy Hiểm',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Xóa sạch toàn bộ khóa mã hóa và cơ sở dữ liệu trên máy này. Hành động này không thể hoàn tác.',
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
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: isWiping ? null : () => _showConfirmDialog(context),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.secDangerText,
                side: const BorderSide(
                  color: AppColors.secDangerText,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: isWiping
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.secDangerText,
                        ),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/ic_sec_trash_wipe.svg',
                          width: 20,
                          height: 20,
                          colorFilter: const ColorFilter.mode(
                            AppColors.secDangerText,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            'Xóa Toàn Bộ Dữ Liệu Trên Thiết Bị',
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secDangerText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
