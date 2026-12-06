import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/user_session_manager.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../../domain/repositories/elder_care_repository.dart';
import '../../../../domain/repositories/medical_record_repository.dart';
import 'emergency_card_state.dart';

/// ViewModel quản lý trạng thái và tương tác cho màn hình Thẻ Cấp Cứu Khẩn Cấp (ICE).
class EmergencyCardViewModel extends ChangeNotifier {
  EmergencyCardState _state = EmergencyCardState.initial();

  EmergencyCardViewModel() {
    loadProfile();
    AppSessionNotifier.instance.addListener(_onSessionChanged);
  }

  void _onSessionChanged() {
    loadProfile();
  }

  @override
  void dispose() {
    AppSessionNotifier.instance.removeListener(_onSessionChanged);
    super.dispose();
  }

  EmergencyCardState get state => _state;

  List<String> _splitMedicalList(String? raw) {
    if (raw == null) return const [];
    final trimmed = raw.trim();
    if (trimmed.isEmpty ||
        trimmed.toLowerCase() == 'không có' ||
        trimmed.toLowerCase() == 'chưa ghi nhận') {
      return const [];
    }
    return trimmed
        .split(RegExp(r'[,;\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  String _formatDemographics(String? genderRaw, String? dobRaw) {
    final g = (genderRaw ?? '').trim();
    final gender = (g.isNotEmpty && g != 'Chưa rõ') ? g : '';
    final rawDob = (dobRaw ?? '').trim();
    String dobDisplay = '';
    if (rawDob.isNotEmpty && rawDob != 'Chưa rõ') {
      final ymd = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(rawDob);
      if (ymd != null) {
        final y = int.parse(ymd.group(1)!);
        final m = int.parse(ymd.group(2)!);
        final d = int.parse(ymd.group(3)!);
        final birth = DateTime(y, m, d);
        final now = DateTime.now();
        int age = now.year - birth.year;
        if (now.month < birth.month ||
            (now.month == birth.month && now.day < birth.day)) {
          age--;
        }
        final dateStr =
            '${d.toString().padLeft(2, "0")}/${m.toString().padLeft(2, "0")}/$y';
        dobDisplay = (age >= 0 && age <= 130) ? '$dateStr ($age tuổi)' : dateStr;
      } else {
        dobDisplay = rawDob;
      }
    }
    if (gender.isNotEmpty && dobDisplay.isNotEmpty) {
      return '$gender • $dobDisplay';
    }
    if (dobDisplay.isNotEmpty) return dobDisplay;
    if (gender.isNotEmpty) return gender;
    return 'Chưa cập nhật ngày sinh';
  }

  String _computeBmiText(String? heightRaw, String? weightRaw) {
    final h = double.tryParse((heightRaw ?? '').replaceAll(',', '.').trim());
    final w = double.tryParse((weightRaw ?? '').replaceAll(',', '.').trim());
    if (h == null || w == null || h <= 0 || w <= 0) return '';
    final bmi = w / ((h / 100) * (h / 100));
    final label = bmi < 18.5
        ? 'Thiếu cân'
        : (bmi < 25.0 ? 'Bình thường' : (bmi < 30.0 ? 'Thừa cân' : 'Béo phì'));
    return '${bmi.toStringAsFixed(1)} ($label)';
  }

  Future<({EmergencyContactInfo doctor, List<String> meds})> _loadClinicalEventsInfo({
    required String userId,
    required String memberId,
    required EmergencyContactInfo fallbackDoctor,
  }) async {
    EmergencyContactInfo doctorIce = fallbackDoctor;
    final activeMeds = <String>[];
    final seenMeds = <String>{};

    if (sl.isRegistered<MedicalRecordRepository>()) {
      try {
        final events = await sl<MedicalRecordRepository>().getMedicalTimeline(
          userId: userId,
          memberId: memberId,
        );
        for (final e in events) {
          if (doctorIce.name == 'Chưa thiết lập') {
            final docName = e.doctorName?.trim() ?? e.prescription?.doctorName.trim() ?? '';
            if (docName.isNotEmpty) {
              doctorIce = EmergencyContactInfo(
                label: 'BS ĐIỀU TRỊ',
                name: docName,
                phone: doctorIce.phone,
              );
            }
          }
          final pres = e.prescription;
          if (pres != null && !pres.isExpiredByDuration) {
            for (final m in pres.medicines) {
              final name = m.name.trim();
              if (name.isEmpty) continue;
              final dosage = m.dosage.trim();
              final label = dosage.isNotEmpty ? '$name ($dosage)' : name;
              if (seenMeds.add(label.toLowerCase())) {
                activeMeds.add(label);
              }
            }
          }
        }
      } catch (_) {}
    }

    return (doctor: doctorIce, meds: activeMeds);
  }

  Future<String> _loadSpecialHistoryNote({
    required String memberId,
    String? dbNote,
  }) async {
    final trimmedDb = (dbNote ?? '').trim();
    if (trimmedDb.isNotEmpty) return trimmedDb;
    if (sl.isRegistered<ElderCareRepository>()) {
      try {
        final note = await sl<ElderCareRepository>().getSpecialHistoryNote(
          memberId: memberId,
        );
        return note.trim();
      } catch (_) {}
    }
    return '';
  }

  Future<void> loadProfile() async {
    try {
      if (sl.isRegistered<AuthRepository>()) {
        final auth = sl<AuthRepository>();
        final session = await auth.getActiveSession();
        if (session != null) {
          final activeMemberId = AppSessionNotifier.instance.activeMemberId;
          if (activeMemberId != 'primary' && sl.isRegistered<DatabaseHelper>()) {
            final db = await sl<DatabaseHelper>().database;
            final famRows = await db.query(
              'family_members',
              where: 'id = ? AND user_id = ?',
              whereArgs: [activeMemberId, session.id],
              limit: 1,
            );
            if (famRows.isNotEmpty) {
              final fam = famRows.first;
              final famName = (fam['name'] as String?)?.trim() ?? 'Thành viên gia đình';
              final famRel = (fam['relationship'] as String?)?.trim() ?? 'Gia đình';
              final famBlood = (fam['blood_type'] as String?)?.trim() ?? 'Chưa rõ';
              final hasFamBlood = famBlood.isNotEmpty && famBlood != 'Chưa rõ';
              final famGender = (fam['gender'] as String?)?.trim() ?? 'Chưa rõ';
              final famDob = (fam['dob'] as String?)?.trim() ?? '';
              final famHeight = (fam['height'] as String?)?.trim() ?? '';
              final famWeight = (fam['weight'] as String?)?.trim() ?? '';
              final famPhone = (fam['phone'] as String?)?.trim() ?? '';
              final famAllergies = (fam['allergies'] as String?)?.trim() ?? '';
              final famConditions = (fam['chronic_conditions'] as String?)?.trim() ?? '';
              final famCccd = (fam['cccd_number'] as String?)?.trim() ?? '';
              final famBhyt = (fam['bhyt_number'] as String?)?.trim() ?? '';
              final famBhytFacility = (fam['bhyt_facility'] as String?)?.trim() ?? '';
              final famSpecialNote = await _loadSpecialHistoryNote(
                memberId: activeMemberId,
                dbNote: fam['special_history_note'] as String?,
              );
              final famAllergyItems = _splitMedicalList(famAllergies);
              final famConditionItems = _splitMedicalList(famConditions);

              final clinicalInfo = await _loadClinicalEventsInfo(
                userId: session.id,
                memberId: activeMemberId,
                fallbackDoctor: const EmergencyContactInfo(
                  label: 'BS ĐIỀU TRỊ',
                  name: 'Chưa thiết lập',
                  phone: '',
                ),
              );

              final fallbackIcePhone = !session.primaryContact.contains('@')
                  ? session.primaryContact
                  : '';
              final resolvedPhone = famPhone.isNotEmpty ? famPhone : fallbackIcePhone;

              _state = _state.copyWith(
                primaryContact: EmergencyContactInfo(
                  label: 'CHỦ HỒ SƠ / NGƯỜI GIÁM HỘ (ICE)',
                  name: resolvedPhone.isNotEmpty
                      ? (famPhone.isNotEmpty ? famPhone : session.fullName)
                      : 'Chưa thiết lập',
                  phone: resolvedPhone,
                ),
                doctorContact: clinicalInfo.doctor,
                allergyWarning: famAllergyItems.isNotEmpty
                    ? DrugAllergyWarning(
                        severityBadge: 'CẢNH BÁO',
                        title: 'Dị ứng: ${famAllergyItems.join(", ")}',
                        description:
                            'Cần đặc biệt lưu ý trước khi chỉ định thuốc hoặc can thiệp y tế.',
                        isSevere: true,
                      )
                    : const DrugAllergyWarning(
                        severityBadge: 'AN TOÀN',
                        title: 'Chưa ghi nhận dị ứng thuốc',
                        description: 'Hồ sơ thành viên chưa có cảnh báo dị ứng.',
                        isSevere: false,
                      ),
                chronicConditions: famConditionItems
                    .map(
                      (c) => ChronicConditionItem(
                        title: c,
                        badgeLabel: 'GHI NHẬN',
                        note: 'Theo dõi thường quy',
                        iconAsset: 'assets/icons/ic_condition_lungs.svg',
                      ),
                    )
                    .toList(),
                verifiedFooterText:
                    'Hồ sơ thành viên ($famRel) • Tự động đồng bộ theo hồ sơ y tế cá nhân',
                patient: _state.patient.copyWith(
                  memberId: activeMemberId,
                  relationship: famRel,
                  fullName: famName,
                  demographics: _formatDemographics(famGender, famDob),
                  dobRaw: famDob,
                  genderRaw: famGender,
                  bloodType: hasFamBlood ? famBlood : '--',
                  rhFactor: hasFamBlood
                      ? InputValidators.resolveRhFactor(famBlood)
                      : 'Chưa rõ',
                  height: famHeight.isNotEmpty ? '$famHeight cm' : '-- cm',
                  weight: famWeight.isNotEmpty ? '$famWeight kg' : '-- kg',
                  heightRaw: famHeight,
                  weightRaw: famWeight,
                  bmiText: _computeBmiText(famHeight, famWeight),
                  cccdNumber: famCccd,
                  bhytNumber: famBhyt,
                  bhytFacility: famBhytFacility,
                  patientCode: 'FAM-${activeMemberId.length >= 4 ? activeMemberId.substring(activeMemberId.length - 4) : activeMemberId}',
                  specialHistoryNote: famSpecialNote,
                  activeMedications: clinicalInfo.meds,
                  allergyItems: famAllergyItems,
                  allergiesRaw: famAllergyItems.join(', '),
                  chronicConditionsRaw: famConditionItems.join(', '),
                  avatarAsset:
                      (fam['avatar_asset'] as String?) ?? _state.patient.avatarAsset,
                ),
              );
              notifyListeners();
              return;
            }
          }

          final hasBlood = session.bloodType != null &&
              session.bloodType!.isNotEmpty &&
              session.bloodType != 'Chưa rõ';

          String heightRaw = '';
          String weightRaw = '';
          String heightStr = '-- cm';
          String weightStr = '-- kg';
          String organDonor = 'CHƯA ĐĂNG KÝ';
          String cccdNumber = '';
          String bhytNumber = '';
          String bhytFacility = '';
          String region = '';
          String specialNoteDb = '';
          EmergencyContactInfo primaryIce = const EmergencyContactInfo(
            label: 'NGƯỜI THÂN KHẨN CẤP (ICE)',
            name: 'Chưa thiết lập',
            phone: '',
          );
          List<String> allergyItems = const [];
          DrugAllergyWarning allergyWarn = const DrugAllergyWarning(
            severityBadge: 'AN TOÀN',
            title: 'Chưa ghi nhận dị ứng thuốc',
            description:
                'Hồ sơ chưa có thông tin cảnh báo dị ứng thuốc hoặc sốc phản vệ nguy hiểm.',
            isSevere: false,
          );
          List<String> conditionItems = const [];
          List<ChronicConditionItem> conditions = const [];

          final details = await auth.getUserProfileDetails(session.id);
          if (details != null) {
            final h = (details['height'] as String?)?.trim() ?? '';
            final w = (details['weight'] as String?)?.trim() ?? '';
            if (h.isNotEmpty) {
              heightRaw = h;
              heightStr = '$h cm';
            }
            if (w.isNotEmpty) {
              weightRaw = w;
              weightStr = '$w kg';
            }
            if (details['organ_donor'] != null) {
              organDonor = details['organ_donor'] as String;
            }
            cccdNumber = (details['cccd_number'] as String?)?.trim() ?? '';
            bhytNumber = (details['bhyt_number'] as String?)?.trim() ?? '';
            bhytFacility = (details['bhyt_facility'] as String?)?.trim() ?? '';
            region = (details['region'] as String?)?.trim() ?? '';
            specialNoteDb = (details['special_history_note'] as String?)?.trim() ?? '';

            final ice = details['emergency_contact'] as String?;
            if (ice != null && ice.trim().isNotEmpty) {
              if (!ice.contains('@')) {
                primaryIce = EmergencyContactInfo(
                  label: 'NGƯỜI THÂN KHẨN CẤP (ICE)',
                  name: ice.trim(),
                  phone: ice.trim(),
                );
              } else {
                // Tự động dọn dẹp nếu trước đó bị lưu nhầm email vào trường khẩn cấp ICE
                try {
                  await auth.updateUserProfile(
                    userId: session.id,
                    fullName: session.fullName,
                    emergencyContact: '',
                  );
                } catch (_) {}
              }
            }

            final all = details['allergies'] as String?;
            allergyItems = _splitMedicalList(all);
            if (allergyItems.isNotEmpty) {
              allergyWarn = DrugAllergyWarning(
                severityBadge: 'CẢNH BÁO',
                title: 'Dị ứng: ${allergyItems.join(", ")}',
                description:
                    'Cần đặc biệt lưu ý trước khi chỉ định thuốc hoặc can thiệp y tế.',
                isSevere: true,
              );
            }

            final cond = details['chronic_conditions'] as String?;
            conditionItems = _splitMedicalList(cond);
            if (conditionItems.isNotEmpty) {
              conditions = conditionItems
                  .map(
                    (c) => ChronicConditionItem(
                      title: c,
                      badgeLabel: 'GHI NHẬN',
                      note: 'Theo dõi thường quy',
                      iconAsset: 'assets/icons/ic_condition_lungs.svg',
                    ),
                  )
                  .toList();
            }
          }

          final specialNote = await _loadSpecialHistoryNote(
            memberId: 'primary',
            dbNote: specialNoteDb,
          );
          final clinicalInfo = await _loadClinicalEventsInfo(
            userId: session.id,
            memberId: 'primary',
            fallbackDoctor: _state.doctorContact,
          );

          _state = _state.copyWith(
            primaryContact: primaryIce,
            doctorContact: clinicalInfo.doctor,
            allergyWarning: allergyWarn,
            chronicConditions: conditions,
            verifiedFooterText: bhytNumber.isNotEmpty
                ? 'Hồ sơ cá nhân • BHYT: $bhytNumber'
                : 'Hồ sơ cá nhân • Mã ${session.patientCode}',
            patient: _state.patient.copyWith(
              memberId: 'primary',
              relationship: 'Bản thân',
              fullName: session.fullName.isNotEmpty ? session.fullName : 'Chưa cập nhật',
              demographics: _formatDemographics(session.gender, session.dateOfBirth),
              dobRaw: session.dateOfBirth ?? '',
              genderRaw: session.gender ?? 'Chưa rõ',
              bloodType: hasBlood ? session.bloodType! : '--',
              rhFactor: hasBlood
                  ? InputValidators.resolveRhFactor(session.bloodType)
                  : 'Chưa rõ',
              height: heightStr,
              weight: weightStr,
              heightRaw: heightRaw,
              weightRaw: weightRaw,
              bmiText: _computeBmiText(heightRaw, weightRaw),
              cccdNumber: cccdNumber,
              bhytNumber: bhytNumber,
              bhytFacility: bhytFacility,
              patientCode: session.patientCode,
              region: region,
              organDonorStatus: organDonor,
              specialHistoryNote: specialNote,
              activeMedications: clinicalInfo.meds,
              allergyItems: allergyItems,
              allergiesRaw: allergyItems.join(', '),
              chronicConditionsRaw: conditionItems.join(', '),
              avatarAsset: session.avatarUrl ?? _state.patient.avatarAsset,
            ),
          );
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  /// Cho phép cập nhật trực tiếp thông tin trên Thẻ Cấp Cứu và đồng bộ về Hồ sơ.
  Future<void> updateEmergencyProfile({
    required String fullName,
    String? dateOfBirth,
    String? gender,
    String? bloodType,
    String? height,
    String? weight,
    String? emergencyContact,
    String? allergies,
    String? chronicConditions,
    String? organDonor,
    String? region,
    String? avatarUrl,
    String? cccdNumber,
    String? bhytNumber,
    String? bhytFacility,
  }) async {
    final activeMemberId = _state.patient.memberId;
    if (activeMemberId != 'primary' && sl.isRegistered<DatabaseHelper>()) {
      final db = await sl<DatabaseHelper>().database;
      final updateValues = <String, dynamic>{
        'name': fullName.trim(),
      };
      if (dateOfBirth != null) updateValues['dob'] = dateOfBirth.trim();
      if (gender != null) updateValues['gender'] = gender.trim();
      if (bloodType != null) updateValues['blood_type'] = bloodType.trim();
      if (emergencyContact != null) updateValues['phone'] = emergencyContact.trim();
      if (allergies != null) updateValues['allergies'] = allergies.trim();
      if (chronicConditions != null) {
        updateValues['chronic_conditions'] = chronicConditions.trim();
      }
      if (height != null) updateValues['height'] = height.trim();
      if (weight != null) updateValues['weight'] = weight.trim();
      if (avatarUrl != null) updateValues['avatar_asset'] = avatarUrl.trim();
      if (cccdNumber != null) updateValues['cccd_number'] = cccdNumber.trim();
      if (bhytNumber != null) updateValues['bhyt_number'] = bhytNumber.trim();
      if (bhytFacility != null) updateValues['bhyt_facility'] = bhytFacility.trim();

      await db.update(
        'family_members',
        updateValues,
        where: 'id = ?',
        whereArgs: [activeMemberId],
      );
      AppSessionNotifier.instance.notifyProfileChanged();
      await loadProfile();
      return;
    }

    if (sl.isRegistered<AuthRepository>()) {
      final auth = sl<AuthRepository>();
      final session = await auth.getActiveSession();
      if (session != null) {
        await auth.updateUserProfile(
          userId: session.id,
          fullName: fullName,
          dateOfBirth: dateOfBirth,
          gender: gender,
          bloodType: bloodType,
          height: height,
          weight: weight,
          emergencyContact: emergencyContact,
          allergies: allergies,
          chronicConditions: chronicConditions,
          organDonor: organDonor,
          region: region,
          avatarUrl: avatarUrl,
          cccdNumber: cccdNumber,
          bhytNumber: bhytNumber,
          bhytFacility: bhytFacility,
        );
        AppSessionNotifier.instance.notifyProfileChanged(
          fullName: fullName,
          avatarUrl: avatarUrl,
        );
        await loadProfile();
      }
    }
  }

  /// Bật/tắt hiển thị thẻ ICE trên màn hình khóa.
  void toggleLockScreenWidget() {
    final nextValue = !_state.isLockScreenWidgetEnabled;
    _state = _state.copyWith(
      isLockScreenWidgetEnabled: nextValue,
      lastActionMessage: nextValue
          ? 'Đã bật hiển thị thẻ ICE trên màn hình khóa 24/7'
          : 'Đã tắt hiển thị thẻ ICE trên màn hình khóa',
    );
    notifyListeners();
  }

  /// Chuyển tab trên thanh điều hướng dưới cùng.
  void selectNavIndex(int index) {
    if (_state.selectedNavIndex == index) return;
    _state = _state.copyWith(selectedNavIndex: index);
    notifyListeners();
  }

  /// Kích hoạt gọi người thân khẩn cấp (ICE).
  Future<void> callPrimaryContact() async {
    final c = _state.primaryContact;
    final cleanPhone = c.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanPhone.isEmpty) {
      _state = _state.copyWith(
        lastActionMessage: 'Chưa thiết lập số điện thoại người thân khẩn cấp (ICE). Vui lòng cập nhật tại tab Hồ sơ.',
      );
      notifyListeners();
      return;
    }

    _state = _state.copyWith(
      lastActionMessage: 'Đang kết nối cuộc gọi tới ${c.name} ($cleanPhone)...',
    );
    notifyListeners();

    await _dialNumber(cleanPhone);
  }

  /// Kích hoạt gọi bác sĩ điều trị.
  Future<void> callDoctor() async {
    final c = _state.doctorContact;
    final cleanPhone = c.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanPhone.isEmpty) {
      _state = _state.copyWith(
        lastActionMessage:
            'Chưa có SĐT bác sĩ riêng — đang kết nối cuộc gọi tới Tổng đài Y tế 115...',
      );
      notifyListeners();
      await _dialNumber('115');
      return;
    }

    _state = _state.copyWith(
      lastActionMessage: 'Đang kết nối cuộc gọi tới ${c.name} ($cleanPhone)...',
    );
    notifyListeners();

    await _dialNumber(cleanPhone);
  }

  /// Kích hoạt gọi tổng đài cấp cứu 115.
  Future<void> callEmergency115() async {
    _state = _state.copyWith(
      lastActionMessage: 'Đang gọi Tổng đài Cấp cứu Quốc gia 115...',
    );
    notifyListeners();

    await _dialNumber('115');
  }

  Future<void> _dialNumber(String cleanPhone) async {
    final uri = Uri(scheme: 'tel', path: cleanPhone);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint('[EmergencyCard] _dialNumber($cleanPhone) error: $e');
    }
  }

  void clearActionMessage() {
    if (_state.lastActionMessage == null) return;
    _state = _state.copyWith(clearActionMessage: true);
    notifyListeners();
  }
}
