import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../emergency_card/view/widgets/ice_bottom_nav_bar.dart';
import '../../main_shell/view/main_shell_screen.dart';
import '../viewmodel/documents_state.dart';
import '../viewmodel/documents_viewmodel.dart';
import 'widgets/ai_ocr_scanner_card.dart';
import 'widgets/ai_ocr_scanner_modal.dart';
import 'widgets/document_filter_chips.dart';
import 'widgets/document_viewer_modal.dart';
import 'widgets/document_viewer_tip_badge.dart';
import 'widgets/documents_header.dart';
import 'widgets/security_storage_banner.dart';
import 'widgets/share_doctor_qr_modal.dart';
import 'widgets/share_doctor_quick_action.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({
    super.key,
    this.showBottomNav = true,
  });

  final bool showBottomNav;

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  late final DocumentsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DocumentsViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              height: 1.4,
            ),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  void _onSelectBottomTab(int index) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MainShellScreen(initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      bottomNavigationBar: widget.showBottomNav
          ? IceBottomNavBar(
              selectedIndex: 1,
              onSelectTab: _onSelectBottomTab,
            )
          : null,
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final state = _viewModel.state;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: DocumentsHeader(
                  onProfileTap: () => _showSnack('Kho tài liệu y tế cá nhân'),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppLayoutTokens.screenPadding,
                  16,
                  AppLayoutTokens.screenPadding,
                  32 + bottomPadding,
                ),
                sliver: SliverList.list(
                  children: [
                    // Cụm 1: Công cụ Quét AI chính yếu đặt lên đầu màn hình
                    AiOcrScannerCard(
                      onScanCamera: () => AiOcrScannerModal.show(
                        context,
                        documentsViewModel: _viewModel,
                        onScanComplete: () {
                          _viewModel.loadDocuments();
                          _showSnack('Đã thêm 1 đơn thuốc mới quét vào kho!');
                        },
                      ),
                      onSelectFromAlbum: () => AiOcrScannerModal.show(
                        context,
                        documentsViewModel: _viewModel,
                        onScanComplete: () {
                          _viewModel.loadDocuments();
                          _showSnack(
                            'Đã phân tích và lưu tài liệu từ album!',
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppLayoutTokens.sectionGap),

                    // Cụm 2: Phân loại & Danh sách Tài liệu gần đây ngay trong tầm mắt
                    DocumentFilterChips(
                      selectedCategory: state.selectedCategory,
                      onSelectCategory: _viewModel.selectCategory,
                      onFilterTap: () =>
                          _showSnack('Tùy chọn bộ lọc nâng cao'),
                    ),
                    const SizedBox(height: AppLayoutTokens.sectionGap),

                    SectionContainer(
                      title: 'Tài Liệu Gần Đây',
                      subtitle: 'Sắp xếp theo thời gian mới nhất',
                      bottomSpacing: AppLayoutTokens.sectionGap,
                      child: _buildDocumentsList(state),
                    ),

                    if (state.showViewerTip) ...[
                      DocumentViewerTipBadge(
                        onDismiss: _viewModel.dismissViewerTip,
                      ),
                      const SizedBox(height: AppLayoutTokens.cardGap),
                    ],

                    // Cụm 3: Trạng thái lưu trữ mã hóa & Chia sẻ QR cho Bác sĩ
                    SecurityStorageBanner(
                      usedStorageMb: state.usedStorageMb,
                      savedStorageMb: state.savedStorageMb,
                      totalStorageGb: state.totalStorageGb,
                      docCount: state.totalDocCount,
                    ),
                    const SizedBox(height: AppLayoutTokens.cardGap),
                    ShareDoctorQuickAction(
                      onCreateQr: () => ShareDoctorQrModal.show(context),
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

  Widget _buildDocumentsList(DocumentsState state) {
    if (state.totalDocCount == 0) {
      return CleanCard(
        backgroundColor: AppColors.surfaceLight,
        borderColor: AppColors.checkboxBorder,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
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
                Icons.folder_open_outlined,
                size: 28,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Chưa Có Tài Liệu Nào',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sử dụng chức năng chụp quét ở trên hoặc đính kèm ảnh khi thêm đợt khám mới.',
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
      );
    }

    final filteredDocs = state.documents
        .where(
          (d) =>
              state.selectedCategory == DocumentCategory.all ||
              d.category == state.selectedCategory,
        )
        .toList();

    if (filteredDocs.isEmpty) {
      return CleanCard(
        backgroundColor: AppColors.surfaceLight,
        borderColor: AppColors.checkboxBorder,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.filter_alt_off_outlined,
              size: 32,
              color: AppColors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có tài liệu thuộc danh mục "${state.selectedCategory.label}"',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () =>
                    _viewModel.selectCategory(DocumentCategory.all),
                icon: const Icon(Icons.clear_all_rounded, size: 22),
                label: const Text(
                  'Xem tất cả tài liệu',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceLight,
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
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
          ],
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < filteredDocs.length; i++) ...[
          _DynamicDocumentCard(
            doc: filteredDocs[i],
            onTap: () => DocumentViewerModal.show(
              context,
              title: filteredDocs[i].title,
              category: filteredDocs[i].category.label,
              date: filteredDocs[i].date,
              hospital: filteredDocs[i].hospital,
              imageAsset: filteredDocs[i].imagePath,
              keyFindings: filteredDocs[i].keyFindings,
            ),
            onDelete: () async {
              final doc = filteredDocs[i];
              final confirm = await SeniorConfirmDialog.show(
                context,
                title: 'Xác nhận xóa tài liệu',
                message:
                    'Bạn có chắc chắn muốn xóa tài liệu "${doc.title}" khỏi kho lưu trữ không?',
                cancelLabel: 'Không, giữ lại',
                confirmLabel: 'Có, xóa đi',
              );
              if (confirm) {
                await _viewModel.deleteDocument(doc.id);
                if (mounted) {
                  _showSnack('Đã xóa tài liệu: ${doc.title}');
                }
              }
            },
          ),
          if (i < filteredDocs.length - 1)
            const SizedBox(height: AppLayoutTokens.cardGap),
        ],
      ],
    );
  }
}

/// Thẻ tài liệu y tế chuẩn Trợ năng:
/// Căn lề trái rõ ràng, cỡ chữ 16px - 20px, kèm nút vật lý Xem và Xóa an toàn.
class _DynamicDocumentCard extends StatelessWidget {
  final MedicalDocumentItem doc;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _DynamicDocumentCard({
    required this.doc,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isLocalFile = !doc.imagePath.startsWith('assets/');
    return CleanCard(
      onTap: onTap,
      backgroundColor: AppColors.surfaceLight,
      borderColor: AppColors.checkboxBorder,
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.checkboxBorder,
                      width: 1.5,
                    ),
                  ),
                  child: isLocalFile && File(doc.imagePath).existsSync()
                      ? Image.file(File(doc.imagePath), fit: BoxFit.cover)
                      : Image.asset(
                          doc.imagePath.startsWith('assets/')
                              ? doc.imagePath
                              : 'assets/images/img_doc_blood_test.png',
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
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
                          child: Text(
                            doc.category.label,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                              height: 1.4,
                            ),
                          ),
                        ),
                        Text(
                          doc.date,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.iceTextSlate,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      doc.title,
                      textAlign: TextAlign.left,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doc.hospital,
                      textAlign: TextAlign.left,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onTap,
                  icon: const Icon(
                    Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  label: const Text(
                    'Xem chi tiết',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      height: 1.4,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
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
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: AppColors.error,
                ),
                label: const Text(
                  'Xóa',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                    height: 1.4,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceLight,
                  foregroundColor: AppColors.error,
                  minimumSize: const Size(96, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  side: const BorderSide(
                    color: AppColors.error,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
