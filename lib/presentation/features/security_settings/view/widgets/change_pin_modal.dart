import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';

enum _PinModalStep { verifyOld, enterNew, confirmNew }

class ChangePinModal extends StatefulWidget {
  final VoidCallback onSuccess;
  final ValueChanged<String>? onPinCreated;
  final Future<bool> Function(String currentPin)? onVerifyCurrentPin;

  const ChangePinModal({
    super.key,
    required this.onSuccess,
    this.onPinCreated,
    this.onVerifyCurrentPin,
  });

  static void show(
    BuildContext context, {
    required VoidCallback onSuccess,
    ValueChanged<String>? onPinCreated,
    Future<bool> Function(String currentPin)? onVerifyCurrentPin,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangePinModal(
        onSuccess: onSuccess,
        onPinCreated: onPinCreated,
        onVerifyCurrentPin: onVerifyCurrentPin,
      ),
    );
  }

  @override
  State<ChangePinModal> createState() => _ChangePinModalState();
}

class _ChangePinModalState extends State<ChangePinModal> {
  String _pin = '';
  late _PinModalStep _step;
  String _firstPin = '';
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _step = widget.onVerifyCurrentPin != null
        ? _PinModalStep.verifyOld
        : _PinModalStep.enterNew;
  }

  void _onKeyPress(String key) {
    if (_pin.length < 6) {
      setState(() {
        _pin += key;
        _errorText = null;
      });
      if (_pin.length == 6) {
        Future.delayed(const Duration(milliseconds: 180), () async {
          if (!mounted) return;
          if (_step == _PinModalStep.verifyOld) {
            final validOld = await widget.onVerifyCurrentPin!(_pin);
            if (!mounted) return;
            if (validOld) {
              setState(() {
                _pin = '';
                _errorText = null;
                _step = _PinModalStep.enterNew;
              });
            } else {
              setState(() {
                _pin = '';
                _errorText = 'Mã PIN hiện tại không đúng. Vui lòng thử lại!';
              });
            }
          } else if (_step == _PinModalStep.enterNew) {
            setState(() {
              _firstPin = _pin;
              _pin = '';
              _errorText = null;
              _step = _PinModalStep.confirmNew;
            });
          } else {
            if (_pin == _firstPin) {
              final confirmedPin = _pin;
              Navigator.pop(context);
              widget.onPinCreated?.call(confirmedPin);
              widget.onSuccess();
            } else {
              setState(() {
                _pin = '';
                _firstPin = '';
                _step = _PinModalStep.enterNew;
                _errorText = 'Mã PIN xác nhận không khớp. Vui lòng nhập lại!';
              });
            }
          }
        });
      }
    }
  }

  void _onDelete() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _errorText = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    String title = 'Thiết Lập Mã PIN 6 Chữ Số';
    String subtitle =
        'Mã PIN bảo mật giúp mở khóa Sổ Tay Y Tế khi không dùng Face ID.';
    if (_step == _PinModalStep.verifyOld) {
      title = 'Xác Minh Mã PIN Hiện Tại';
      subtitle = 'Nhập mã PIN 6 chữ số đang sử dụng trước khi tạo mã PIN mới.';
    } else if (_step == _PinModalStep.confirmNew) {
      title = 'Xác Nhận Mã PIN Mới';
      subtitle = 'Nhập lại mã PIN 6 số vừa tạo để xác nhận.';
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        12,
        AppLayoutTokens.screenPadding,
        20 + bottomPadding,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.tonalBlueBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    size: 21,
                    color: AppColors.heroBlueStart,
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.iceTextNavy,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextSlate,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: AppColors.iceBackground,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.iceTextSlate,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // 6 ô nhập PIN chuẩn Soft Tonal Banking / Long Châu
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (index) {
                    final isFilled = index < _pin.length;
                    final isCurrent = index == _pin.length;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: 42,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isFilled
                            ? AppColors.tonalBlueBg
                            : AppColors.iceBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: isCurrent
                            ? Border.all(
                                color: AppColors.heroBlueStart,
                                width: 1.5,
                              )
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: isFilled ? 12 : 8,
                        height: isFilled ? 12 : 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isFilled
                              ? AppColors.heroBlueStart
                              : AppColors.divider,
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.tonalCoralBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorText!,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),

            // Bàn phím số Soft Tonal gọn sạch, bỏ viền thô
            for (final row in [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['', '0', 'delete'],
            ]) ...[
              Row(
                children: [
                  for (int i = 0; i < row.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _buildModalKey(row[i]),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModalKey(String key) {
    if (key.isEmpty) {
      return const SizedBox(height: 56);
    }
    if (key == 'delete') {
      return Material(
        color: AppColors.tonalBlueBg.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: _onDelete,
          borderRadius: BorderRadius.circular(16),
          child: const SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.backspace_outlined,
                  size: 20,
                  color: AppColors.heroBlueStart,
                ),
                SizedBox(height: 2),
                Text(
                  'Xóa',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heroBlueStart,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Material(
      color: AppColors.iceBackground,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _onKeyPress(key),
        splashColor: AppColors.tonalBlueBg,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          child: Text(
            key,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}
