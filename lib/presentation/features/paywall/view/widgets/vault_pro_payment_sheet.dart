import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/clinical_qr_code_widget.dart';
import '../../../../../data/datasources/local/app_preferences_datasource.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';
import '../../viewmodel/paywall_state.dart';
import '../../viewmodel/paywall_viewmodel.dart';

class VaultProPaymentSheet extends StatefulWidget {
  final PlanType selectedPlan;
  final VoidCallback onSuccess;
  final PaywallViewModel? viewModel;

  const VaultProPaymentSheet({
    super.key,
    required this.selectedPlan,
    required this.onSuccess,
    this.viewModel,
  });

  static void show(
    BuildContext context, {
    required PlanType selectedPlan,
    required VoidCallback onSuccess,
    PaywallViewModel? viewModel,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VaultProPaymentSheet(
        selectedPlan: selectedPlan,
        onSuccess: onSuccess,
        viewModel: viewModel,
      ),
    );
  }

  @override
  State<VaultProPaymentSheet> createState() => _VaultProPaymentSheetState();
}

class _VaultProPaymentSheetState extends State<VaultProPaymentSheet> {
  int _selectedMethod = 0; // 0: Apple Pay, 1: Visa/Master, 2: Momo, 3: VietQR
  bool _isProcessing = false;
  int _processingStage = 0;
  String? _errorMessage;

  bool get _isFlutterTest =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  String get _selectedMethodLabel {
    switch (_selectedMethod) {
      case 0:
        return 'Apple Pay (Sandbox)';
      case 1:
        return 'Visa / Mastercard (••4242)';
      case 2:
        return 'Ví MoMo (QR Sandbox)';
      case 3:
        return 'Chuyển khoản VietQR';
      default:
        return 'Apple Pay';
    }
  }

