import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/input_validators.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';

class AddFamilyMemberSheet extends StatefulWidget {
  final void Function(
    String name,
    String relation,
    String bloodType, [
    String? dob,
  ]) onAdd;

  const AddFamilyMemberSheet({super.key, required this.onAdd});

  static void show(
    BuildContext context, {
    required void Function(
      String name,
      String relation,
      String bloodType, [
      String? dob,
    ]) onAdd,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddFamilyMemberSheet(onAdd: onAdd),
    );
  }

  @override
  State<AddFamilyMemberSheet> createState() => _AddFamilyMemberSheetState();
}

class _AddFamilyMemberSheetState extends State<AddFamilyMemberSheet> {
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  String _selectedRelation = 'Con cái';
  String _selectedBlood = 'O+';

  final _relations = ['Bản thân', 'Vợ / Chồng', 'Con cái', 'Bố mẹ', 'Ông bà'];
  final _bloodTypes = [
    'Chưa rõ',
    'O+',
    'A+',
    'B+',
    'AB+',
    'O-',
    'A-',
    'B-',
    'AB-',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final nameErr = InputValidators.validateFullName(_nameCtrl.text);
    if (nameErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(nameErr), backgroundColor: AppColors.error),
      );
      return;
    }

    String? resolvedDob;
    final ageRaw = _ageCtrl.text.trim();
    if (ageRaw.isNotEmpty) {
      final age = int.tryParse(ageRaw);
      if (age == null || age < 0 || age > 130) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tuổi thành viên hợp lệ từ 0 đến 130 tuổi'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      final birthYear = DateTime.now().year - age;
      resolvedDob = '01/01/$birthYear ($age tuổi)';
    }

    final name = _nameCtrl.text.trim();
    widget.onAdd(name, _selectedRelation, _selectedBlood, resolvedDob);
    Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã thêm thành viên "$name" vào hồ sơ gia đình!'),
          backgroundColor: AppColors.heroBlueStart,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  InputDecoration _fieldDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        fontSize: 15,
        color: AppColors.iceTextSlate,
      ),
      filled: true,
      fillColor: AppColors.iceBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.divider,
          width: 1,
        ),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding =
        MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        12,
        AppLayoutTokens.screenPadding,
        24 + bottomPadding,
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
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Text(
                    'Thêm Thành Viên Gia Đình',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.iceTextNavy,
                      height: 1.3,
                    ),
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
            const SizedBox(height: 16),
            const Text(
              'Họ và tên thành viên *',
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
              controller: _nameCtrl,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: AppColors.iceTextNavy,
              ),
              decoration: _fieldDecoration(hintText: 'VD: Nguyễn Minh Khang'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tuổi (tùy chọn)',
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
              controller: _ageCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: AppColors.iceTextNavy,
              ),
              decoration: _fieldDecoration(hintText: 'VD: 65'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nhóm máu',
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
              initialValue: _selectedBlood,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: AppColors.iceTextNavy,
              ),
              decoration: _fieldDecoration(),
              items: _bloodTypes
                  .map(
                    (b) => DropdownMenuItem(
                      value: b,
                      child: Text(
                        b,
                        style: const TextStyle(
                          fontSize: 17,
                          color: AppColors.iceTextNavy,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedBlood = v);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Mối quan hệ trong gia đình',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _relations.map((r) {
                final isSelected = r == _selectedRelation;
                return ChoiceChip(
                  label: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 3,
                    ),
                    child: Text(r),
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  selectedColor: AppColors.heroBlueStart,
                  backgroundColor: AppColors.iceBackground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                    side: BorderSide(
                      color: isSelected
                          ? Colors.transparent
                          : AppColors.divider,
                      width: 1,
                    ),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.iceTextNavy,
                  ),
                  onSelected: (_) => setState(() => _selectedRelation = r),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_rounded, size: 20),
                label: const Text(
                  'Thêm Thành Viên Vào Sổ Gia Đình',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.heroBlueStart,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
