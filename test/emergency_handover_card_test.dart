import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:so_tay_y_te/core/di/injection_container.dart';
import 'package:so_tay_y_te/core/services/user_session_manager.dart';
import 'package:so_tay_y_te/core/theme/app_theme.dart';
import 'package:so_tay_y_te/core/utils/input_validators.dart';
import 'package:so_tay_y_te/domain/entities/medical_event.dart';
import 'package:so_tay_y_te/domain/entities/medicine.dart';
import 'package:so_tay_y_te/domain/entities/prescription.dart';
import 'package:so_tay_y_te/domain/entities/user_account.dart';
import 'package:so_tay_y_te/domain/repositories/auth_repository.dart';
import 'package:so_tay_y_te/domain/repositories/medical_record_repository.dart';
import 'package:so_tay_y_te/presentation/features/emergency_card/view/emergency_card_screen.dart';
import 'package:so_tay_y_te/presentation/features/emergency_card/viewmodel/emergency_card_viewmodel.dart';

class _InMemoryAuthRepo implements AuthRepository {
  UserAccount _user = UserAccount(
    id: 'usr_ice_1',
    patientCode: 'STYT-889900',
    fullName: 'Nguyễn Văn Minh',
    primaryContact: '0909112233',
    passwordHash: 'h',
    salt: 's',
    dateOfBirth: '1958-05-12',
    gender: 'Nam',
    bloodType: 'O+',
    createdAt: DateTime(2025, 1, 1),
  );

