import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';

class VaultFeaturesChecklist extends StatelessWidget {
  const VaultFeaturesChecklist({super.key});

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      backgroundColor: AppColors.surfaceLight,
      borderColor: AppColors.checkboxBorder,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              const Text(
                'Đặc quyền Sổ Tay Y Tế Pro',
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.iceAccentCream,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.iceBorderCream,
                    width: 1.5,
                  ),
                ),
                child: const Text(
                  '5 TÍNH NĂNG MỞ KHÓA',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _FeatureItem(
            iconAsset: 'assets/icons/ic_vault_feat_family.svg',
            title: 'Đa hồ sơ gia đình không giới hạn',
            description: 'Lập hồ sơ riêng cho con nhỏ, bố mẹ & ông bà.',
          ),
          const SizedBox(height: 16),
          const _FeatureItem(
            iconAsset: 'assets/icons/ic_vault_feat_cloud.svg',
            title: 'Đồng bộ đám mây 2 chiều tự động',
            description: 'Mã hóa AES-256 đầu cuối, an toàn khi đổi máy.',
          ),
          const SizedBox(height: 16),
          const _FeatureItem(
            iconAsset: 'assets/icons/ic_vault_feat_ocr.svg',
            title: 'AI Medical OCR không giới hạn',
            description: 'Quét tự động đơn thuốc & xét nghiệm trong 3 giây.',
          ),
          const SizedBox(height: 16),
          const _FeatureItem(
            iconAsset: 'assets/icons/ic_vault_feat_pdf.svg',
            title: 'Xuất Bệnh án PDF A4 chuẩn y khoa',
            description: 'Bản tóm tắt lâm sàng trình bác sĩ & bảo hiểm.',
          ),
          const SizedBox(height: 16),
          const _FeatureItem(
            iconAsset: 'assets/icons/ic_vault_feat_ice.svg',
            title: 'Thẻ Cấp Cứu ICE ngoài màn hình khóa',
            description: 'Hiển thị nhóm máu & dị ứng thuốc khẩn cấp 24/7.',
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.iconAsset,
    required this.title,
    required this.description,
  });

  final String iconAsset;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.iceAccentCream,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.iceBorderCream,
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: SvgPicture.asset(
            iconAsset,
            width: 20,
            height: 20,
            colorFilter: const ColorFilter.mode(
              AppColors.primary,
              BlendMode.srcIn,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                textAlign: TextAlign.left,
                style: const TextStyle(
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
