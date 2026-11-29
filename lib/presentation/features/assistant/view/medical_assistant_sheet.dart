import 'package:flutter/material.dart';
import '../../../../core/services/medical_assistant_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../viewmodel/medical_assistant_state.dart';
import '../viewmodel/medical_assistant_viewmodel.dart';

class MedicalAssistantSheet extends StatefulWidget {
  final ValueChanged<int>? onSwitchMainTab;
  final MedicalAssistantViewModel? viewModel;

  const MedicalAssistantSheet({
    super.key,
    this.onSwitchMainTab,
    this.viewModel,
  });

  static Future<void> show(
    BuildContext context, {
    ValueChanged<int>? onSwitchMainTab,
    MedicalAssistantViewModel? viewModel,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MedicalAssistantSheet(
        onSwitchMainTab: onSwitchMainTab,
        viewModel: viewModel,
      ),
    );
  }

  @override
  State<MedicalAssistantSheet> createState() => _MedicalAssistantSheetState();
}

class _MedicalAssistantSheetState extends State<MedicalAssistantSheet> {
  late final MedicalAssistantViewModel _viewModel;
  late final bool _ownsViewModel;
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const List<({String label, String prompt})> _quickPrompts = [
    (
      label: '📊 Số lượng bệnh án',
      prompt: 'Thống kê số lượng bệnh án của tôi',
    ),
    (
      label: '💊 Đơn thuốc đang uống',
      prompt: 'Đơn thuốc đang uống của tôi gồm những gì?',
    ),
    (
      label: '👤 Thông tin & Dị ứng',
      prompt:
          'Cho xem thông tin cá nhân, nhóm máu và dị ứng của chủ tài khoản',
    ),
    (
      label: '❤️ Chỉ số sinh hiệu',
      prompt: 'Chỉ số huyết áp và nhịp tim gần nhất của tôi',
    ),
    (
      label: '🩺 Tham khảo triệu chứng',
      prompt:
          'Mình bị sốt nhẹ kèm đau họng và mệt mỏi 2 ngày nay thì có thể liên quan đến gì?',
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel!;
      _ownsViewModel = false;
    } else {
      _viewModel = MedicalAssistantViewModel();
      _ownsViewModel = true;
    }
    _viewModel.addListener(_scrollToBottomSoon);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_scrollToBottomSoon);
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottomSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _handleSend([String? presetPrompt]) async {
    final text = (presetPrompt ?? _inputController.text).trim();
    if (text.isEmpty) return;
    if (presetPrompt == null) {
      _inputController.clear();
    }
    FocusScope.of(context).unfocus();
    await _viewModel.sendMessage(text);
  }

  Future<void> _confirmClearChat() async {
    final confirmed = await SeniorConfirmDialog.show(
      context,
      title: 'Xóa lịch sử hội thoại?',
      message:
          'Bạn có chắc muốn xóa toàn bộ nội dung trò chuyện hiện tại để bắt đầu mới không?',
      cancelLabel: 'Không, giữ lại',
      confirmLabel: 'Có, xóa đi',
    );
    if (confirmed && mounted) {
      _viewModel.clearChat();
    }
  }

