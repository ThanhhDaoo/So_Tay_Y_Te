/// Thông tin liên hệ khẩn cấp (ICE, bác sĩ điều trị, tổng đài 115).
class EmergencyContactInfo {
  final String label;
  final String name;
  final String phone;

  const EmergencyContactInfo({
    required this.label,
    required this.name,
    required this.phone,
  });
}

/// Thông tin tổng quan bệnh nhân hiển thị trên thẻ cấp cứu.
class PatientSnapshotInfo {
  final String memberId;
  final String relationship;
  final String fullName;
  final String demographics;
  final String dobRaw;
  final String genderRaw;
  final String bloodType;
  final String rhFactor;
  final String height;
  final String weight;
  final String heightRaw;
  final String weightRaw;
  final String bmiText;
  final String cccdNumber;
  final String bhytNumber;
  final String bhytFacility;
  final String patientCode;
  final String region;
  final String organDonorStatus;
  final String specialHistoryNote;
  final List<String> activeMedications;
  final List<String> allergyItems;
  final String allergiesRaw;
  final String chronicConditionsRaw;
  final String avatarAsset;

  const PatientSnapshotInfo({
    this.memberId = 'primary',
    this.relationship = 'Bản thân',
    required this.fullName,
    required this.demographics,
    this.dobRaw = '',
    this.genderRaw = 'Chưa rõ',
    required this.bloodType,
    required this.rhFactor,
    required this.height,
    required this.weight,
    this.heightRaw = '',
    this.weightRaw = '',
    this.bmiText = '',
    this.cccdNumber = '',
    this.bhytNumber = '',
    this.bhytFacility = '',
    this.patientCode = '',
    this.region = '',
    required this.organDonorStatus,
    this.specialHistoryNote = '',
    this.activeMedications = const [],
    this.allergyItems = const [],
    this.allergiesRaw = '',
    this.chronicConditionsRaw = '',
    required this.avatarAsset,
  });

  PatientSnapshotInfo copyWith({
    String? memberId,
    String? relationship,
    String? fullName,
    String? demographics,
    String? dobRaw,
    String? genderRaw,
    String? bloodType,
    String? rhFactor,
    String? height,
    String? weight,
    String? heightRaw,
    String? weightRaw,
    String? bmiText,
    String? cccdNumber,
    String? bhytNumber,
    String? bhytFacility,
    String? patientCode,
    String? region,
    String? organDonorStatus,
    String? specialHistoryNote,
    List<String>? activeMedications,
    List<String>? allergyItems,
    String? allergiesRaw,
    String? chronicConditionsRaw,
    String? avatarAsset,
  }) {
    return PatientSnapshotInfo(
      memberId: memberId ?? this.memberId,
      relationship: relationship ?? this.relationship,
      fullName: fullName ?? this.fullName,
      demographics: demographics ?? this.demographics,
      dobRaw: dobRaw ?? this.dobRaw,
      genderRaw: genderRaw ?? this.genderRaw,
      bloodType: bloodType ?? this.bloodType,
      rhFactor: rhFactor ?? this.rhFactor,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      heightRaw: heightRaw ?? this.heightRaw,
      weightRaw: weightRaw ?? this.weightRaw,
      bmiText: bmiText ?? this.bmiText,
      cccdNumber: cccdNumber ?? this.cccdNumber,
      bhytNumber: bhytNumber ?? this.bhytNumber,
      bhytFacility: bhytFacility ?? this.bhytFacility,
      patientCode: patientCode ?? this.patientCode,
      region: region ?? this.region,
      organDonorStatus: organDonorStatus ?? this.organDonorStatus,
      specialHistoryNote: specialHistoryNote ?? this.specialHistoryNote,
      activeMedications: activeMedications ?? this.activeMedications,
      allergyItems: allergyItems ?? this.allergyItems,
      allergiesRaw: allergiesRaw ?? this.allergiesRaw,
      chronicConditionsRaw: chronicConditionsRaw ?? this.chronicConditionsRaw,
      avatarAsset: avatarAsset ?? this.avatarAsset,
    );
  }
}

/// Cảnh báo dị ứng thuốc nghiêm trọng.
class DrugAllergyWarning {
  final String severityBadge;
  final String title;
  final String description;
  final bool isSevere;

