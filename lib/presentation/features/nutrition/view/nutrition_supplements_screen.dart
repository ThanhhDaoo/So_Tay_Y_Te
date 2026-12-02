import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/ocr_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/nutrition_item.dart';
import '../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';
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
  late final TextEditingController _searchController;
  bool _ownsVm = false;
  late int _activeTab;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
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
    _searchController.dispose();
    _viewModel.removeListener(_onVmChanged);
    if (_ownsVm) _viewModel.dispose();
    super.dispose();
  }

  void _triggerSearch([String? preset]) {
    if (preset != null) {
      _searchController.text = preset;
      _searchController.selection = TextSelection.collapsed(
        offset: preset.length,
      );
      _viewModel.searchOnline(preset);
      return;
    }
    _viewModel.searchOnline(_searchController.text);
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
              // Segmented Pill TabBar hiện đại (gọn 1 thanh, chống tràn ở 360px)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppLayoutTokens.screenPadding,
                  14,
                  AppLayoutTokens.screenPadding,
                  8,
                ),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: AppColors.softCardShadow,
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
                        const SizedBox(width: 4),
                        Expanded(
                          child: _BigTabButton(
                            icon: Icons.medication_rounded,
                            label: 'Thực phẩm chức năng',
                            isSelected: _activeTab == 1,
                            onTap: () => setState(() => _activeTab = 1),
                          ),
                        ),
                      ],
                    ),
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

  Widget _buildSearchBarCard() {
    return SeniorCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: _viewModel.updateSearchQuery,
                  onSubmitted: (_) => _triggerSearch(),
                  style: const TextStyle(
                    fontSize: 15.5,
                    color: AppColors.iceTextNavy,
                    height: 1.35,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'Tìm món ăn, bệnh lý hoặc thực phẩm bổ sung...',
                    hintStyle: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.iceTextSlate,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 22,
                      color: AppColors.heroBlueStart,
                    ),
                    suffixIcon: _viewModel.searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Xóa từ khóa',
                            onPressed: () {
                              _searchController.clear();
                              _viewModel.clearSearch();
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: AppColors.iceTextSlate,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.iceBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.divider,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.heroBlueStart,
                        width: 1.5,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              if (_viewModel.searchQuery.trim().isNotEmpty) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _viewModel.isSearchingOnline
                      ? null
                      : () => _triggerSearch(),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.heroBlueStart,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _viewModel.isSearchingOnline
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Tra cứu',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int t = 0;
                    t < NutritionViewModel.quickSearchTopics.length;
                    t++) ...[
                  ActionChip(
                    avatar: const Icon(
                      Icons.travel_explore_rounded,
                      size: 15,
                      color: AppColors.heroBlueStart,
                    ),
                    label: Text(
                      NutritionViewModel.quickSearchTopics[t],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.heroBlueStart,
                      ),
                    ),
                    backgroundColor: AppColors.tonalBlueBg,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    onPressed: () {
                      final topic = NutritionViewModel.quickSearchTopics[t];
                      if (topic == 'CoQ10' || topic == 'Đông trùng hạ thảo') {
                        setState(() => _activeTab = 1);
                      }
                      _triggerSearch(topic);
                    },
                  ),
                  if (t < NutritionViewModel.quickSearchTopics.length - 1)
                    const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOnlineAndCatalogNutritionSection() {
    final catalog = _viewModel.catalogGuidelines;
    final online = _viewModel.onlineGuidelines;
    final hasQuery = _viewModel.searchQuery.trim().isNotEmpty;

    if (!hasQuery &&
        !_viewModel.isSearchingOnline &&
        !_viewModel.hasExecutedOnlineSearch) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasQuery &&
            !_viewModel.isSearchingOnline &&
            !_viewModel.hasExecutedOnlineSearch) ...[
          ClinicalActionButton(
            label: 'Tra cứu web y khoa cho "${_viewModel.searchQuery.trim()}"',
            icon: Icons.travel_explore_rounded,
            isPrimary: true,
            onPressed: () => _triggerSearch(),
          ),
          const SizedBox(height: 14),
        ],
        if (_viewModel.isSearchingOnline)
          SeniorCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.heroBlueStart,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Đang tra cứu thông tin dinh dưỡng cho "${_viewModel.searchQuery.trim()}"...',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (_viewModel.searchSourceNote != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.tonalBlueBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _viewModel.searchSourceNote!,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.heroBlueStart,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (online.isNotEmpty) ...[
          SeniorSectionBlock(
            title: 'Kết quả Tra cứu Trực tuyến',
            subtitle: 'Bấm lưu để giữ vào chế độ ăn của hồ sơ hiện tại',
            icon: Icons.travel_explore_rounded,
            iconColor: AppColors.heroBlueStart,
            iconBgColor: AppColors.tonalBlueBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < online.length; i++) ...[
                  _SuggestedNutritionCard(
                    item: online[i],
                    sourceUrl: _viewModel.sourceUrlFor(online[i].id),
                    onSave: () => _viewModel.saveSuggestedGuideline(online[i]),
                  ),
                  if (i < online.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
        if (catalog.isNotEmpty) ...[
          SeniorSectionBlock(
            title: 'Thư viện Y Khoa gợi ý (${catalog.length})',
            subtitle: 'Kiến thức dinh dưỡng phù hợp với từ khóa bạn đang tìm',
            icon: Icons.menu_book_rounded,
            iconColor: AppColors.heroBlueStart,
            iconBgColor: AppColors.tonalBlueBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < catalog.length; i++) ...[
                  _SuggestedNutritionCard(
                    item: catalog[i],
                    onSave: () =>
                        _viewModel.saveSuggestedGuideline(catalog[i]),
                  ),
                  if (i < catalog.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOnlineAndCatalogSupplementsSection() {
    final catalog = _viewModel.catalogSupplements;
    final online = _viewModel.onlineSupplements;
    final hasQuery = _viewModel.searchQuery.trim().isNotEmpty;

    if (!hasQuery &&
        !_viewModel.isSearchingOnline &&
        !_viewModel.hasExecutedOnlineSearch) {
      return const SizedBox.shrink();
    }

    final combined = [...online, ...catalog];
    if (combined.isEmpty && !_viewModel.isSearchingOnline) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasQuery &&
            !_viewModel.isSearchingOnline &&
            !_viewModel.hasExecutedOnlineSearch) ...[
          ClinicalActionButton(
            label: 'Tra cứu web cho "${_viewModel.searchQuery.trim()}"',
            icon: Icons.travel_explore_rounded,
            isPrimary: true,
            onPressed: () => _triggerSearch(),
          ),
          const SizedBox(height: 14),
        ],
        if (_viewModel.isSearchingOnline)
          SeniorCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.heroBlueStart,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Đang tra cứu thông tin cho "${_viewModel.searchQuery.trim()}"...',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (combined.isNotEmpty)
          SeniorSectionBlock(
            title: 'Tra cứu Thực phẩm bổ sung (${combined.length})',
            subtitle: 'Bấm lưu để thêm vào Sổ theo dõi thực phẩm chức năng',
            icon: Icons.travel_explore_rounded,
            iconColor: AppColors.heroBlueStart,
            iconBgColor: AppColors.tonalBlueBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < combined.length; i++) ...[
                  _SuggestedSupplementCard(
                    item: combined[i],
                    sourceUrl: _viewModel.sourceUrlFor(combined[i].id),
                    onSave: () =>
                        _viewModel.saveSuggestedSupplement(combined[i]),
                  ),
                  if (i < combined.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildNutritionTab(double bottomPad) {
    final eatItems = _viewModel.shouldEatList;
    final avoidItems = _viewModel.shouldAvoidList;
    final isSearching = _viewModel.searchQuery.trim().isNotEmpty;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        8,
        AppLayoutTokens.screenPadding,
        bottomPad + 32,
      ),
      children: [
        _buildSearchBarCard(),
        const SizedBox(height: 14),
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
        const SizedBox(height: 20),
        _buildOnlineAndCatalogNutritionSection(),

        if (eatItems.isNotEmpty || !isSearching)
          // KHỐI 1: THỰC PHẨM NÊN ĂN
          SeniorSectionBlock(
            title: 'Thực phẩm NÊN ĂN',
            subtitle: 'Ưu tiên bổ sung đều đặn trong thực đơn hằng tuần',
            icon: Icons.check_circle_rounded,
            iconColor: AppColors.reportTeal,
            iconBgColor: AppColors.reportTealSoft,
            child: eatItems.isEmpty
                ? const Text(
                    'Không có mục Nên ăn khớp bộ lọc hiện tại.',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.iceTextSlate,
                    ),
                  )
                : Column(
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

        if (avoidItems.isNotEmpty || !isSearching)
          // KHỐI 2: THỰC PHẨM NÊN KIÊNG
          SeniorSectionBlock(
            title: 'Thực phẩm NÊN KIÊNG / HẠN CHẾ',
            subtitle: 'Giúp tránh tăng huyết áp, đau khớp & rối loạn mỡ máu',
            icon: Icons.do_not_disturb_on_rounded,
            iconColor: AppColors.iceDangerText,
            iconBgColor: AppColors.iceDangerBg,
            bottomSpacing: 0,
            child: avoidItems.isEmpty
                ? const Text(
                    'Không có mục Nên kiêng khớp bộ lọc hiện tại.',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.iceTextSlate,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (int i = 0; i < avoidItems.length; i++) ...[
                        _NutritionRuleCard(
                          item: avoidItems[i],
                          isPositive: false,
                        ),
                        if (i < avoidItems.length - 1)
                          const SizedBox(height: 16),
                      ],
                    ],
                  ),
          ),

        if (isSearching &&
            eatItems.isEmpty &&
            avoidItems.isEmpty &&
            _viewModel.catalogGuidelines.isEmpty &&
            _viewModel.onlineGuidelines.isEmpty &&
            !_viewModel.isSearchingOnline)
          SeniorCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chưa có kết quả cục bộ cho "${_viewModel.searchQuery.trim()}".',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                  ),
                ),
                const SizedBox(height: 12),
                ClinicalActionButton(
                  label: 'Tra cứu trực tuyến ngay',
                  icon: Icons.travel_explore_rounded,
                  isPrimary: true,
                  onPressed: () => _triggerSearch(),
                ),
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
        _buildSearchBarCard(),
        const SizedBox(height: 14),
        SeniorActionButton(
          label: 'Thêm thực phẩm chức năng mới',
          icon: Icons.add_box_rounded,
          variant: SeniorButtonVariant.primary,
          minHeight: 52,
          onPressed: () => _openAddSupplementSheet(),
        ),
        const SizedBox(height: 20),
        _buildOnlineAndCatalogSupplementsSection(),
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.heroBlueStart : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? Colors.white : AppColors.iceTextSlate,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.iceTextNavy,
                      height: 1.25,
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
        color: selected ? AppColors.heroBlueStart : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(999),
        border:
            selected ? null : Border.all(color: AppColors.divider, width: 1),
        boxShadow: selected ? null : AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.label_outline,
                  size: 15,
                  color: selected ? Colors.white : AppColors.iceTextSlate,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.iceTextNavy,
                    height: 1.25,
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
              color: selected
                  ? activeColor.withValues(alpha: 0.12)
                  : AppColors.iceBackground,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected
                    ? activeColor.withValues(alpha: 0.35)
                    : AppColors.divider,
                width: 1,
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
            fillColor: AppColors.iceBackground,
            contentPadding: const EdgeInsets.all(16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.divider,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.heroBlueStart,
                width: 1.5,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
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
      if (path.startsWith('assets/') && !path.contains('img_doc_')) {
        img = AssetImage(path);
      } else if (!path.startsWith('http') &&
          !path.startsWith('assets/') &&
          File(path).existsSync()) {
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
                color: AppColors.tonalAmberBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.iceAllergyBorder.withValues(alpha: 0.4),
                  width: 1,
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
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClinicalActionButton(
                  label: usingNow
                      ? 'Chuyển sang nhóm Tham khảo'
                      : 'Đánh dấu Đang sử dụng',
                  icon: Icons.swap_horiz_rounded,
                  isPrimary: false,
                  minHeight: 48,
                  onPressed: onToggleStatus,
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.tonalBlueBg,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(14),
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      Icons.edit_rounded,
                      size: 20,
                      color: AppColors.heroBlueStart,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.tonalCoralBg,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(14),
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: AppColors.coralAccent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SuggestedNutritionCard extends StatelessWidget {
  final NutritionGuideline item;
  final String? sourceUrl;
  final VoidCallback onSave;

  const _SuggestedNutritionCard({
    required this.item,
    this.sourceUrl,
    required this.onSave,
  });

  Future<void> _openSource() async {
    if (sourceUrl == null) return;
    final uri = Uri.tryParse(sourceUrl!);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEat = item.isShouldEat;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: (isEat ? AppColors.reportTeal : AppColors.iceDangerText)
              .withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      isEat ? AppColors.reportTealSoft : AppColors.tonalCoralBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isEat ? 'Gợi ý Nên ăn' : 'Gợi ý Nên kiêng',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color:
                        isEat ? AppColors.reportTeal : AppColors.iceDangerText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  item.healthTag,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextSlate,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.foodName,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.recommendedAmount,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.heroBlueStart,
            ),
          ),
          if (item.benefitOrRisk.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.benefitOrRisk,
              style: const TextStyle(
                fontSize: 14.5,
                color: AppColors.iceTextSlate,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: const Text(
                    'Lưu vào Sổ của tôi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.tonalBlueBg,
                    foregroundColor: AppColors.heroBlueStart,
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              if (sourceUrl != null && sourceUrl!.isNotEmpty) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _openSource,
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text(
                    'Xem bài viết',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.iceBackground,
                    foregroundColor: AppColors.iceTextNavy,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SuggestedSupplementCard extends StatelessWidget {
  final DietarySupplement item;
  final String? sourceUrl;
  final VoidCallback onSave;

  const _SuggestedSupplementCard({
    required this.item,
    this.sourceUrl,
    required this.onSave,
  });

  Future<void> _openSource() async {
    if (sourceUrl == null) return;
    final uri = Uri.tryParse(sourceUrl!);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.heroBlueStart.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.category,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.heroBlueStart,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.productName,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.benefits,
            style: const TextStyle(
              fontSize: 14.5,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Liều tham khảo: ${item.dosageGuide}',
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
            ),
          ),
          if (item.cautionNote != null && item.cautionNote!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Lưu ý: ${item.cautionNote!}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.iceCriticalBadge,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                  label: const Text(
                    'Lưu vào Sổ thuốc bổ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.tonalBlueBg,
                    foregroundColor: AppColors.heroBlueStart,
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              if (sourceUrl != null && sourceUrl!.isNotEmpty) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _openSource,
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text(
                    'Xem bài viết',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.iceBackground,
                    foregroundColor: AppColors.iceTextNavy,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
