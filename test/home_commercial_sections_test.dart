import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:so_tay_y_te/core/di/injection_container.dart';
import 'package:so_tay_y_te/core/services/notification_service.dart';
import 'package:so_tay_y_te/core/theme/app_theme.dart';
import 'package:so_tay_y_te/data/datasources/local/app_preferences_datasource.dart';
import 'package:so_tay_y_te/presentation/features/home/view/home_screen.dart';

class _NoopNotifService implements NotificationService {
  @override
  Future<void> cancelAllReminders() async {}
  @override
  Future<void> cancelReminder(int id) async {}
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
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    sl.registerSingleton<AppPreferencesDataSource>(
      AppPreferencesDataSourceImpl(),
    );
    sl.registerSingleton<NotificationService>(_NoopNotifService());
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
      'HomeScreen shows 8 quick actions, promo carousel, commercial products, and daily tips at 360px',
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
        home: const HomeScreen(enableAutoMedicationPopup: false),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 8 quick actions in 2 rows
    expect(find.text('Quét máy đo'), findsOneWidget);
    expect(find.text('Ghi lần khám'), findsOneWidget);
    expect(find.text('Bác sĩ riêng'), findsOneWidget);
    expect(find.text('Biểu đồ'), findsAtLeastNWidgets(1));
    expect(find.text('Bệnh án cũ'), findsOneWidget);
    expect(find.text('Giấy tờ'), findsOneWidget);
    expect(find.text('Video tập'), findsOneWidget);
    expect(find.text('Dinh dưỡng'), findsAtLeastNWidgets(1));

    // Long Chau-style consultation & promo banner right below quick actions
    expect(find.text('BẠN ĐANG CẦN TƯ VẤN?'), findsOneWidget);
    expect(find.text('Gọi điện cho Dược sĩ'), findsOneWidget);

    final outerScrollable = find.byType(Scrollable).first;

    await tester.scrollUntilVisible(
      find.text('Sản phẩm & Thiết bị gợi ý'),
      260,
      scrollable: outerScrollable,
    );
    expect(find.text('Máy đo huyết áp bắp tay tự động'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Cách đo huyết áp đúng giờ giúp bác sĩ chỉnh thuốc chuẩn'),
      260,
      scrollable: outerScrollable,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Cách đo huyết áp đúng giờ giúp bác sĩ chỉnh thuốc chuẩn'),
      findsOneWidget,
    );

    // Tap a tip card to verify modal sheet opens cleanly
    await tester.tap(
      find.text('Cách đo huyết áp đúng giờ giúp bác sĩ chỉnh thuốc chuẩn'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Đã hiểu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
