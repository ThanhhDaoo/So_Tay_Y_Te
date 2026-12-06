import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:so_tay_y_te/domain/entities/daily_vital_log.dart';
import 'package:so_tay_y_te/domain/entities/medical_event.dart';
import 'package:so_tay_y_te/domain/entities/user_account.dart';
import 'package:so_tay_y_te/domain/repositories/auth_repository.dart';
import 'package:so_tay_y_te/domain/repositories/elder_care_repository.dart';
import 'package:so_tay_y_te/domain/repositories/medical_record_repository.dart';
import 'package:so_tay_y_te/presentation/features/health_videos/view/video_player_detail_screen.dart';
import 'package:so_tay_y_te/presentation/features/vital_reports/view/vital_reports_screen.dart';
import 'package:so_tay_y_te/presentation/features/vital_reports/viewmodel/vital_reports_state.dart';
import 'package:so_tay_y_te/presentation/features/vital_reports/viewmodel/vital_reports_viewmodel.dart';

class _MockMedicalRepoForTabs implements MedicalRecordRepository {
  final List<MedicalEvent> items;
  _MockMedicalRepoForTabs(this.items);

  @override
  Future<List<MedicalEvent>> getMedicalTimeline({String? userId, String? memberId}) async => items;
  @override
  Future<MedicalEvent?> getMedicalEventById(String id) async => null;
  @override
  Future<void> saveMedicalEvent(MedicalEvent event) async => items.add(event);
  @override
  Future<void> deleteMedicalEvent(String id) async => items.removeWhere((e) => e.id == id);
  @override
  Future<String> exportHealthPdf() async => 'out.pdf';
}

class _MockAuthRepoWithBodyMetrics implements AuthRepository {
  final UserAccount _user = UserAccount(
    id: 'usr_bmi',
    patientCode: 'STYT-555555',
    fullName: 'Trần Văn Bình',
    primaryContact: '0909123456',
    passwordHash: '',
    salt: '',
    createdAt: DateTime(2025, 1, 1),
  );
  String height = '165';
  String weight = '64.8';

  @override
  Future<UserAccount?> getActiveSession() async => _user;

