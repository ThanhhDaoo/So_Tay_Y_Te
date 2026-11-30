import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class TrustAssurancesRow extends StatelessWidget {
  const TrustAssurancesRow({super.key});

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            Expanded(
              child: _TrustAssuranceTile(
                iconAsset: 'assets/icons/ic_vault_doctor_seal.svg',
                text: 'Bảo chứng bác sĩ & chuẩn y khoa lâm sàng',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _TrustAssuranceTile(
                iconAsset: 'assets/icons/ic_vault_realtime_backup.svg',
                text: 'Sao lưu tự động theo thời gian thực',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrustAssuranceTile extends StatelessWidget {
  const _TrustAssuranceTile({
    required this.iconAsset,
    required this.text,
  });

  final String iconAsset;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PastelIconBadge(
            svgAsset: iconAsset,
            iconColor: AppColors.primary,
            backgroundColor: AppColors.iceAccentCream,
            size: 44,
            iconSize: 20,
          ),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
