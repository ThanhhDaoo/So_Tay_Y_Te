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
        24 + bottomPadding,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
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
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),

            // 6 PIN dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (index) {
                final isFilled = index < _pin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled ? AppColors.primary : AppColors.surfaceLight,
                    border: Border.all(
                      color: isFilled
                          ? AppColors.primary
                          : AppColors.checkboxBorder,
                      width: 1.5,
                    ),
                  ),
                );
              }),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.iceDangerBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error, width: 1.5),
                ),
                child: Text(
                  _errorText!,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                    height: 1.4,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),

            // Keypad (centered inside buttons)
            for (final row in [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['', '0', 'delete'],
            ]) ...[
              Row(
                children: [
                  for (int i = 0; i < row.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(
                      child: _buildModalKey(row[i]),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModalKey(String key) {
    if (key.isEmpty) {
      return const SizedBox(height: 60);
    }
    if (key == 'delete') {
      return Material(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: _onDelete,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.backspace_outlined,
                  size: 22,
                  color: AppColors.iceTextNavy,
                ),
                SizedBox(height: 2),
                Text(
                  'Xóa',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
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
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => _onKeyPress(key),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
          child: Text(
            key,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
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