  Future<void> _confirmPayment() async {
    setState(() {
      _isProcessing = true;
      _processingStage = 1;
      _errorMessage = null;
    });

    if (!_isFlutterTest) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() => _processingStage = 2);
    }

    bool ok = true;
    if (widget.viewModel != null) {
      ok = await widget.viewModel!.subscribeToPlan(
        widget.selectedPlan,
        paymentMethod: _selectedMethodLabel,
      );
    } else {
      if (sl.isRegistered<AppPreferencesDataSource>()) {
        final prefs = sl<AppPreferencesDataSource>();
        await prefs.setProStatus(true);
        await prefs.saveProSubscriptionInfo(
          planId: widget.selectedPlan.id,
          paymentMethod: _selectedMethodLabel,
          transactionCode: 'VP-DEMO-8899',
          activatedAt: DateTime.now(),
        );
      }
      AppSessionNotifier.instance.setProStatus(
        true,
        planTitle: widget.selectedPlan.title,
      );
    }

    if (!mounted) return;

    if (!ok) {
      setState(() {
        _isProcessing = false;
        _processingStage = 0;
        _errorMessage = widget.viewModel?.state.feedbackMessage ??
            'Giao dịch chưa hoàn tất. Vui lòng thử lại.';
      });
      return;
    }

    if (!_isFlutterTest) {
      setState(() => _processingStage = 3);
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
    }

    setState(() {
      _isProcessing = false;
      _processingStage = 0;
    });
    Navigator.pop(context);
    widget.onSuccess();
  }

  String get _processingLabel {
    switch (_processingStage) {
      case 1:
        return 'Đang kết nối cổng thanh toán...';
      case 2:
        return 'Đang xác thực & kích hoạt Vault Pro...';
      case 3:
        return 'Thanh toán thành công! Đang mở Vault Pro...';
      default:
        return 'Đang xử lý...';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.90;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.iceBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          border: Border(
            top: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          AppLayoutTokens.screenPadding,
          16,
          AppLayoutTokens.screenPadding,
          16 + bottomPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Xác Nhận Đăng Ký Vault Pro',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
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
                          'TEST MODE (0Đ THẬT)',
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
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed:
                      _isProcessing ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  label: const Text(
                    'Đóng',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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

            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Plan details summary
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.selectedPlan.title,
                            textAlign: TextAlign.left,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.iceTextNavy,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.selectedPlan.price,
                            textAlign: TextAlign.left,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                              fontFeatures: [FontFeature.tabularFigures()],
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.selectedPlan == PlanType.lifetime
                                ? 'Mở khóa vĩnh viễn • Không gia hạn lại'
                                : 'Dùng thử miễn phí 7 ngày đầu • ${widget.selectedPlan.subtext}',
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
                    const SizedBox(height: 16),

                    const Text(
                      'Chọn Phương Thức Thanh Toán (Giả lập)',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildMethodItem(
                      0,
                      'Apple Pay',
                      Icons.apple,
                      'Xác thực nhanh bằng Face ID / Touch ID (Sandbox)',
                    ),
                    _buildMethodItem(
                      1,
                      'Thẻ Tín Dụng / Ghi Nợ (Visa, Mastercard)',
                      Icons.credit_card,
                      'Thẻ test mặc định •••• 4242',
                    ),
                    _buildMethodItem(
                      2,
                      'Ví Điện Tử MoMo',
                      Icons.account_balance_wallet,
                      'Hiển thị mã QR MoMo giả lập',
                    ),
                    _buildMethodItem(
                      3,
                      'Chuyển Khoản Ngân Hàng (VietQR)',
                      Icons.qr_code_scanner,
                      'Hiển thị mã QR ngân hàng tự động kích hoạt',
                    ),

                    const SizedBox(height: 8),
                    _buildMethodSimulationPreview(),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.iceDangerBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.error,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 20,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                textAlign: TextAlign.left,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.error,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Pinned Submit CTA (Only Primary CTA on this sheet)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _confirmPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _processingStage == 3
                      ? AppColors.success
                      : AppColors.primary,
                  disabledBackgroundColor: _processingStage == 3
                      ? AppColors.success
                      : AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isProcessing
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_processingStage == 3)
                            const Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 22,
                            )
                          else
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              _processingLabel,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lock_rounded, size: 20),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              widget.selectedPlan == PlanType.lifetime
                                  ? 'Thanh Toán & Mở Khóa Ngay (${widget.selectedPlan.price})'
                                  : 'Kích Hoạt Dùng Thử 7 Ngày (0đ)',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Chế độ kiểm thử giả lập (0đ thật) • Có thể hủy & reset bất cứ lúc nào.',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodSimulationPreview() {
    if (_selectedMethod == 2 || _selectedMethod == 3) {
      final isMomo = _selectedMethod == 2;
      final qrData =
          'SOTAYYTE|PLAN:${widget.selectedPlan.id}|PRICE:${widget.selectedPlan.price}|METHOD:${isMomo ? "MOMO" : "VIETQR"}';
      return Container(
        width: double.infinity,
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
              isMomo ? 'Mã QR MoMo Giả Lập' : 'Mã VietQR Giả Lập',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ClinicalQrCodeWidget(
                data: qrData,
                size: 112,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Nội dung: SOTAY ${widget.selectedPlan.id.toUpperCase()}\nSố tiền: ${widget.selectedPlan.price}',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: AppColors.iceTextNavy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Bấm nút bên dưới để giả lập đã chuyển khoản thành công.',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.reportTeal,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    if (_selectedMethod == 1) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.checkboxBorder, width: 1.5),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.verified_user_outlined,
              size: 22,
              color: AppColors.primary,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Thẻ Sandbox: 4242 •••• •••• 4242 | HSD: 12/29 | Không trừ tiền thật',
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: AppColors.iceTextSlate,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.checkboxBorder, width: 1.5),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.face_retouching_natural,
            size: 22,
            color: AppColors.primary,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Apple Pay Sandbox: Mô phỏng xác thực nhanh, không phát sinh phí trên Apple ID.',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodItem(
    int index,
    String title,
    IconData icon,
    String subtitle,
  ) {
    final isSelected = _selectedMethod == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: isSelected ? AppColors.iceAccentCream : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: _isProcessing
              ? null
              : () => setState(() => _selectedMethod = index),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected ? AppColors.primary : AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color:
                      isSelected ? AppColors.primary : AppColors.iceTextSlate,
                  size: 24,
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
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 24,
                  color:
                      isSelected ? AppColors.primary : AppColors.iceTextSlate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