  @override
  Future<Map<String, dynamic>?> getUserProfileDetails(String userId) async => {
        'height': height,
        'weight': weight,
        'allergies': 'Không có',
      };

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
    if (height != null) this.height = height;
    if (weight != null) this.weight = weight;
    return _user;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _InMemoryElderRepoForVitals implements ElderCareRepository {
  final List<DailyVitalLog> logs = [];

  @override
  Future<List<DailyVitalLog>> getRecentVitalLogs({
    String? userId,
    String? memberId,
    int limit = 60,
  }) async =>
      List.unmodifiable(logs);

  @override
  Future<DailyVitalLog> saveDailyBloodGlucose({
    required double mmolPerLiter,
    String? note,
    String? userId,
    String? memberId,
  }) async {
    final now = DateTime.now();
    final log = DailyVitalLog(
      id: 'gl_${logs.length + 1}',
      dateKey: DailyVitalLog.formatDateKey(now),
      measuredAt: now,
      bloodGlucose: mmolPerLiter,
      vitalKind: 'blood_glucose',
      statusLevel: BloodPressureLevel.normal,
    );
    logs.add(log);
    return log;
  }

  @override
  Future<DailyVitalLog> saveDailyWeightAndHeight({
    required double weightKg,
    double? heightCm,
    String? note,
    String? userId,
    String? memberId,
  }) async {
    final now = DateTime.now();
    final log = DailyVitalLog(
      id: 'bmi_${logs.length + 1}',
      dateKey: DailyVitalLog.formatDateKey(now),
      measuredAt: now,
      weightKg: weightKg,
      heightCm: heightCm,
      vitalKind: 'weight_bmi',
      statusLevel: BloodPressureLevel.normal,
    );
    logs.add(log);
    return log;
  }

  @override
  Future<DailyVitalLog> saveDailyBloodPressure({
    required int systolic,
    required int diastolic,
    int? heartRate,
    String source = 'manual',
    String? imagePath,
    String? note,
    String? userId,
    String? memberId,
    bool syncToMedicalTimeline = true,
  }) async {
    final now = DateTime.now();
    final log = DailyVitalLog(
      id: 'bp_${logs.length + 1}',
      dateKey: DailyVitalLog.formatDateKey(now),
      measuredAt: now,
      systolic: systolic,
      diastolic: diastolic,
      heartRate: heartRate,
      statusLevel: DailyVitalLog.evaluateLevel(systolic, diastolic),
    );
    logs.add(log);
    return log;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('VitalReportsScreen renders all core clinical report sections', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: VitalReportsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Header
    expect(find.text('Báo Cáo Sinh Hiệu'), findsOneWidget);
    expect(find.text('Báo Cáo Sinh Hiệu Lâm Sàng'), findsOneWidget);
    expect(find.text('WHO Clinical Grade'), findsOneWidget);
    expect(find.text('Chuẩn A4'), findsOneWidget);

    // Verify Metric tabs
    expect(find.text('Huyết áp'), findsOneWidget);
    expect(find.text('Đường huyết'), findsOneWidget);
    expect(find.text('Nhịp tim'), findsOneWidget);
    expect(find.text('BMI & Cân'), findsOneWidget);

    // Verify Latest Measure
    expect(find.text('118/78'), findsAtLeastNWidgets(1));
    expect(find.text('Tối ưu (WHO)'), findsOneWidget);
    expect(find.text('96%'), findsOneWidget);

    // Verify A4 Preview Section
    expect(find.text('Xuất Bệnh Án A4 Chuẩn Y Tế'), findsOneWidget);
    expect(find.text('CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM'), findsOneWidget);
    expect(find.text('HỆ THỐNG MEDVAULT EHR'), findsOneWidget);
    expect(find.textContaining('PENICILLIN'), findsOneWidget);

    // Verify Action Buttons
    expect(find.text('Xuất PDF Bệnh Án (A4 chuẩn y khoa)'), findsOneWidget);
    expect(find.text('In AirPrint'), findsOneWidget);
    expect(find.text('Gửi Bác Sĩ'), findsOneWidget);

    // Switch metric tab to 'Đường huyết'
    await tester.tap(find.text('Đường huyết'));
    await tester.pumpAndSettle();

    // Switch timeframe to 'Tháng'
    await tester.tap(find.text('Tháng'));
    await tester.pumpAndSettle();

    // Scroll to action button and tap export PDF
    final exportBtn = find.text('Xuất PDF Bệnh Án (A4 chuẩn y khoa)');
    await tester.ensureVisible(exportBtn);
    await tester.pumpAndSettle();
    await tester.tap(exportBtn);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Verify notification snackbar
    expect(find.textContaining('thành công'), findsOneWidget);
  });

  test('VitalReportsViewModel computes real Glucose, Heart Rate & BMI/Weight series', () async {
    final now = DateTime.now();
    final medicalRepo = _MockMedicalRepoForTabs([
      MedicalEvent(
        id: 'ev1',
        title: 'Khám định kỳ',
        date: now.subtract(const Duration(days: 2)),
        type: MedicalEventType.generalCheckup,
        bloodPressure: '122/80',
        heartRate: '74',
        bloodGlucose: '5.4',
        weight: '64.0',
      ),
      MedicalEvent(
        id: 'ev2',
        title: 'Kiểm tra đường huyết',
        date: now.subtract(const Duration(days: 1)),
        type: MedicalEventType.generalCheckup,
        bloodPressure: '118/76',
        heartRate: '70',
        bloodGlucose: '108', // mg/dL -> tự quy đổi 6.0 mmol/L
      ),
    ]);
    final authRepo = _MockAuthRepoWithBodyMetrics();
    final elderRepo = _InMemoryElderRepoForVitals();

    final vm = VitalReportsViewModel(
      repository: medicalRepo,
      authRepository: authRepo,
      elderCareRepository: elderRepo,
    );
    await vm.loadClinicalData();

    // 1. Đường huyết (mmol/L + quy đổi từ mg/dL)
    vm.selectMetric(VitalMetricType.bloodGlucose);
    expect(vm.state.chartPoints.length, 2);
    expect(vm.state.latestValue, '6.0');
    expect(vm.state.latestUnit, 'mmol/L');
    expect(vm.state.latestClassification, 'Tiền đái tháo đường');

    // Ghi nhận đường huyết mới (5.2 mmol/L)
    await vm.recordBloodGlucose(value: 5.2);
    expect(vm.state.chartPoints.length, 3);
    expect(vm.state.latestValue, '5.2');
    expect(vm.state.latestClassification, 'Ổn định (WHO)');

    // 2. Nhịp tim (single curve, không có đường phụ giả 60)
    vm.selectMetric(VitalMetricType.heartRate);
    expect(vm.state.chartPoints.length, 2);
    expect(vm.state.chartPoints.last.resolvedSecondary, isNull);
    expect(vm.state.latestValue, '70');
    expect(vm.state.latestUnit, 'bpm');

    // 3. BMI & Cân nặng (tính theo chiều cao 165cm + cân nặng)
    vm.selectMetric(VitalMetricType.bmiAndWeight);
    expect(vm.state.chartPoints.isNotEmpty, isTrue);
    expect(vm.state.latestUnit, 'kg/m²');
    expect(vm.state.latestValue, '23.5'); // 64.0 / (1.65^2) = 23.5

    await vm.recordWeightAndHeight(weightKg: 60.0, heightCm: 165);
    expect(vm.state.latestValue, '22.0'); // 60 / (1.65^2) = 22.0
    expect(vm.state.latestClassification, 'Cân đối (WHO)');

    // 4. Tuân thủ, tần suất, lịch đo & chữ ký SHA-256 đều được tính từ dữ liệu thật (không dùng '96%' / 'SHA256: 7f8a9...b401')
    expect(vm.state.compliancePercent, isNot('96%'));
    expect(vm.state.monitoringFrequency, contains('lần đo'));
    expect(vm.state.signatureSha256, isNot('SHA256: 7f8a9...b401'));
    expect(vm.state.signatureSha256, startsWith('SHA256: '));
  });

  test('VideoPlayerDetailScreen extracts YouTube IDs & detects direct video URLs', () {
    expect(
      VideoPlayerDetailScreen.extractYouTubeId('https://www.youtube.com/watch?v=_RvyXqO6MNU'),
      '_RvyXqO6MNU',
    );
    expect(
      VideoPlayerDetailScreen.extractYouTubeId('https://youtu.be/kpSkoXRrZnE?si=abc'),
      'kpSkoXRrZnE',
    );
    expect(
      VideoPlayerDetailScreen.extractYouTubeId('https://www.youtube.com/shorts/abcDEF12345'),
      'abcDEF12345',
    );
    expect(
      VideoPlayerDetailScreen.isDirectMediaUrl('https://cdn.example.com/exercise.mp4?token=1'),
      isTrue,
    );
    expect(
      VideoPlayerDetailScreen.isDirectMediaUrl('https://www.youtube.com/watch?v=kpSkoXRrZnE'),
      isFalse,
    );
  });

  test('VideoPlayerDetailScreen configures strict referrer & watch-page fallback for YouTube embeds', () {
    final html = VideoPlayerDetailScreen.buildYouTubeEmbedHtml('kpSkoXRrZnE');
    expect(
      html,
      contains('<meta name="referrer" content="strict-origin-when-cross-origin">'),
    );
    expect(html, contains("origin: '${VideoPlayerDetailScreen.playerOrigin}'"));
    expect(html, isNot(contains("origin: 'https://www.youtube.com'")));
    expect(html, contains('enablejsapi: 1'));
    expect(html, contains('script_load_failed'));

    expect(VideoPlayerDetailScreen.shouldFallbackToWatchPage(153), isTrue);
    expect(VideoPlayerDetailScreen.shouldFallbackToWatchPage('150'), isTrue);
    expect(VideoPlayerDetailScreen.shouldFallbackToWatchPage(101), isTrue);
    expect(VideoPlayerDetailScreen.shouldFallbackToWatchPage(152), isTrue);
    expect(VideoPlayerDetailScreen.shouldFallbackToWatchPage('timeout'), isTrue);
    expect(VideoPlayerDetailScreen.shouldFallbackToWatchPage('script_load_failed'), isTrue);
    expect(VideoPlayerDetailScreen.shouldFallbackToWatchPage(100), isFalse);
    expect(VideoPlayerDetailScreen.shouldFallbackToWatchPage(null), isFalse);
  });
}
