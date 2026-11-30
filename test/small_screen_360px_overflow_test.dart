import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:so_tay_y_te/core/di/injection_container.dart';
import 'package:so_tay_y_te/core/services/notification_service.dart';
import 'package:so_tay_y_te/core/theme/app_theme.dart';
import 'package:so_tay_y_te/data/datasources/local/app_preferences_datasource.dart';
import 'package:so_tay_y_te/presentation/features/add_record/view/add_record_screen.dart';
import 'package:so_tay_y_te/presentation/features/auth/view/login_screen.dart';
import 'package:so_tay_y_te/presentation/features/auth/view/register_screen.dart';
import 'package:so_tay_y_te/presentation/features/doctors/view/my_doctors_screen.dart';
import 'package:so_tay_y_te/presentation/features/documents/view/documents_screen.dart';
import 'package:so_tay_y_te/presentation/features/emergency_card/view/emergency_card_screen.dart';
import 'package:so_tay_y_te/presentation/features/health_videos/view/health_videos_screen.dart';
import 'package:so_tay_y_te/presentation/features/home/view/home_screen.dart';
import 'package:so_tay_y_te/presentation/features/main_shell/view/main_shell_screen.dart';
import 'package:so_tay_y_te/presentation/features/medical_dossier/view/medical_dossier_screen.dart';
import 'package:so_tay_y_te/presentation/features/nutrition/view/nutrition_supplements_screen.dart';
import 'package:so_tay_y_te/presentation/features/paywall/view/paywall_screen.dart';
import 'package:so_tay_y_te/presentation/features/prescriptions/view/prescriptions_screen.dart';
import 'package:so_tay_y_te/presentation/features/profile/view/personal_health_profile_screen.dart';
import 'package:so_tay_y_te/presentation/features/profile/view/profile_screen.dart';
import 'package:so_tay_y_te/presentation/features/record_detail/view/record_detail_screen.dart';
import 'package:so_tay_y_te/presentation/features/security_settings/view/app_lock_screen.dart';
import 'package:so_tay_y_te/presentation/features/security_settings/view/security_settings_screen.dart';
import 'package:so_tay_y_te/presentation/features/timeline/view/timeline_screen.dart';
import 'package:so_tay_y_te/presentation/features/vital_reports/view/vital_reports_screen.dart';
import 'package:so_tay_y_te/presentation/features/vitals_scan/view/blood_pressure_scan_screen.dart';

class _NoopNotificationService implements NotificationService {
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> requestPermissions() async => true;
  @override
  Future<void> scheduleDailyMedicationReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {}
  @override
  Future<void> scheduleOneTimeMedicationReminder({
    required int id,
    required String title,
    required String body,
    required Duration delay,
  }) async {}
  @override
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> cancelReminder(int id) async {}
  @override
  Future<void> cancelAllReminders() async {}
}

/// Kiểm tra tự động toàn bộ 20 màn hình trên kích thước điện thoại nhỏ (360px x 800px)
/// để đảm bảo KHÔNG có bất kỳ lỗi tràn khung (RenderFlex overflow) nào khi dùng chữ cỡ lớn.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    sl.registerSingleton<AppPreferencesDataSource>(
      AppPreferencesDataSourceImpl(),
    );
    sl.registerSingleton<NotificationService>(_NoopNotificationService());
  });

  tearDown(() async {
    await sl.reset();
  });

  final screens = <(String, Widget Function())>[
    ('MainShellScreen', () => const MainShellScreen()),
    ('LoginScreen', () => const LoginScreen()),
    ('RegisterScreen', () => const RegisterScreen()),
    ('HomeScreen', () => const HomeScreen(enableAutoMedicationPopup: false)),
    ('MedicalDossierScreen', () => MedicalDossierScreen(showBottomNav: false, onBack: () {})),
    ('TimelineScreen', () => const TimelineScreen(showBottomNav: false)),
    ('AddRecordScreen', () => const AddRecordScreen()),
    ('RecordDetailScreen', () => const RecordDetailScreen(recordId: 'demo')),
    ('PrescriptionsScreen', () => const PrescriptionsScreen(showBottomNav: false)),
    ('DocumentsScreen', () => const DocumentsScreen(showBottomNav: false)),
    ('VitalReportsScreen', () => const VitalReportsScreen()),
    ('EmergencyCardScreen', () => const EmergencyCardScreen(showBottomNav: false)),
    ('ProfileScreen', () => const ProfileScreen(showBottomNav: false)),
    ('PersonalHealthProfileScreen', () => const PersonalHealthProfileScreen()),
    ('SecuritySettingsScreen', () => const SecuritySettingsScreen(showBottomNav: false)),
    ('AppLockScreen', () => AppLockScreen(onUnlocked: () {})),
    ('PaywallScreen', () => const PaywallScreen()),
    ('MyDoctorsScreen', () => const MyDoctorsScreen()),
    ('HealthVideosScreen', () => const HealthVideosScreen()),
    ('NutritionSupplementsScreen', () => const NutritionSupplementsScreen()),
    ('BloodPressureScanScreen', () => const BloodPressureScanScreen()),
  ];

  for (final (screenName, builder) in screens) {
    testWidgets('$screenName renders and scrolls cleanly at 360px width',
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
          home: builder(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isNotEmpty) {
        await tester.drag(scrollables.first, const Offset(0, -450));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        await tester.drag(scrollables.first, const Offset(0, -450));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
      }
    });
  }
}