  const DrugAllergyWarning({
    required this.severityBadge,
    required this.title,
    required this.description,
    this.isSevere = false,
  });
}

/// Một mục bệnh nền mãn tính cốt lõi.
class ChronicConditionItem {
  final String title;
  final String badgeLabel;
  final String note;
  final String iconAsset;
  final bool isCriticalBadge;

  const ChronicConditionItem({
    required this.title,
    required this.badgeLabel,
    required this.note,
    required this.iconAsset,
    this.isCriticalBadge = false,
  });
}

/// State bất biến cho màn hình Thẻ Cấp Cứu Khẩn Cấp (ICE).
class EmergencyCardState {
  final EmergencyContactInfo primaryContact;
  final EmergencyContactInfo doctorContact;
  final EmergencyContactInfo hotline115;
  final PatientSnapshotInfo patient;
  final DrugAllergyWarning allergyWarning;
  final List<ChronicConditionItem> chronicConditions;
  final String verifiedFooterText;
  final bool isLockScreenWidgetEnabled;
  final int selectedNavIndex;
  final String? lastActionMessage;

  const EmergencyCardState({
    required this.primaryContact,
    required this.doctorContact,
    required this.hotline115,
    required this.patient,
    required this.allergyWarning,
    required this.chronicConditions,
    required this.verifiedFooterText,
    this.isLockScreenWidgetEnabled = true,
    this.selectedNavIndex = 2,
    this.lastActionMessage,
  });

  factory EmergencyCardState.initial() {
    return const EmergencyCardState(
      primaryContact: EmergencyContactInfo(
        label: 'NGƯỜI THÂN KHẨN CẤP (ICE)',
        name: 'Chưa thiết lập',
        phone: '',
      ),
      doctorContact: EmergencyContactInfo(
        label: 'BS ĐIỀU TRỊ',
        name: 'Chưa thiết lập',
        phone: '',
      ),
      hotline115: EmergencyContactInfo(
        label: 'TỔNG ĐÀI',
        name: 'CẤP CỨU 115',
        phone: '115',
      ),
      patient: PatientSnapshotInfo(
        fullName: 'Chưa cập nhật',
        demographics: 'Chưa cập nhật thông tin',
        bloodType: '--',
        rhFactor: 'Chưa rõ',
        height: '-- cm',
        weight: '-- kg',
        organDonorStatus: 'CHƯA ĐĂNG KÝ',
        avatarAsset: 'assets/images/img_patient_avatar.png',
      ),
      allergyWarning: DrugAllergyWarning(
        severityBadge: 'AN TOÀN',
        title: 'Chưa ghi nhận dị ứng thuốc',
        description:
            'Hồ sơ chưa có thông tin cảnh báo dị ứng thuốc hoặc sốc phản vệ nguy hiểm.',
        isSevere: false,
      ),
      chronicConditions: [],
      verifiedFooterText: 'Hồ sơ cá nhân • Chưa liên kết CSYT',
      isLockScreenWidgetEnabled: true,
      selectedNavIndex: 2,
    );
  }

  EmergencyCardState copyWith({
    EmergencyContactInfo? primaryContact,
    EmergencyContactInfo? doctorContact,
    EmergencyContactInfo? hotline115,
    PatientSnapshotInfo? patient,
    DrugAllergyWarning? allergyWarning,
    List<ChronicConditionItem>? chronicConditions,
    String? verifiedFooterText,
    bool? isLockScreenWidgetEnabled,
    int? selectedNavIndex,
    String? lastActionMessage,
    bool clearActionMessage = false,
  }) {
    return EmergencyCardState(
      primaryContact: primaryContact ?? this.primaryContact,
      doctorContact: doctorContact ?? this.doctorContact,
      hotline115: hotline115 ?? this.hotline115,
      patient: patient ?? this.patient,
      allergyWarning: allergyWarning ?? this.allergyWarning,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      verifiedFooterText: verifiedFooterText ?? this.verifiedFooterText,
      isLockScreenWidgetEnabled:
          isLockScreenWidgetEnabled ?? this.isLockScreenWidgetEnabled,
      selectedNavIndex: selectedNavIndex ?? this.selectedNavIndex,
      lastActionMessage: clearActionMessage
          ? null
          : (lastActionMessage ?? this.lastActionMessage),
    );
  }
}

