import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';

class AccountLinkingCard extends StatefulWidget {
  const AccountLinkingCard({
    super.key,
    required this.onLinkGoogle,
    required this.onLinkApple,
    required this.onLinkPhone,
    this.linkedProvider,
  });

  final VoidCallback onLinkGoogle;
  final VoidCallback onLinkApple;
  final VoidCallback onLinkPhone;
  final String? linkedProvider;

  @override
  State<AccountLinkingCard> createState() => _AccountLinkingCardState();
}

class _AccountLinkingCardState extends State<AccountLinkingCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final linked = widget.linkedProvider;
    final hasLinked = linked != null && linked.isNotEmpty;

    return CleanCard(
      backgroundColor: AppColors.surfaceLight,
      borderColor: AppColors.checkboxBorder,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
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
                      'assets/icons/ic_vault_account_link.svg',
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
                        const Text(
                          'Liên Kết Tài Khoản Bảo Mật',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hasLinked
                              ? 'Đã kết nối $linked • Sao lưu tự động'
                              : 'Sao lưu hồ sơ offline khi đổi thiết bị',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: hasLinked
                                ? AppColors.reportTeal
                                : AppColors.iceTextSlate,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      Text(
                        _isExpanded ? 'Thu gọn' : 'Mở',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            const SizedBox(height: 16),
            _SocialLinkButton(
              iconAsset: 'assets/icons/ic_vault_google.svg',
              label: linked == 'Google'
                  ? 'Đã kết nối Google'
                  : 'Liên kết tài khoản Google',
              isLinked: linked == 'Google',
              onTap: widget.onLinkGoogle,
            ),
            const SizedBox(height: 12),
            _SocialLinkButton(
              iconAsset: 'assets/icons/ic_vault_apple.svg',
              label: linked == 'Apple'
                  ? 'Đã kết nối Apple ID'
                  : 'Liên kết Apple ID',
              isLinked: linked == 'Apple',
              onTap: widget.onLinkApple,
            ),
            const SizedBox(height: 12),
            _SocialLinkButton(
              iconAsset: 'assets/icons/ic_vault_phone.svg',
              label: linked == 'Phone'
                  ? 'Đã xác thực OTP (+84)'
                  : 'Sử dụng Số Điện Thoại (SMS OTP)',
              isLinked: linked == 'Phone',
              tintPrimary: true,
              onTap: widget.onLinkPhone,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: SvgPicture.asset(
                    'assets/icons/ic_vault_iso_shield.svg',
                    width: 16,
                    height: 18,
                    colorFilter: const ColorFilter.mode(
                      AppColors.iceTextSlate,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Tuân thủ tiêu chuẩn bảo mật dữ liệu y tế ISO 27799',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextSlate,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SocialLinkButton extends StatelessWidget {
  const _SocialLinkButton({
    required this.iconAsset,
    required this.label,
    required this.onTap,
    this.isLinked = false,
    this.tintPrimary = false,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onTap;
  final bool isLinked;
  final bool tintPrimary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor:
              isLinked ? AppColors.reportTealSoft : AppColors.surfaceLight,
          foregroundColor:
              isLinked ? AppColors.reportTeal : AppColors.iceTextNavy,
          side: BorderSide(
            color:
                isLinked ? AppColors.reportTeal : AppColors.checkboxBorder,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 18,
              height: 18,
              colorFilter: tintPrimary
                  ? const ColorFilter.mode(
                      AppColors.primary,
                      BlendMode.srcIn,
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isLinked
                      ? AppColors.reportTeal
                      : AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