  void _handleQuickRoute(AssistantQuickRoute route) {
    Navigator.of(context).pop();
    switch (route) {
      case AssistantQuickRoute.timeline:
        if (widget.onSwitchMainTab != null) {
          widget.onSwitchMainTab!(1);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRoutes.timeline);
        }
        break;
      case AssistantQuickRoute.prescriptions:
        if (widget.onSwitchMainTab != null) {
          widget.onSwitchMainTab!(2);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRoutes.prescriptions);
        }
        break;
      case AssistantQuickRoute.profile:
        if (widget.onSwitchMainTab != null) {
          widget.onSwitchMainTab!(3);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRoutes.profile);
        }
        break;
      case AssistantQuickRoute.documents:
        Navigator.of(context).pushNamed(AppRoutes.documents);
        break;
      case AssistantQuickRoute.vitalReports:
        Navigator.of(context).pushNamed(AppRoutes.vitalReports);
        break;
    }
  }

  Future<void> _showGeminiConfigDialog(MedicalAssistantState state) async {
    final currentKey = await _viewModel.getSavedApiKey();
    if (!mounted) return;
    final keyCtrl = TextEditingController(text: currentKey);
    String selectedModel = MedicalAssistantService.supportedModels
            .contains(state.selectedModel)
        ? state.selectedModel
        : MedicalAssistantService.supportedModels.first;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfaceLight,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
          ),
          title: const Text(
            'Cấu hình Trợ lý Gemini AI',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nhập Gemini API Key để phân tích triệu chứng bằng AI (ẩn danh thông tin định danh cá nhân).',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextSlate,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Gemini API Key',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: keyCtrl,
                  obscureText: true,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextNavy,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Dán API Key vào đây...',
                    hintStyle: const TextStyle(
                      fontSize: 16,
                      color: AppColors.iceTextSlate,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceLight,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.checkboxBorder,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Mô hình AI',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedModel,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextNavy,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.surfaceLight,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.checkboxBorder,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: MedicalAssistantService.supportedModels
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                            m,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.iceTextNavy,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedModel = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SeniorActionButton(
                  label: 'Lưu cấu hình',
                  icon: Icons.check_circle_rounded,
                  variant: SeniorButtonVariant.primary,
                  onPressed: () async {
                    await _viewModel.updateGeminiConfig(
                      apiKey: keyCtrl.text,
                      model: selectedModel,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 12),
                SeniorActionButton(
                  label: 'Hủy',
                  icon: Icons.close_rounded,
                  variant: SeniorButtonVariant.secondaryOutline,
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    final safeBottom = media.padding.bottom;
    final sheetHeight = (media.size.height * 0.90).clamp(440.0, 840.0);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: sheetHeight,
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.iceBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(
              top: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
            ),
          ),
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final state = _viewModel.state;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.checkboxBorder,
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.iceAccentCream,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.iceBorderCream,
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.health_and_safety_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Trợ Lý Sổ Tay Y Tế',
                                    textAlign: TextAlign.left,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.iceTextNavy,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    state.hasGeminiKey
                                        ? 'Hồ sơ: ${state.activeMemberName} • Gemini AI'
                                        : 'Hồ sơ: ${state.activeMemberName} • Offline',
                                    textAlign: TextAlign.left,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.iceTextSlate,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _HeaderActionBtn(
                                icon: Icons.vpn_key_outlined,
                                label: 'Khóa AI',
                                color: state.hasGeminiKey
                                    ? AppColors.reportTeal
                                    : AppColors.iceTextNavy,
                                onTap: () => _showGeminiConfigDialog(state),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _HeaderActionBtn(
                                icon: Icons.delete_outline_rounded,
                                label: 'Xóa chat',
                                color: AppColors.iceDangerText,
                                onTap:
                                    state.isLoading ? null : _confirmClearChat,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _HeaderActionBtn(
                                icon: Icons.close_rounded,
                                label: 'Đóng',
                                color: AppColors.iceTextNavy,
                                onTap: () => Navigator.of(context).pop(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Medical Disclaimer Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppLayoutTokens.screenPadding,
                      vertical: 8,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.iceAllergyBg,
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.iceAllergyBorder,
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.iceCriticalBadge,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Lưu ý: Tham khảo triệu chứng không phải chẩn đoán xác định và không thay thế ý kiến bác sĩ.',
                            textAlign: TextAlign.left,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: AppColors.iceTextNavy,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Messages list
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount:
                          state.messages.length + (state.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == state.messages.length) {
                          return const _TypingIndicatorBubble();
                        }
                        final msg = state.messages[index];
                        return _MessageBubble(
                          message: msg,
                          onQuickRouteTap: msg.suggestedRoute != null
                              ? () => _handleQuickRoute(msg.suggestedRoute!)
                              : null,
                        );
                      },
                    ),
                  ),

                  // Quick Prompt Chips
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: AppLayoutTokens.horizontalScreenPadding,
                      itemCount: _quickPrompts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = _quickPrompts[index];
                        return Material(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: state.isLoading
                                ? null
                                : () => _handleSend(item.prompt),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                item.label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Input Bar
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      12 + (bottomInset > 0 ? 0 : safeBottom),
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceLight,
                      border: Border(
                        top: BorderSide(
                          color: AppColors.checkboxBorder,
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            textInputAction: TextInputAction.send,
                            minLines: 1,
                            maxLines: 3,
                            onSubmitted: (_) => _handleSend(),
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.iceTextNavy,
                              height: 1.4,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Nhập câu hỏi hoặc triệu chứng...',
                              hintStyle: const TextStyle(
                                fontSize: 15,
                                color: AppColors.iceTextSlate,
                              ),
                              filled: true,
                              fillColor: AppColors.iceBackground,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.checkboxBorder,
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: state.isLoading
                              ? AppColors.checkboxBorder
                              : AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: state.isLoading ? null : () => _handleSend(),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: 52,
                                minWidth: 84,
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.send_rounded,
                                      size: 20,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Gửi',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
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
        ),
      ),
    );
  }
}

class _HeaderActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _HeaderActionBtn({
    required this.icon,
    required this.label,
    required this.color,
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
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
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

class _MessageBubble extends StatelessWidget {
  final AssistantChatMessage message;
  final VoidCallback? onQuickRouteTap;

  const _MessageBubble({
    required this.message,
    this.onQuickRouteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isUser)
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text(
                'Câu hỏi của bạn',
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
            )
          else if (message.source != null) ...[
            _SourceBadge(source: message.source!),
            const SizedBox(height: 6),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isUser ? AppColors.iceAccentCream : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isUser ? AppColors.primary : AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FormattedMessageText(
                  text: message.text,
                  isUser: isUser,
                ),
                if (!isUser &&
                    onQuickRouteTap != null &&
                    message.suggestedRouteLabel != null) ...[
                  const SizedBox(height: 12),
                  Material(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: onQuickRouteTap,
                      borderRadius: BorderRadius.circular(12),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  message.suggestedRouteLabel!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  final AssistantReplySource source;

  const _SourceBadge({required this.source});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg, border, icon) = switch (source) {
      AssistantReplySource.localDatabase => (
          'Dữ liệu Sổ Tay (Offline)',
          AppColors.reportTealSoft,
          AppColors.reportTeal,
          AppColors.reportTeal,
          Icons.folder_special_rounded,
        ),
      AssistantReplySource.geminiAi => (
          'Tham khảo AI (Gemini)',
          AppColors.iceAccentCream,
          AppColors.primary,
          AppColors.iceBorderCream,
          Icons.auto_awesome_rounded,
        ),
      AssistantReplySource.localSymptomFallback => (
          'Hướng dẫn Tham khảo An toàn',
          AppColors.iceAllergyBg,
          AppColors.iceCriticalBadge,
          AppColors.iceAllergyBorder,
          Icons.shield_outlined,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.left,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: fg,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hiển thị văn bản có hỗ trợ in đậm `**...**` cỡ chữ 16px rõ nét, căn lề trái.
class _FormattedMessageText extends StatelessWidget {
  final String text;
  final bool isUser;

  const _FormattedMessageText({
    required this.text,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    const baseStyle = TextStyle(
      fontSize: 16,
      height: 1.45,
      color: AppColors.iceTextNavy,
    );
    final boldStyle = baseStyle.copyWith(fontWeight: FontWeight.w700);
    final italicStyle = baseStyle.copyWith(fontStyle: FontStyle.italic);

    final cleaned = text
        .replaceAllMapped(
          RegExp(r'^#{1,4}\s+', multiLine: true),
          (_) => '',
        )
        .replaceAllMapped(
          RegExp(r'^\s*[\*\-]\s+', multiLine: true),
          (_) => '• ',
        );

    final spans = <TextSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*|\*([^\*\n]+)\*|_([^_\n]+)_');
    int lastEnd = 0;

    for (final match in regex.allMatches(cleaned)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: cleaned.substring(lastEnd, match.start)));
      }
      if (match.group(1) != null) {
        spans.add(TextSpan(text: match.group(1), style: boldStyle));
      } else if (match.group(2) != null) {
        spans.add(TextSpan(text: match.group(2), style: italicStyle));
      } else if (match.group(3) != null) {
        spans.add(TextSpan(text: match.group(3), style: italicStyle));
      }
      lastEnd = match.end;
    }
    if (lastEnd < cleaned.length) {
      spans.add(TextSpan(text: cleaned.substring(lastEnd)));
    }

    return RichText(
      textAlign: TextAlign.left,
      text: TextSpan(style: baseStyle, children: spans),
    );
  }
}

class _TypingIndicatorBubble extends StatelessWidget {
  const _TypingIndicatorBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.checkboxBorder, width: 1.5),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 12),
            Flexible(
              child: Text(
                'Trợ lý đang tổng hợp thông tin...',
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.iceTextSlate,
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
