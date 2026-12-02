import 'package:flutter/material.dart';
import '../../../../core/services/user_session_manager.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../viewmodel/paywall_state.dart';
import '../viewmodel/paywall_viewmodel.dart';
import 'widgets/account_linking_card.dart';
import 'widgets/paywall_header.dart';
import 'widgets/trust_assurances_row.dart';
import 'widgets/vault_brand_hero.dart';
import 'widgets/vault_cta_button.dart';
import 'widgets/vault_features_checklist.dart';
import 'widgets/vault_pricing_selector.dart';
import 'widgets/vault_pro_active_dashboard.dart';
import 'widgets/vault_pro_payment_sheet.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  late final PaywallViewModel _viewModel;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _viewModel = PaywallViewModel();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _onStartTrial([PlanType? overridePlan]) {
    final plan = overridePlan ?? _viewModel.state.selectedPlan;
    VaultProPaymentSheet.show(
      context,
      selectedPlan: plan,
      viewModel: _viewModel,
      onSuccess: () {
        _scrollToTop();
        _showSnack(
          'Chúc mừng bạn đã nâng cấp thành công ${plan.title}! Đã chuyển sang giao diện Vault Pro.',
        );
      },
    );
  }

  void _onChangePlanWhenActive() {
    final current =
        _viewModel.state.activePlan ?? _viewModel.state.selectedPlan;
    final nextPlan = switch (current) {
      PlanType.monthly => PlanType.yearly,
      PlanType.yearly => PlanType.lifetime,
      PlanType.lifetime => PlanType.yearly,
    };
    _viewModel.selectPlan(nextPlan);
    _onStartTrial(nextPlan);
  }

  Future<void> _confirmResetProForTesting() async {
    final confirmed = await showDialog<bool>(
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
        title: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PastelIconBadge(
              icon: Icons.warning_amber_rounded,
              iconColor: AppColors.error,
              size: 44,
              iconSize: 24,
              isCircle: true,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Đặt lại về Gói Free?',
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
        content: const Text(
          'Thao tác này sẽ hủy trạng thái Vault Pro giả lập trên máy để bạn kiểm thử lại quy trình thanh toán từ đầu.',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.iceTextNavy,
            height: 1.45,
          ),
        ),
        actions: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.iceBackground,
                      foregroundColor: AppColors.iceTextNavy,
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Không, giữ lại',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text(
                      'Reset về Free',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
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
    if (confirmed == true && mounted) {
      await _viewModel.resetProForTesting();
      if (mounted) {
        _scrollToTop();
        _showSnack(
          'Đã quay về giao diện Gói Free. Bạn có thể test thanh toán lại!',
        );
      }
    }
  }

  Future<void> _onRestorePurchases() async {
    final success = await _viewModel.restorePurchases();
    if (success) {
      _showSnack('Đã khôi phục thành công gói đăng ký Vault Pro!');
    } else {
      _showSnack('Không tìm thấy thông tin đăng ký hợp lệ.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final state = _viewModel.state;

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: PaywallHeader(
                  onBack: () => Navigator.of(context).maybePop(),
                  onProfileTap: () {
                    final activeName =
                        AppSessionNotifier.instance.fullName?.trim();
                    final displayName =
                        (activeName != null && activeName.isNotEmpty)
                            ? activeName
                            : 'Hồ sơ hiện tại';
                    final tierLabel =
                        state.isPro ? 'Gói Vault Pro' : 'Gói Free';
                    _showSnack('Tài khoản: $displayName ($tierLabel)');
                  },
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppLayoutTokens.screenPadding,
                  16,
                  AppLayoutTokens.screenPadding,
                  32 + bottomPadding,
                ),
                sliver: state.isPro
                    ? SliverList.list(
                        children: [
                          VaultProActiveDashboard(
                            key: const ValueKey('pro_active_view'),
                            state: state,
                            onChangePlanTap: _onChangePlanWhenActive,
                            onResetForTesting: _confirmResetProForTesting,
                          ),
                        ],
                      )
                    : SliverList.list(
                        children: [
                          const VaultBrandHero(),
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          const VaultFeaturesChecklist(),
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          SectionContainer(
                            title: 'Chọn gói đăng ký',
                            subtitle:
                                'Linh hoạt theo nhu cầu cá nhân & gia đình',
                            bottomSpacing: 24,
                            child: VaultPricingSelector(
                              selectedPlan: state.selectedPlan,
                              onSelectPlan: _viewModel.selectPlan,
                            ),
                          ),
                          VaultCtaButton(
                            onStartTrial: () => _onStartTrial(),
                            isProcessing: state.isProcessing,
                          ),
                          const SizedBox(height: AppLayoutTokens.sectionGap),
                          AccountLinkingCard(
                            linkedProvider: state.linkedProvider,
                            onLinkGoogle: () async {
                              final ok =
                                  await _viewModel.linkAccount('Google');
                              if (mounted &&
                                  _viewModel.state.feedbackMessage != null) {
                                _showSnack(
                                  ok
                                      ? 'Đã liên kết Google Account thành công!'
                                      : _viewModel.state.feedbackMessage!,
                                );
                              }
                            },
                            onLinkApple: () async {
                              final ok = await _viewModel.linkAccount('Apple');
                              if (mounted &&
                                  _viewModel.state.feedbackMessage != null) {
                                _showSnack(
                                  ok
                                      ? 'Đã liên kết Apple ID thành công!'
                                      : _viewModel.state.feedbackMessage!,
                                );
                              }
                            },
                            onLinkPhone: () async {
                              final ok = await _viewModel.linkAccount('Phone');
                              if (mounted &&
                                  _viewModel.state.feedbackMessage != null) {
                                _showSnack(
                                  ok
                                      ? 'Đã xác thực OTP Số điện thoại thành công!'
                                      : _viewModel.state.feedbackMessage!,
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          const TrustAssurancesRow(),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: TextButton.icon(
                              onPressed: state.isProcessing
                                  ? null
                                  : _onRestorePurchases,
                              icon: const Icon(
                                Icons.restore_rounded,
                                size: 20,
                                color: AppColors.heroBlueStart,
                              ),
                              label: const Text(
                                'Khôi phục giao dịch mua trước đây',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.heroBlueStart,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.tonalBlueBg,
                                foregroundColor: AppColors.heroBlueStart,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
