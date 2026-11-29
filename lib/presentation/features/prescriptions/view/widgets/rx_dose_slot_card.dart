import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../viewmodel/prescriptions_state.dart';

/// Thẻ hiển thị một cữ uống thuốc chuẩn Trợ năng cho người lớn tuổi:
/// Bo góc 16px, viền 1.5px rõ nét, không đổ bóng mờ, nút thao tác xếp dọc cao 52px.
class RxDoseSlotCard extends StatefulWidget {
  final MedicationDoseSlot slot;
  final VoidCallback onMarkTaken;
  final VoidCallback onSnooze;
  final bool emphasizePrimary;

  const RxDoseSlotCard({
    super.key,
    required this.slot,
    required this.onMarkTaken,
    required this.onSnooze,
    this.emphasizePrimary = true,
  });

  @override
  State<RxDoseSlotCard> createState() => _RxDoseSlotCardState();
}

class _RxDoseSlotCardState extends State<RxDoseSlotCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.slot.status != DoseSlotStatus.completed;
  }

  @override
  void didUpdateWidget(covariant RxDoseSlotCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slot.status != widget.slot.status) {
      _isExpanded = widget.slot.status != DoseSlotStatus.completed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    final isDueSoon = slot.status == DoseSlotStatus.dueSoon;
    final isCompleted = slot.status == DoseSlotStatus.completed;

    return CleanCard(
      onTap:
          isCompleted ? () => setState(() => _isExpanded = !_isExpanded) : null,
      borderColor: isDueSoon ? AppColors.primary : AppColors.checkboxBorder,
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSlotHeader(slot, isCompleted: isCompleted),
          if (_isExpanded) ...[
            const SizedBox(height: 16),
            for (int i = 0; i < slot.medications.length; i++) ...[
              _MedicationCleanRow(
                item: slot.medications[i],
                isCompleted: isCompleted,
              ),
              if (i < slot.medications.length - 1)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(
                    height: 1,
                    thickness: 1.5,
                    color: AppColors.divider,
                  ),
                ),
            ],
            if (isDueSoon) ...[
              const SizedBox(height: 16),
              _buildDueActions(),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSlotHeader(
    MedicationDoseSlot slot, {
    required bool isCompleted,
  }) {
    final (boxBg, boxBorder, badgeBg, badgeBorder, badgeTextColor) =
        switch (slot.status) {
      DoseSlotStatus.completed => (
        AppColors.reportTealSoft,
        AppColors.reportTeal,
        AppColors.reportTealSoft,
        AppColors.reportTeal,
        AppColors.reportTeal,
      ),
      DoseSlotStatus.dueSoon => (
        AppColors.iceDangerBg,
        AppColors.iceDangerText,
        AppColors.iceDangerBg,
        AppColors.iceDangerText,
        AppColors.iceDangerText,
      ),
      DoseSlotStatus.upcoming => (
        AppColors.iceAccentCream,
        AppColors.iceBorderCream,
        AppColors.iceBackground,
        AppColors.checkboxBorder,
        AppColors.iceTextSlate,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: boxBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: boxBorder, width: 1.5),
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(
                slot.slotIconAsset,
                width: 20,
                height: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        slot.title,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      Text(
                        slot.timeLabel,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: badgeBorder, width: 1.5),
                        ),
                        child: Text(
                          slot.statusBadge,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: badgeTextColor,
                            height: 1.4,
                          ),
                        ),
                      ),
                      if (isCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.checkboxBorder,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isExpanded
                                    ? 'Thu gọn'
                                    : 'Xem ${slot.medications.length} thuốc',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDueActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.emphasizePrimary)
          ElevatedButton.icon(
            onPressed: widget.onMarkTaken,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 52),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.check_circle_outline_rounded,
              size: 24,
              color: Colors.white,
            ),
            label: const Text(
              'Đã uống thuốc cữ này',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.4,
              ),
            ),
          )
        else
          OutlinedButton.icon(
            onPressed: widget.onMarkTaken,
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.surfaceLight,
              foregroundColor: AppColors.primary,
              minimumSize: const Size(double.infinity, 52),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.check_circle_outline_rounded,
              size: 24,
              color: AppColors.primary,
            ),
            label: const Text(
              'Đã uống thuốc cữ này',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                height: 1.4,
              ),
            ),
          ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: widget.onSnooze,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surfaceLight,
            foregroundColor: AppColors.iceTextNavy,
            minimumSize: const Size(double.infinity, 52),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(
            Icons.snooze_rounded,
            size: 22,
            color: AppColors.iceTextNavy,
          ),
          label: const Text(
            'Nhắc lại sau 15 phút',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _MedicationCleanRow extends StatelessWidget {
  final MedicationItem item;
  final bool isCompleted;

  const _MedicationCleanRow({
    required this.item,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: SvgPicture.asset(
            item.iconAsset,
            width: 20,
            height: 20,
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
                  Text(
                    item.name,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                  if (item.quantityBadge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.iceDangerBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.iceDangerText,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        item.quantityBadge!,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceDangerText,
                          height: 1.4,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                item.instruction,
                textAlign: TextAlign.left,
                maxLines: 3,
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
        if (isCompleted) ...[
          const SizedBox(width: 8),
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle_rounded,
              size: 24,
              color: AppColors.reportTeal,
            ),
          ),
        ],
      ],
    );
  }
}
