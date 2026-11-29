import 'package:flutter/material.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../routes/app_routes.dart';
import '../../viewmodel/paywall_state.dart';

class VaultProActiveDashboard extends StatelessWidget {
  const VaultProActiveDashboard({
    super.key,
    required this.state,
    required this.onChangePlanTap,
    required this.onResetForTesting,
  });

  final PaywallState state;
  final VoidCallback onChangePlanTap;
  final VoidCallback onResetForTesting;

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Hôm nay';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final plan = state.activePlan ?? state.selectedPlan;
    final holderName = AppSessionNotifier.instance.fullName?.trim();
    final displayHolder = (holderName != null && holderName.isNotEmpty)
        ? holderName
        : 'Chủ Sổ Tay Y Tế';
    final expiryText = plan == PlanType.lifetime
        ? 'Vĩnh viễn (Trọn đời)'
        : _formatDate(
            state.expiresAt ?? DateTime.now().add(const Duration(days: 365)),
          );
    final activatedText = _formatDate(state.activatedAt ?? DateTime.now());
    final txCode = state.transactionCode ?? 'VP-ACTIVE-PRO';
    final method = state.paymentMethod ?? 'Apple Pay (Sandbox)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Clean Membership Status Card (No gradient / shadow)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.iceAccentCream,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.iceBorderCream,
                    width: 1.5,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'VAULT PRO • ĐANG HOẠT ĐỘNG',
                        textAlign: TextAlign.left,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                plan.title,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  color: AppColors.iceTextNavy,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Chủ thẻ: $displayHolder',
                textAlign: TextAlign.left,
                style: const TextStyle(
                  color: AppColors.iceTextSlate,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Hiệu lực đến: $expiryText',
                textAlign: TextAlign.left,
                style: const TextStyle(
                  color: AppColors.iceTextNavy,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => _showTransactionDetailSheet(
                    context,
                    planTitle: plan.title,
                    holder: displayHolder,
                    txCode: txCode,
                    method: method,
                    activatedText: activatedText,
                    expiryText: expiryText,
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.receipt_long_rounded, size: 20),
                  label: const Text(
                    'Xem biên lai giao dịch',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppLayoutTokens.sectionGap),

        // Unlocked Pro Features Hub
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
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
                    '5 Đặc Quyền Đã Mở Khóa',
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
                      color: AppColors.reportTealSoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.reportTeal,
                        width: 1.5,
                      ),
                    ),
                    child: const Text(
                      '5/5 ACTIVE',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.reportTeal,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Chạm vào từng tính năng bên dưới để trải nghiệm ngay:',
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.iceTextSlate,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              _UnlockedPerkTile(
                icon: Icons.family_restroom_rounded,
                title: 'Đa hồ sơ gia đình không giới hạn',
                subtitle: 'Quản lý hồ sơ bố mẹ, con nhỏ trên cùng tài khoản',
                onTap: () => Navigator.of(context).pushReplacementNamed(
                  AppRoutes.profile,
                ),
              ),
              _UnlockedPerkTile(
                icon: Icons.document_scanner_rounded,
                title: 'AI Medical OCR không giới hạn',
                subtitle: 'Quét tự động đơn thuốc & phiếu xét nghiệm',
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.documents,
                ),
              ),
              _UnlockedPerkTile(
                icon: Icons.picture_as_pdf_rounded,
                title: 'Xuất Bệnh án PDF A4 chuẩn y khoa',
                subtitle: 'In hoặc gửi báo cáo sinh hiệu cho bác sĩ',
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.vitalReports,
                ),
              ),
              _UnlockedPerkTile(
                icon: Icons.cloud_done_rounded,
                title: 'Đồng bộ đám mây 2 chiều & Sao lưu AES-256',
                subtitle: 'Tự động đồng bộ Supabase & xuất file mã hóa',
                onTap: () => Navigator.of(context).pushReplacementNamed(
                  AppRoutes.securitySettings,
                ),
              ),
              _UnlockedPerkTile(
                icon: Icons.medical_information_rounded,
                title: 'Thẻ Y Tế Khẩn Cấp ICE & Mã QR Bác Sĩ',
                subtitle: 'Truy cập nhanh nhóm máu, dị ứng khi cấp cứu',
                isLast: true,
                onTap: () => Navigator.of(context).pushReplacementNamed(
                  AppRoutes.emergencyCard,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Plan Management & Test Reset Card (Stacked Column for 360px)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.science_outlined,
                    size: 22,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Quản Lý Gói & Công Cụ Kiểm Thử',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Bạn có thể chuyển sang gói cước khác hoặc đặt lại về Gói Free để kiểm thử quy trình thanh toán từ đầu.',
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  height: 1.45,
                  color: AppColors.iceTextSlate,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: state.isProcessing ? null : onChangePlanTap,
                  icon: const Icon(Icons.swap_horiz_rounded, size: 22),
                  label: const Text(
                    'Đổi sang gói cước khác',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: state.isProcessing ? null : onResetForTesting,
                  icon: const Icon(Icons.restart_alt_rounded, size: 22),
                  label: const Text(
                    'Reset về Free',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.error,
                    side: const BorderSide(
                      color: AppColors.error,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showTransactionDetailSheet(
    BuildContext context, {
    required String planTitle,
    required String holder,
    required String txCode,
    required String method,
    required String activatedText,
    required String expiryText,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.iceBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Text(
                        'Chi tiết gói đăng ký Vault Pro',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded, size: 20),
                      label: const Text(
                        'Đóng',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.surfaceLight,
                        foregroundColor: AppColors.iceTextNavy,
                        minimumSize: const Size(92, 48),
                        side: const BorderSide(
                          color: AppColors.checkboxBorder,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CleanCard(
                  child: Column(
                    children: [
                      KeyValueRow(label: 'Gói kích hoạt', value: planTitle),
                      KeyValueRow(label: 'Chủ thẻ', value: holder),
                      KeyValueRow(label: 'Mã giao dịch', value: txCode),
                      KeyValueRow(label: 'Phương thức', value: method),
                      KeyValueRow(label: 'Ngày kích hoạt', value: activatedText),
                      KeyValueRow(
                        label: 'Hiệu lực đến',
                        value: expiryText,
                        valueColor: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UnlockedPerkTile extends StatelessWidget {
  const _UnlockedPerkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Material(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.reportTealSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.reportTeal,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: AppColors.reportTeal,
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
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
