import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/config/supabase_config.dart';
import '../../../../../core/database/database_helper.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/security/password_hasher.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/clinical_qr_code_widget.dart';
import '../../../../../domain/repositories/auth_repository.dart';

class ShareDoctorQrModal extends StatefulWidget {
  const ShareDoctorQrModal({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ShareDoctorQrModal(),
    );
  }

  @override
  State<ShareDoctorQrModal> createState() => _ShareDoctorQrModalState();
}

class _ShareDoctorQrModalState extends State<ShareDoctorQrModal> {
  bool _shareRx = true;
  bool _shareBlood = true;
  bool _shareXray = true;
  late final String _pinFormatted;
  late final String _pinRaw;
  late final String _shareToken;
  String _patientCode = 'STYT-PATIENT';
  String? _activeUserId;

  @override
  void initState() {
    super.initState();
    final rng = Random.secure();
    final part1 = (100 + rng.nextInt(900)).toString();
    final part2 = (100 + rng.nextInt(900)).toString();
    _pinFormatted = '$part1 - $part2';
    _pinRaw = '$part1$part2';
    _shareToken = const Uuid().v4();
    _initAndPersistToken();
  }

  String get _scopesCsv => <String>[
        if (_shareRx) 'RX',
        if (_shareBlood) 'LAB',
        if (_shareXray) 'IMG',
      ].join(',');

  Future<void> _initAndPersistToken() async {
    if (sl.isRegistered<AuthRepository>()) {
      try {
        final session = await sl<AuthRepository>().getActiveSession();
        if (session != null) {
          _activeUserId = session.id;
          if (mounted) {
            setState(() => _patientCode = session.patientCode);
          }
        }
      } catch (_) {}
    }
    await _persistOrUpdateToken(isRevoked: false);
  }

  Future<void> _persistOrUpdateToken({required bool isRevoked}) async {
    final now = DateTime.now();
    final expiresAt = now.add(const Duration(hours: 24)).toIso8601String();
    final salt = PasswordHasher.generateSalt(16);
    final pinHash = '${PasswordHasher.hashPassword(_pinRaw, salt)}::$salt';
    final userId = _activeUserId ?? 'local_guest';
    final scopes = _scopesCsv;

    if (sl.isRegistered<DatabaseHelper>()) {
      try {
        final db = await sl<DatabaseHelper>().database;
        if (isRevoked) {
          await db.update(
            'doctor_share_tokens',
            {'is_revoked': 1},
            where: 'token = ?',
            whereArgs: [_shareToken],
          );
        } else {
          await db.insert(
            'doctor_share_tokens',
            {
              'token': _shareToken,
              'user_id': userId,
              'pin_code': pinHash,
              'scopes': scopes,
              'expires_at': expiresAt,
              'is_revoked': 0,
              'created_at': now.toIso8601String(),
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      } catch (_) {}
    }

    final client = SupabaseConfig.client;
    final supaUid = client?.auth.currentUser?.id;
    if (client != null && supaUid != null) {
      try {
        if (isRevoked) {
          await client
              .from('doctor_share_tokens')
              .update({'is_revoked': true})
              .eq('token', _shareToken)
              .eq('user_id', supaUid);
        } else {
          await client.from('doctor_share_tokens').upsert({
            'token': _shareToken,
            'user_id': supaUid,
            'pin_hash': pinHash,
            'scopes': scopes.isEmpty ? <String>[] : scopes.split(','),
            'expires_at': expiresAt,
            'is_revoked': false,
          });
        }
      } catch (_) {}
    }
  }

  String get _qrPayload {
    final patientName = AppSessionNotifier.instance.fullName ?? 'BenhNhan';
    return 'STYT://SHARE?code=$_patientCode&name=${Uri.encodeComponent(patientName)}&scopes=$_scopesCsv&token=$_shareToken';
  }

  void _onScopeChanged(void Function() update) {
    setState(update);
    _persistOrUpdateToken(isRevoked: false);
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(
          top: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                bottom: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.qr_code_2_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Chia Sẻ Hồ Sơ Cho Bác Sĩ',
                    textAlign: TextAlign.left,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  label: const Text(
                    'Đóng',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.iceTextNavy,
                    minimumSize: const Size(88, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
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
          ),

          // Body
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomPadding),
              children: [
                // QR Box (căn giữa riêng cho mã QR để bác sĩ quét)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.checkboxBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.iceCardBorder,
                            width: 1.5,
                          ),
                        ),
                        child: ClinicalQrCodeWidget(
                          data: _qrPayload,
                          size: 176,
                          foregroundColor: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.iceAllergyBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.iceAllergyBorder,
                            width: 1.5,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 18,
                              color: AppColors.iceCriticalBadge,
                            ),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Hiệu lực còn: 23 giờ 59 phút',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.iceCriticalBadge,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // PIN Access code — chữ số 28px Bold
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.checkboxBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mã PIN xác thực đọc trực tiếp cho bác sĩ:',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _pinFormatted,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: AppColors.primaryDark,
                          height: 1.3,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: _qrPayload));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Đã sao chép liên kết chia sẻ bảo mật (PIN: $_pinFormatted)!',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.4,
                                  ),
                                ),
                                backgroundColor: AppColors.primary,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Sao chép liên kết chia sẻ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            minimumSize: const Size(double.infinity, 52),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Scopes
                const Text(
                  'Phạm Vi Dữ Liệu Được Chia Sẻ',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.checkboxBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      CheckboxListTile(
                        title: const Text(
                          'Toa thuốc & Lịch uống hiện hành',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        subtitle: const Text(
                          'Bao gồm liều dùng và chống chỉ định dị ứng',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.45,
                          ),
                        ),
                        value: _shareRx,
                        activeColor: AppColors.primary,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        onChanged: (v) =>
                            _onScopeChanged(() => _shareRx = v ?? true),
                      ),
                      const Divider(height: 1, color: AppColors.divider),
                      CheckboxListTile(
                        title: const Text(
                          'Kết quả xét nghiệm máu (CBC)',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        subtitle: const Text(
                          '32 chỉ số huyết học đợt khám gần nhất',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.45,
                          ),
                        ),
                        value: _shareBlood,
                        activeColor: AppColors.primary,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        onChanged: (v) =>
                            _onScopeChanged(() => _shareBlood = v ?? true),
                      ),
                      const Divider(height: 1, color: AppColors.divider),
                      CheckboxListTile(
                        title: const Text(
                          'Hình ảnh chẩn đoán (Nội soi & X-Quang)',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        subtitle: const Text(
                          'Ảnh độ phân giải cao và kết luận của bác sĩ',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.45,
                          ),
                        ),
                        value: _shareXray,
                        activeColor: AppColors.primary,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        onChanged: (v) =>
                            _onScopeChanged(() => _shareXray = v ?? true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Danger revoke button — Outlined 52px
                OutlinedButton.icon(
                  onPressed: () async {
                    await _persistOrUpdateToken(isRevoked: true);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Đã thu hồi quyền truy cập mã QR thành công!',
                          style: TextStyle(fontSize: 16, height: 1.4),
                        ),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.block_rounded,
                    size: 22,
                    color: AppColors.error,
                  ),
                  label: const Text(
                    'Thu Hồi Quyền Truy Cập Ngay',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.error,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.error,
                    minimumSize: const Size(double.infinity, 52),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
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
          ),
        ],
      ),
    );
  }
}
