import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:so_tay_y_te/core/database/database_helper.dart';
import 'package:so_tay_y_te/core/di/injection_container.dart';
import 'package:so_tay_y_te/domain/repositories/elder_care_repository.dart';
import 'package:so_tay_y_te/presentation/features/health_videos/view/health_videos_screen.dart';
import 'package:so_tay_y_te/presentation/features/health_videos/view/video_player_detail_screen.dart';
import 'package:so_tay_y_te/presentation/features/vital_reports/view/vital_reports_screen.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await InjectionContainer.init();
  });

  testWidgets('iOS Simulator E2E: DB v5, VitalReports 4 tabs & WebView Video Player', (tester) async {
    // 1. Xác minh bảng health_videos đã sửa link video khớp gối mới trong SQLite thật
    final elderRepo = sl<ElderCareRepository>();
    final videos = await elderRepo.getHealthVideos();
    expect(videos.length, greaterThanOrEqualTo(4));
    final kneeVideo = videos.firstWhere((v) => v.id == 'vid_knee_joint_02');
    expect(kneeVideo.videoUrl, contains('_RvyXqO6MNU'));

    // 2. Xác minh bảng daily_vitals_logs đã có đủ cột blood_glucose, weight_kg, height_cm, vital_kind
    final db = await sl<DatabaseHelper>().database;
    final cols = await db.rawQuery('PRAGMA table_info(daily_vitals_logs)');
    final colNames = cols.map((r) => r['name'] as String).toSet();
    expect(colNames, containsAll(['blood_glucose', 'weight_kg', 'height_cm', 'vital_kind']));

    // 3. Mở VitalReportsScreen, chuyển tab Đường huyết & ghi nhận chỉ số thật
    await tester.pumpWidget(
      const MaterialApp(
        home: VitalReportsScreen(showBottomNav: false),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));

    await tester.tap(find.text('Đường huyết'));
    await tester.pumpAndSettle();

    final recordBtn = find.text('Ghi nhận chỉ số mới');
    await tester.ensureVisible(recordBtn);
    await tester.pumpAndSettle();
    await tester.tap(recordBtn);
    await tester.pumpAndSettle();

    expect(find.text('Ghi Nhận Đường Huyết'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '5.4');
    await tester.tap(find.text('Lưu chỉ số vào Sổ Y Tế'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('5.4'), findsAtLeastNWidgets(1));
    expect(find.text('Ổn định (WHO)'), findsOneWidget);

    // 4. Chuyển tab BMI & Cân và ghi nhận cân nặng + chiều cao thật
    final bmiTab = find.text('BMI & Cân');
    await tester.ensureVisible(bmiTab);
    await tester.pumpAndSettle();
    await tester.tap(bmiTab);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Ghi nhận chỉ số mới'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ghi nhận chỉ số mới'));
    await tester.pumpAndSettle();

    expect(find.text('Cập Nhật Cân Nặng & Chiều Cao'), findsOneWidget);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '60');
    await tester.enterText(fields.at(1), '165');
    await tester.tap(find.text('Lưu chỉ số vào Sổ Y Tế'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('22.0'), findsAtLeastNWidgets(1));
    expect(find.text('Cân đối (WHO)'), findsOneWidget);

    // 5. Mở HealthVideosScreen -> mở VideoPlayerDetailScreen -> kiểm tra WKWebView thật mount trên Simulator
    await tester.pumpWidget(
      const MaterialApp(
        key: ValueKey('health_videos_app'),
        home: HealthVideosScreen(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));

    await tester.tap(find.text('Mở bài tập này').first);
    await tester.pump();

    // Đợi WKWebView nạp YouTube IFrame (hoặc tự chuyển fallback sang m.youtube.com) tối đa 12 giây
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(seconds: 1));
      if (find.text('Đang tải trình phát video...').evaluate().isEmpty) {
        break;
      }
    }

    expect(find.byType(VideoPlayerDetailScreen), findsOneWidget);
    expect(find.byType(WebViewWidget), findsOneWidget);
    expect(find.text('Lùi 15 giây'), findsOneWidget);
    expect(find.text('Tiến 15 giây'), findsOneWidget);
    expect(find.text('Đang tải trình phát video...'), findsNothing);
    expect(find.textContaining('Không thể kết nối'), findsNothing);
    expect(find.textContaining('Không thể phát video'), findsNothing);
  });
}