  final Map<String, dynamic> _details = {
    'height': '168',
    'weight': '64',
    'blood_type': 'O+',
    'allergies': 'Penicillin, Aspirin, Hải sản',
    'chronic_conditions': 'Tăng huyết áp, Đái tháo đường type 2, Bệnh mạch vành',
    'emergency_contact': 'Con trai - 0988123456',
    'organ_donor': 'ĐÃ ĐĂNG KÝ',
    'region': 'TP. Hồ Chí Minh',
    'cccd_number': '079058001234',
    'bhyt_number': 'DN4790123456789',
    'bhyt_facility': 'BV Chợ Rẫy',
    'special_history_note': 'Đã đặt stent mạch vành năm 2024',
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<UserAccount?> getActiveSession() async => _user;

  @override
  Future<Map<String, dynamic>?> getUserProfileDetails(String userId) async =>
      Map<String, dynamic>.from(_details);

  @override
  Future<UserAccount> updateUserProfile({
    required String userId,
    required String fullName,
    String? dateOfBirth,
    String? gender,
    String? bloodType,
    String? emergencyContact,
    String? allergies,
    String? chronicConditions,
    String? height,
    String? weight,
    String? organDonor,
    String? avatarUrl,
    String? region,
    String? cccdNumber,
    String? bhytNumber,
    String? bhytFacility,
  }) async {
    _user = _user.copyWith(
      fullName: fullName,
      dateOfBirth: dateOfBirth ?? _user.dateOfBirth,
      gender: gender ?? _user.gender,
      bloodType: bloodType ?? _user.bloodType,
      avatarUrl: avatarUrl ?? _user.avatarUrl,
    );
    if (height != null) _details['height'] = height;
    if (weight != null) _details['weight'] = weight;
    if (emergencyContact != null) _details['emergency_contact'] = emergencyContact;
    if (allergies != null) _details['allergies'] = allergies;
    if (chronicConditions != null) {
      _details['chronic_conditions'] = chronicConditions;
    }
    if (organDonor != null) _details['organ_donor'] = organDonor;
    if (region != null) _details['region'] = region;
    if (cccdNumber != null) _details['cccd_number'] = cccdNumber;
    if (bhytNumber != null) _details['bhyt_number'] = bhytNumber;
    if (bhytFacility != null) _details['bhyt_facility'] = bhytFacility;
    return _user;
  }
}

class _InMemoryMedicalRepo implements MedicalRecordRepository {
  @override
  Future<List<MedicalEvent>> getMedicalTimeline({
    String? userId,
    String? memberId,
  }) async {
    return [
      MedicalEvent(
        id: 'ev_1',
        userId: 'usr_ice_1',
        memberId: 'primary',
        title: 'Tái khám Tim mạch',
        date: DateTime.now().subtract(const Duration(days: 3)),
        type: MedicalEventType.generalCheckup,
        doctorName: 'BS.CKII Trần Hoàng Nam',
        prescription: Prescription(
          id: 'pres_1',
          doctorName: 'BS.CKII Trần Hoàng Nam',
          issuedDate: DateTime.now().subtract(const Duration(days: 3)),
          durationDays: 30,
          status: 'active',
          medicines: const [
            Medicine(
              id: 'm1',
              name: 'Amlodipin',
              dosage: '5mg',
              frequency: '1 viên/ngày',
            ),
            Medicine(
              id: 'm2',
              name: 'Metformin',
              dosage: '500mg',
              frequency: '2 lần/ngày',
            ),
          ],
        ),
      ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    AppSessionNotifier.instance.resetActiveMember();
    sl.registerSingleton<AuthRepository>(_InMemoryAuthRepo());
    sl.registerSingleton<MedicalRecordRepository>(_InMemoryMedicalRepo());
  });

  tearDown(() async {
    await sl.reset();
  });

  test('InputValidators validates CCCD and BHYT formats correctly', () {
    expect(InputValidators.validateCccd(''), isNull);
    expect(InputValidators.validateCccd('079058001234'), isNull);
    expect(InputValidators.validateCccd('024567891'), isNull);
    expect(InputValidators.validateCccd('12345'), isNotNull);

    expect(InputValidators.validateBhyt(''), isNull);
    expect(InputValidators.validateBhyt('DN4790123456789'), isNull);
    expect(InputValidators.validateBhyt('0123456789'), isNull);
    expect(InputValidators.validateBhyt('ABC'), isNotNull);
  });

  test('EmergencyCardViewModel loads and updates CCCD, BHYT, biometrics, allergies, conditions and meds', () async {
    final vm = EmergencyCardViewModel();
    await vm.loadProfile();

    final p = vm.state.patient;
    expect(p.fullName, 'Nguyễn Văn Minh');
    expect(p.bloodType, 'O+');
    expect(p.rhFactor, 'Rh Dương');
    expect(p.height, '168 cm');
    expect(p.weight, '64 kg');
    expect(p.cccdNumber, '079058001234');
    expect(p.bhytNumber, 'DN4790123456789');
    expect(p.bhytFacility, 'BV Chợ Rẫy');
    expect(p.allergyItems, containsAll(['Penicillin', 'Aspirin', 'Hải sản']));
    expect(vm.state.chronicConditions.map((c) => c.title),
        containsAll(['Tăng huyết áp', 'Đái tháo đường type 2', 'Bệnh mạch vành']));
    expect(p.activeMedications,
        containsAll(['Amlodipin (5mg)', 'Metformin (500mg)']));
    expect(p.specialHistoryNote, 'Đã đặt stent mạch vành năm 2024');

    await vm.updateEmergencyProfile(
      fullName: 'Nguyễn Văn Minh',
      cccdNumber: '079058999888',
      bhytNumber: 'HC4790001112223',
      bhytFacility: 'BV Đại học Y Dược',
      weight: '66',
      height: '169',
    );

    expect(vm.state.patient.cccdNumber, '079058999888');
    expect(vm.state.patient.bhytNumber, 'HC4790001112223');
    expect(vm.state.patient.bhytFacility, 'BV Đại học Y Dược');
    expect(vm.state.patient.weight, '66 kg');
    expect(vm.state.patient.height, '169 cm');
  });

  testWidgets(
      'EmergencyCardScreen renders unified patient handover card cleanly at 360px',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const EmergencyCardScreen(showBottomNav: false),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Nguyễn Văn Minh'), findsOneWidget);
    expect(find.text('O+'), findsOneWidget);
    expect(find.text('64 kg'), findsOneWidget);
    expect(find.text('168 cm'), findsOneWidget);
    expect(find.text('079058001234'), findsOneWidget);
    expect(find.text('DN4790123456789'), findsOneWidget);
    expect(find.text('Penicillin'), findsOneWidget);
    expect(find.text('Tăng huyết áp'), findsOneWidget);
    expect(find.text('• Amlodipin (5mg)'), findsOneWidget);
    expect(find.text('Đưa nhân viên y tế xem'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
