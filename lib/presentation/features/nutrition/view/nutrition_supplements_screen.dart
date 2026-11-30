import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/ocr_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/nutrition_item.dart';
import '../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../viewmodel/nutrition_viewmodel.dart';

/// Trang Dinh dưỡng & Thực phẩm chức năng chuẩn Trợ năng người lớn tuổi (45-70 tuổi):
/// Chia 2 Tab lớn rõ ràng, cuộn mượt bằng ListView, không đổ bóng/gradient,
/// căn lề trái và xác nhận an toàn trước khi xóa thực phẩm chức năng.
class NutritionSupplementsScreen extends StatefulWidget {
  final NutritionViewModel? viewModel;
  final int initialTabIndex;

  const NutritionSupplementsScreen({
    super.key,
    this.viewModel,
    this.initialTabIndex = 0,
  });

  @override
  State<NutritionSupplementsScreen> createState() =>
      _NutritionSupplementsScreenState();
}

class _NutritionSupplementsScreenState
    extends State<NutritionSupplementsScreen> {
  late final NutritionViewModel _viewModel;
  bool _ownsVm = false;
  late int _activeTab;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex.clamp(0, 1);
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel!;
    } else {
      _viewModel = NutritionViewModel();
      _ownsVm = true;
    }
    _viewModel.addListener(_onVmChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onVmChanged);
    if (_ownsVm) _viewModel.dispose();
    super.dispose();
  }

  void _onVmChanged() {
    final msg = _viewModel.feedbackMessage;
    if (msg != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(msg, style: const TextStyle(fontSize: 16)),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      _viewModel.clearFeedback();
    }
  }

  Future<void> _confirmDeleteSupplement(DietarySupplement item) async {
    final confirmed = await SeniorConfirmDialog.show(
      context,
      title: 'Xóa thực phẩm chức năng?',
      message:
          'Bạn có chắc muốn xóa sản phẩm "${item.productName}" khỏi danh sách đang lưu không?',
      cancelLabel: 'Không, giữ lại',
      confirmLabel: 'Có, xóa đi',
    );
    if (confirmed && mounted) {
      await _viewModel.deleteSupplement(item);
    }
  }

  Future<void> _openAddNutritionDialog() async {
    bool isShouldEat = true;
    final foodCtrl = TextEditingController();
    final amountCtrl = TextEditingController(text: '2–3 bữa / tuần');
    final reasonCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          backgroundColor: AppColors.surfaceLight,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Thêm Ghi Chú Ăn Uống',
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
                Row(
                  children: [
                    Expanded(
                      child: _OptionToggleButton(
                        label: 'Nên ăn',
                        icon: Icons.check_circle_outline_rounded,
                        selected: isShouldEat,
                        activeColor: AppColors.reportTeal,
                        activeBg: AppColors.reportTealSoft,
                        onTap: () => setModal(() => isShouldEat = true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _OptionToggleButton(
                        label: 'Nên kiêng',
                        icon: Icons.do_not_disturb_on_outlined,
                        selected: !isShouldEat,
                        activeColor: AppColors.iceDangerText,
                        activeBg: AppColors.iceDangerBg,
                        onTap: () => setModal(() => isShouldEat = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _NutritionInputField(
                  controller: foodCtrl,
                  label: 'Tên thực phẩm / món ăn *',
                  hint: 'VD: Cá hồi hấp, rau cải xanh',
                ),
                const SizedBox(height: 16),
                _NutritionInputField(
                  controller: amountCtrl,
                  label: 'Khẩu phần / Mức độ',
                  hint: 'VD: 2–3 bữa / tuần',
                ),
                const SizedBox(height: 16),
                _NutritionInputField(
                  controller: reasonCtrl,
                  label: 'Công dụng hoặc lý do kiêng',
                  hint: 'VD: Giàu Omega-3 tốt cho tim mạch',
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SeniorActionButton(
                  label: 'Lưu lại',
                  icon: Icons.check_circle_rounded,
                  variant: SeniorButtonVariant.primary,
                  onPressed: () {
                    if (foodCtrl.text.trim().isEmpty) return;
                    Navigator.pop(ctx);
                    _viewModel.addCustomNutritionNote(
                      isShouldEat: isShouldEat,
                      foodName: foodCtrl.text,
                      amount: amountCtrl.text,
                      reason: reasonCtrl.text.trim().isEmpty
                          ? 'Theo dặn dò chế độ dinh dưỡng của bác sĩ.'
                          : reasonCtrl.text,
                    );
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

  Future<void> _openAddSupplementSheet([DietarySupplement? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.productName ?? '');
    final catCtrl =
        TextEditingController(text: existing?.category ?? 'Bổ xương khớp');
    final benefitCtrl = TextEditingController(text: existing?.benefits ?? '');
    final doseCtrl = TextEditingController(text: existing?.dosageGuide ?? '');
    final cautionCtrl =
        TextEditingController(text: existing?.cautionNote ?? '');
    String? imgPath = existing?.imagePath;
    SupplementUsageStatus status =
        existing?.usageStatus ?? SupplementUsageStatus.usingNow;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
          final bottomPad = MediaQuery.paddingOf(ctx).bottom;
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.9,
            ),
            decoration: const BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              boxShadow: AppColors.softCardShadow,
            ),
            padding:
                EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomInset + bottomPad),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          existing != null
                              ? 'Sửa Thực Phẩm Chức Năng'
                              : 'Thêm Thực Phẩm Chức Năng',
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SeniorLabeledIconButton(
                        icon: Icons.close_rounded,
                        label: 'Đóng',
                        color: AppColors.iceTextNavy,
                        onTap: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SeniorActionButton(
                    label: imgPath != null
                        ? 'Đổi ảnh hộp sản phẩm'
                        : 'Chụp / Chọn ảnh hộp sản phẩm',
                    icon: Icons.add_a_photo_rounded,
                    variant: SeniorButtonVariant.secondaryOutline,
                    minHeight: 52,
                    onPressed: () async {
                      final ocr = sl.isRegistered<OcrService>()
                          ? sl<OcrService>()
                          : OcrServiceImpl();
                      final picked =
                          await ocr.pickImage(source: ImageSource.gallery);
                      if (picked != null) {
                        setModal(() => imgPath = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _OptionToggleButton(
                          label: 'Đang dùng',
                          icon: Icons.check_circle_outline_rounded,
                          selected: status == SupplementUsageStatus.usingNow,
                          activeColor: AppColors.reportTeal,
                          activeBg: AppColors.reportTealSoft,
                          onTap: () => setModal(
                            () => status = SupplementUsageStatus.usingNow,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _OptionToggleButton(
                          label: 'Tham khảo',
                          icon: Icons.bookmark_border_rounded,
                          selected: status == SupplementUsageStatus.reference,
                          activeColor: AppColors.primary,
                          activeBg: AppColors.iceAccentCream,
                          onTap: () => setModal(
                            () => status = SupplementUsageStatus.reference,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _NutritionInputField(
                    controller: nameCtrl,
                    label: 'Tên sản phẩm *',
                    hint: 'VD: Dầu cá Omega-3 1000mg',
                  ),
                  const SizedBox(height: 16),
                  _NutritionInputField(
                    controller: catCtrl,
                    label: 'Nhóm hỗ trợ',
                    hint: 'VD: Bổ khớp, Tim mạch',
                  ),
                  const SizedBox(height: 16),
                  _NutritionInputField(
                    controller: benefitCtrl,
                    label: 'Công dụng chính *',
                    hint: 'VD: Giảm mỡ máu, hỗ trợ mắt sáng',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  _NutritionInputField(
                    controller: doseCtrl,
                    label: 'Liều dùng & Thời điểm uống *',
                    hint: 'VD: 1 viên sau ăn trưa',
                  ),
                  const SizedBox(height: 16),
                  _NutritionInputField(
                    controller: cautionCtrl,
                    label: 'Lưu ý khi dùng chung thuốc tây',
                    hint: 'VD: Uống cách thuốc huyết áp 2 giờ',
                  ),
                  const SizedBox(height: 24),
                  SeniorActionButton(
                    label: 'Lưu sản phẩm',
                    icon: Icons.check_circle_rounded,
                    variant: SeniorButtonVariant.primary,
                    minHeight: 52,
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      Navigator.pop(ctx);
                      _viewModel.addOrUpdateSupplement(
                        existingId: existing?.id,
                        productName: nameCtrl.text,
                        category: catCtrl.text,
                        benefits: benefitCtrl.text.trim().isEmpty
                            ? 'Bổ sung dưỡng chất hỗ trợ sức khỏe.'
                            : benefitCtrl.text,
                        dosageGuide: doseCtrl.text.trim().isEmpty
                            ? 'Uống theo hướng dẫn trên nhãn hộp.'
                            : doseCtrl.text,
                        status: status,
                        cautionNote: cautionCtrl.text,
                        imagePath: imgPath,
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.iceBackground,
          appBar: MedVaultGlassAppBar(
            title: 'Dinh Dưỡng & Thuốc Bổ',
            onBack: () => Navigator.pop(context),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Segmented Control 2 Tab rộng rãi, không đổ bóng, không cắt chữ trên màn 360px
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppLayoutTokens.screenPadding,
                  16,
                  AppLayoutTokens.screenPadding,
                  8,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _BigTabButton(
                          icon: Icons.restaurant_menu_rounded,
                          label: 'Chế độ Ăn uống',
                          isSelected: _activeTab == 0,
                          onTap: () => setState(() => _activeTab = 0),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _BigTabButton(
                          icon: Icons.medication_outlined,
                          label: 'Thực phẩm chức năng',
                          isSelected: _activeTab == 1,
                          onTap: () => setState(() => _activeTab = 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _activeTab == 0
                    ? _buildNutritionTab(bottomPad)
                    : _buildSupplementsTab(bottomPad),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNutritionTab(double bottomPad) {
    final eatItems = _viewModel.shouldEatList;
    final avoidItems = _viewModel.shouldAvoidList;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        8,
        AppLayoutTokens.screenPadding,
        bottomPad + 32,
      ),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int idx = 0;
                  idx < NutritionViewModel.healthTags.length;
                  idx++) ...[
                _HealthTagButton(
                  label: NutritionViewModel.healthTags[idx],
                  selected: NutritionViewModel.healthTags[idx] ==
                      _viewModel.selectedHealthTag,
                  onTap: () => _viewModel.selectHealthTag(
                    NutritionViewModel.healthTags[idx],
                  ),
                ),
                if (idx < NutritionViewModel.healthTags.length - 1)
                  const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        SeniorActionButton(
          label: 'Thêm món ăn bác sĩ dặn dò',
          icon: Icons.add_circle_rounded,
          variant: SeniorButtonVariant.primary,
          minHeight: 52,
          onPressed: _openAddNutritionDialog,
        ),
        const SizedBox(height: 24),

        // KHỐI 1: THỰC PHẨM NÊN ĂN
        SeniorSectionBlock(
          title: 'Thực phẩm NÊN ĂN',
          subtitle: 'Ưu tiên bổ sung đều đặn trong thực đơn hằng tuần',
          icon: Icons.check_circle_rounded,
          iconColor: AppColors.reportTeal,
          iconBgColor: AppColors.reportTealSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < eatItems.length; i++) ...[
                _NutritionRuleCard(
                  item: eatItems[i],
                  isPositive: true,
                ),
                if (i < eatItems.length - 1) const SizedBox(height: 16),
              ],
            ],
          ),
        ),

        // KHỐI 2: THỰC PHẨM NÊN KIÊNG
        SeniorSectionBlock(
          title: 'Thực phẩm NÊN KIÊNG / HẠN CHẾ',
          subtitle: 'Giúp tránh tăng huyết áp, đau khớp & rối loạn mỡ máu',
          icon: Icons.do_not_disturb_on_rounded,
          iconColor: AppColors.iceDangerText,
          iconBgColor: AppColors.iceDangerBg,
          bottomSpacing: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < avoidItems.length; i++) ...[
                _NutritionRuleCard(
                  item: avoidItems[i],
                  isPositive: false,
                ),
                if (i < avoidItems.length - 1) const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSupplementsTab(double bottomPad) {
    final list = _viewModel.supplements;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        8,
        AppLayoutTokens.screenPadding,
        bottomPad + 32,
      ),
      children: [
        SeniorActionButton(
          label: 'Thêm thực phẩm chức năng mới',
          icon: Icons.add_box_rounded,
          variant: SeniorButtonVariant.primary,
          minHeight: 52,
          onPressed: () => _openAddSupplementSheet(),
        ),
        const SizedBox(height: 24),
        for (int i = 0; i < list.length; i++) ...[
          _SupplementBigCard(
            item: list[i],
            onToggleStatus: () => _viewModel.toggleSupplementStatus(list[i]),
            onEdit: () => _openAddSupplementSheet(list[i]),
            onDelete: () => _confirmDeleteSupplement(list[i]),
          ),
          if (i < list.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _BigTabButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BigTabButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? AppColors.iceAccentCream : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        boxShadow: isSelected ? null : AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 22,
                    color:
                        isSelected ? AppColors.primary : AppColors.iceTextSlate,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected ? AppColors.primary : AppColors.iceTextNavy,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HealthTagButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _HealthTagButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: selected ? AppColors.iceAccentCream : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: selected ? null : AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    selected ? Icons.check_circle_rounded : Icons.label_outline,
                    size: 18,
                    color: selected ? AppColors.primary : AppColors.iceTextSlate,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color:
                          selected ? AppColors.primary : AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionToggleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final Color activeBg;
  final VoidCallback onTap;

  const _OptionToggleButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.activeBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? activeBg : AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? activeColor : AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? activeColor : AppColors.iceTextSlate,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: selected ? activeColor : AppColors.iceTextNavy,
                      height: 1.4,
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

class _NutritionInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;

  const _NutritionInputField({
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: TextAlign.left,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: AppColors.iceTextNavy,
            height: 1.45,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 16,
              color: AppColors.iceTextSlate,
            ),
            filled: true,
            fillColor: AppColors.surfaceLight,
            contentPadding: const EdgeInsets.all(16),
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
      ],
    );
  }
}

class _NutritionRuleCard extends StatelessWidget {
  final NutritionGuideline item;
  final bool isPositive;

  const _NutritionRuleCard({
    required this.item,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isPositive ? AppColors.reportTeal : AppColors.iceDangerText;
    final badgeBg =
        isPositive ? AppColors.reportTealSoft : AppColors.iceDangerBg;

    return SeniorCard(
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              PastelIconBadge(
                icon: isPositive
                    ? Icons.eco_rounded
                    : Icons.no_food_rounded,
                iconColor: accent,
                backgroundColor: badgeBg,
                size: 44,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isPositive ? 'NÊN ĂN' : 'NÊN KIÊNG',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: accent,
                          height: 1.4,
                        ),
                      ),
                    ),
                    Text(
                      item.healthTag,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.iceTextSlate,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.foodName,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Khuyến nghị: ${item.recommendedAmount}',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: accent,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.benefitOrRisk,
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
    );
  }
}

class _SupplementBigCard extends StatelessWidget {
  final DietarySupplement item;
  final VoidCallback onToggleStatus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SupplementBigCard({
    required this.item,
    required this.onToggleStatus,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _buildProductImage() {
    ImageProvider? img;
    final path = item.imagePath;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('assets/')) {
        img = AssetImage(path);
      } else if (!path.startsWith('http') && File(path).existsSync()) {
        img = FileImage(File(path));
      }
    }
    if (img == null) {
      return const PastelIconBadge(
        icon: Icons.medication_liquid_rounded,
        iconColor: AppColors.primary,
        backgroundColor: AppColors.iceAccentCream,
        size: 72,
        iconSize: 32,
      );
    }
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.iceAccentCream,
        borderRadius: BorderRadius.circular(14),
        image: DecorationImage(image: img, fit: BoxFit.cover),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usingNow = item.isUsingNow;
    final statusColor = usingNow ? AppColors.reportTeal : AppColors.primary;
    final statusBg =
        usingNow ? AppColors.reportTealSoft : AppColors.iceAccentCream;

    return SeniorCard(
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProductImage(),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        usingNow ? 'Đang sử dụng' : 'Đang tham khảo',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.productName,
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
                      item.category,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.iceTextSlate,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            item.benefits,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Liều dùng: ${item.dosageGuide}',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
          ),
          if (item.cautionNote != null &&
              item.cautionNote!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.iceAllergyBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.iceAllergyBorder,
                  width: 1.5,
                ),
              ),
              child: Text(
                'Lưu ý: ${item.cautionNote!}',
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.iceCriticalBadge,
                  height: 1.45,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SeniorActionButton(
            label: usingNow
                ? 'Chuyển sang nhóm Tham khảo'
                : 'Đánh dấu Đang sử dụng',
            icon: Icons.swap_horiz_rounded,
            variant: SeniorButtonVariant.secondaryOutline,
            minHeight: 52,
            onPressed: onToggleStatus,
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _SupplementOutlineBtn(
                    icon: Icons.edit_outlined,
                    label: 'Chỉnh sửa',
                    color: AppColors.primary,
                    borderColor: AppColors.checkboxBorder,
                    onTap: onEdit,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SupplementOutlineBtn(
                    icon: Icons.delete_outline_rounded,
                    label: 'Xóa',
                    color: AppColors.iceDangerText,
                    borderColor: AppColors.iceDangerText,
                    onTap: onDelete,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SupplementOutlineBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color borderColor;
  final VoidCallback onTap;

  const _SupplementOutlineBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.borderColor,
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
          constraints: const BoxConstraints(minHeight: 52),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: color),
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
                      color: color,
                      height: 1.4,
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
