import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/health_video.dart';
import '../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Trình phát Video sức khỏe trực quan cho người lớn tuổi (45-70 tuổi):
/// Phát video trực tiếp trong app qua YouTube IFrame / HTML5 Video (WKWebView/WebView),
/// đồng bộ trạng thái & thời lượng thật với các nút vật lý cỡ lớn (Tạm dừng/Phát, Lùi 15 giây, Tiến 15 giây).
class VideoPlayerDetailScreen extends StatefulWidget {
  final HealthVideo video;
  final VoidCallback? onToggleSave;

  const VideoPlayerDetailScreen({
    super.key,
    required this.video,
    this.onToggleSave,
  });

  static const String playerOrigin = 'https://sotayyte.app';

  /// Các mã lỗi nhúng YouTube / script timeout cần tự động chuyển sang trình phát dự phòng `m.youtube.com/watch`.
  static bool shouldFallbackToWatchPage(dynamic errorCode) {
    final code = errorCode?.toString();
    const fallbackCodes = {
      '2',
      '5',
      '101',
      '150',
      '152',
      '153',
      'timeout',
      'script_load_failed',
    };
    return code != null && fallbackCodes.contains(code);
  }

  /// Tạo HTML trình phát YouTube IFrame có đầy đủ `meta referrer` chuẩn để tránh lỗi 153 trên iOS WKWebView.
  static String buildYouTubeEmbedHtml(String videoId) {
    final safeId = videoId.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '');
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <meta name="referrer" content="strict-origin-when-cross-origin">
  <style>
    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      background: #0F172A;
      overflow: hidden;
    }
    #player {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
      border: 0;
    }
  </style>
</head>
<body>
  <div id="player"></div>
  <script>
    var player = null;
    var tickTimer = null;
    var isReady = false;
    function send(payload) {
      if (window.PlayerBridge && window.PlayerBridge.postMessage) {
        window.PlayerBridge.postMessage(JSON.stringify(payload));
      }
    }
    function onYouTubeIframeAPIReady() {
      player = new YT.Player('player', {
        videoId: '$safeId',
        playerVars: {
          playsinline: 1,
          autoplay: 1,
          rel: 0,
          modestbranding: 1,
          controls: 1,
          fs: 1,
          enablejsapi: 1,
          origin: '$playerOrigin'
        },
        events: {
          onReady: function(e) {
            isReady = true;
            var dur = 0;
            try { dur = e.target.getDuration() || 0; } catch(_) {}
            send({ type: 'ready', duration: dur });
            try { e.target.playVideo(); } catch(_) {}
            if (!tickTimer) {
              tickTimer = setInterval(function() {
                if (!player || !player.getCurrentTime) return;
                try {
                  var cur = player.getCurrentTime() || 0;
                  var d = player.getDuration() || 0;
                  send({ type: 'tick', current: cur, duration: d });
                } catch(_) {}
              }, 800);
            }
          },
          onStateChange: function(e) {
            isReady = true;
            var isPlaying = (e.data === YT.PlayerState.PLAYING || e.data === YT.PlayerState.BUFFERING);
            var cur = 0, dur = 0;
            try {
              cur = player.getCurrentTime() || 0;
              dur = player.getDuration() || 0;
            } catch(_) {}
            send({ type: 'state', playing: isPlaying, current: cur, duration: dur });
          },
          onError: function(e) {
            send({ type: 'error', code: e.data });
          }
        }
      });
      try {
        var el = document.getElementById('player');
        if (el && el.tagName === 'IFRAME') {
          el.setAttribute('referrerpolicy', 'strict-origin-when-cross-origin');
        }
      } catch(_) {}
    }
    window.stytTogglePlay = function() {
      if (!player || !player.getPlayerState) return;
      var st = player.getPlayerState();
      if (st === YT.PlayerState.PLAYING) {
        player.pauseVideo();
      } else {
        player.playVideo();
      }
    };
    window.stytSeekBy = function(delta) {
      if (!player || !player.getCurrentTime) return;
      var cur = player.getCurrentTime() || 0;
      var dur = player.getDuration() || 0;
      var target = Math.max(0, Math.min(dur > 0 ? dur : cur + delta, cur + delta));
      player.seekTo(target, true);
      send({ type: 'tick', current: target, duration: dur });
    };
    setTimeout(function() {
      if (!isReady) {
        send({ type: 'error', code: 'timeout' });
      }
    }, 8000);
  </script>
  <script src="https://www.youtube.com/iframe_api" onerror="send({type:'error',code:'script_load_failed'})"></script>
</body>
</html>
''';
  }

  /// Trích xuất YouTube Video ID từ nhiều dạng đường dẫn (watch?v=, youtu.be/, embed/, shorts/).
  static String? extractYouTubeId(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;

    final host = uri.host.toLowerCase();
    if (host.contains('youtu.be')) {
      final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      if (segs.isNotEmpty) return segs.first;
    }
    if (host.contains('youtube.com') || host.contains('youtube-nocookie.com')) {
      final vParam = uri.queryParameters['v'];
      if (vParam != null && vParam.isNotEmpty) return vParam;
      final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      for (final prefix in ['embed', 'shorts', 'live', 'v']) {
        final idx = segs.indexOf(prefix);
        if (idx != -1 && idx + 1 < segs.length) {
          return segs[idx + 1];
        }
      }
    }
    return null;
  }

  static bool isDirectMediaUrl(String rawUrl) {
    final lower = rawUrl.trim().toLowerCase().split('?').first;
    return lower.endsWith('.mp4') ||
        lower.endsWith('.m3u8') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mov');
  }

  @override
  State<VideoPlayerDetailScreen> createState() =>
      _VideoPlayerDetailScreenState();
}

class _VideoPlayerDetailScreenState extends State<VideoPlayerDetailScreen> {
  WebViewController? _webController;
  bool _isTestEnv = false;
  bool _isPlayerLoading = true;
  bool _isPlayerReady = false;
  bool _hasLoadError = false;
  bool _isNetworkError = false;
  String? _errorDetailCode;
  int _ytLoadStage = 0; // 0: YouTube IFrame HTML; 1: m.youtube.com/watch fallback
  String? _activeYouTubeId;
  bool _isPlaying = true;
  late bool _isSaved;
  late int _totalSeconds;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.video.isSaved;
    final mins = int.tryParse(
          widget.video.durationLabel.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        10;
    _totalSeconds = (mins * 60).clamp(60, 7200);
    _isTestEnv = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

    if (!_isTestEnv && WebViewPlatform.instance != null) {
      _initWebViewPlayer();
    } else {
      _isPlayerLoading = false;
    }
  }

  void _initWebViewPlayer() {
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0F172A))
      ..addJavaScriptChannel(
        'PlayerBridge',
        onMessageReceived: (msg) => _handlePlayerMessage(msg.message),
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            if (!mounted) return;
            if (_ytLoadStage == 1 && url.contains('youtube.com')) {
              setState(() {
                _isPlayerLoading = false;
                _isPlayerReady = true;
                _hasLoadError = false;
              });
              _webController?.runJavaScript(_watchPageSyncScript);
            }
          },
          onWebResourceError: (err) {
            if (!mounted) return;
            if (err.isForMainFrame != true) return;
            // -999 là NSURLErrorCancelled trên iOS WKWebView khi chuyển trang / tải lại.
            if (err.errorCode == -999) return;
            final isNetErr = _isConnectionError(err);
            if (_ytLoadStage == 0 &&
                _activeYouTubeId != null &&
                err.errorCode != -1009) {
              _fallbackToYouTubeWatchPage(_activeYouTubeId!);
              return;
            }
            setState(() {
              _hasLoadError = true;
              _isNetworkError = isNetErr;
              _errorDetailCode = '${err.errorCode}';
              _isPlayerLoading = false;
              _isPlaying = false;
            });
          },
        ),
      );

    _webController = controller;
    _loadVideoIntoWebView();
  }

  static const String _watchPageSyncScript = '''
(function() {
  if (window.__stytWatchSync) return;
  window.__stytWatchSync = setInterval(function() {
    var v = document.querySelector('video');
    if (!v || !window.PlayerBridge || !window.PlayerBridge.postMessage) return;
    window.PlayerBridge.postMessage(JSON.stringify({
      type: 'state',
      playing: !v.paused && !v.ended,
      current: Math.floor(v.currentTime || 0),
      duration: Math.floor(v.duration || 0)
    }));
  }, 1000);
})();
''';

  bool _isConnectionError(WebResourceError err) {
    const iosNetworkCodes = {-1009, -1001, -1003, -1004, -1005, -1020};
    if (iosNetworkCodes.contains(err.errorCode)) return true;
    return err.errorType == WebResourceErrorType.hostLookup ||
        err.errorType == WebResourceErrorType.connect ||
        err.errorType == WebResourceErrorType.timeout;
  }

  void _fallbackToYouTubeWatchPage(String ytId) {
    final controller = _webController;
    if (controller == null || !mounted) return;
    if (kDebugMode) {
      debugPrint('[VideoPlayer] IFrame embed failed -> falling back to m.youtube.com/watch?v=$ytId');
    }
    setState(() {
      _ytLoadStage = 1;
      _isPlayerLoading = true;
      _hasLoadError = false;
      _isNetworkError = false;
      _errorDetailCode = null;
    });
    controller.loadRequest(
      Uri.https('m.youtube.com', '/watch', {'v': ytId}),
    );
  }

  void _loadVideoIntoWebView() {
    final controller = _webController;
    if (controller == null) return;

    final url = widget.video.videoUrl.trim();
    final ytId = VideoPlayerDetailScreen.extractYouTubeId(url);

    setState(() {
      _isPlayerLoading = true;
      _isPlayerReady = false;
      _hasLoadError = false;
      _isNetworkError = false;
      _errorDetailCode = null;
      _ytLoadStage = 0;
      _activeYouTubeId = ytId;
    });

    if (ytId != null && ytId.isNotEmpty) {
      controller.loadHtmlString(
        VideoPlayerDetailScreen.buildYouTubeEmbedHtml(ytId),
        baseUrl: VideoPlayerDetailScreen.playerOrigin,
      );
      return;
    }

    if (VideoPlayerDetailScreen.isDirectMediaUrl(url)) {
      controller.loadHtmlString(_buildHtml5VideoHtml(url));
      return;
    }

    final uri = Uri.tryParse(url);
    if (uri != null) {
      controller.loadRequest(uri);
    } else {
      setState(() {
        _hasLoadError = true;
        _isNetworkError = false;
        _errorDetailCode = 'invalid_url';
        _isPlayerLoading = false;
        _isPlaying = false;
      });
    }
  }

  void _handlePlayerMessage(String raw) {
    if (!mounted) return;
    try {
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) return;
      final type = data['type'] as String?;
      final current = (data['current'] as num?)?.round();
      final duration = (data['duration'] as num?)?.round();

      if (type == 'error') {
        final code = data['code'];
        if (kDebugMode) {
          debugPrint('[VideoPlayer] JS player error: code=$code stage=$_ytLoadStage');
        }
        if (_ytLoadStage == 0 &&
            _activeYouTubeId != null &&
            VideoPlayerDetailScreen.shouldFallbackToWatchPage(code)) {
          _fallbackToYouTubeWatchPage(_activeYouTubeId!);
          return;
        }
        setState(() {
          _isPlayerLoading = false;
          _hasLoadError = true;
          _isNetworkError = false;
          _errorDetailCode = code?.toString();
          _isPlaying = false;
        });
        return;
      }

      setState(() {
        if (type == 'ready') {
          _isPlayerReady = true;
          _isPlayerLoading = false;
          _hasLoadError = false;
          _isNetworkError = false;
          _errorDetailCode = null;
          if (duration != null && duration > 0) {
            _totalSeconds = duration;
          }
        } else if (type == 'state') {
          _isPlayerReady = true;
          _isPlayerLoading = false;
          _hasLoadError = false;
          final playing = data['playing'] as bool?;
          if (playing != null) _isPlaying = playing;
          if (duration != null && duration > 0) _totalSeconds = duration;
          if (current != null && current >= 0) {
            _elapsedSeconds = current.clamp(0, _totalSeconds);
          }
        } else if (type == 'tick') {
          if (duration != null && duration > 0) _totalSeconds = duration;
          if (current != null && current >= 0) {
            _elapsedSeconds = current.clamp(0, _totalSeconds);
          }
        }
      });
    } catch (_) {}
  }

  Future<void> _togglePlayPause() async {
    if (_webController != null && _isPlayerReady) {
      if (_ytLoadStage == 1) {
        await _webController!.runJavaScript('''
          (function() {
            var v = document.querySelector('video');
            if (!v) return;
            if (v.paused) { v.play(); } else { v.pause(); }
            if (window.PlayerBridge && window.PlayerBridge.postMessage) {
              window.PlayerBridge.postMessage(JSON.stringify({
                type: 'state',
                playing: !v.paused,
                current: Math.floor(v.currentTime || 0),
                duration: Math.floor(v.duration || 0)
              }));
            }
          })();
        ''');
      } else {
        await _webController!.runJavaScript(
          'if (window.stytTogglePlay) { window.stytTogglePlay(); }',
        );
      }
    } else {
      setState(() => _isPlaying = !_isPlaying);
    }
  }

  Future<void> _seekBy(int deltaSeconds) async {
    final target = (_elapsedSeconds + deltaSeconds).clamp(0, _totalSeconds);
    setState(() => _elapsedSeconds = target);
    if (_webController != null && _isPlayerReady) {
      if (_ytLoadStage == 1) {
        await _webController!.runJavaScript('''
          (function() {
            var v = document.querySelector('video');
            if (!v) return;
            var d = v.duration || 0;
            var t = Math.max(0, (v.currentTime || 0) + $deltaSeconds);
            if (d > 0) t = Math.min(d, t);
            v.currentTime = t;
            if (window.PlayerBridge && window.PlayerBridge.postMessage) {
              window.PlayerBridge.postMessage(JSON.stringify({
                type: 'tick',
                current: Math.floor(t),
                duration: Math.floor(d)
              }));
            }
          })();
        ''');
      } else {
        await _webController!.runJavaScript(
          'if (window.stytSeekBy) { window.stytSeekBy($deltaSeconds); }',
        );
      }
    }
  }

  String _formatClock(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int get _activeStepIndex {
    if (widget.video.keySteps.isEmpty) return 0;
    final progress = (_elapsedSeconds / (_totalSeconds > 0 ? _totalSeconds : 1))
        .clamp(0.0, 0.9999);
    return (progress * widget.video.keySteps.length)
        .floor()
        .clamp(0, widget.video.keySteps.length - 1);
  }

  Future<void> _openExternalStream() async {
    final rawUrl = widget.video.videoUrl.trim();
    if (rawUrl.isEmpty) return;
    if (_isTestEnv) return;

    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Không thể mở trình phát ngoài. Vui lòng thử tải lại trình phát trong ứng dụng.',
              style: TextStyle(fontSize: 16),
            ),
          ),
        );
      }
    }
  }

  // Đã chuyển sang static VideoPlayerDetailScreen.buildYouTubeEmbedHtml

  String _buildHtml5VideoHtml(String mediaUrl) {
    final escaped = const HtmlEscape().convert(mediaUrl);
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    html, body {
      margin: 0; padding: 0; width: 100%; height: 100%; background: #0F172A; overflow: hidden;
    }
    video { width: 100%; height: 100%; object-fit: contain; }
  </style>
</head>
<body>
  <video id="v" src="$escaped" playsinline controls autoplay></video>
  <script>
    var v = document.getElementById('v');
    function send(p) {
      if (window.PlayerBridge && window.PlayerBridge.postMessage) {
        window.PlayerBridge.postMessage(JSON.stringify(p));
      }
    }
    v.addEventListener('loadedmetadata', function() {
      send({ type: 'ready', duration: v.duration || 0 });
    });
    v.addEventListener('play', function() {
      send({ type: 'state', playing: true, current: v.currentTime || 0, duration: v.duration || 0 });
    });
    v.addEventListener('pause', function() {
      send({ type: 'state', playing: false, current: v.currentTime || 0, duration: v.duration || 0 });
    });
    v.addEventListener('timeupdate', function() {
      send({ type: 'tick', current: v.currentTime || 0, duration: v.duration || 0 });
    });
    v.addEventListener('error', function() {
      send({ type: 'error', code: 'media_error' });
    });
    window.stytTogglePlay = function() {
      if (v.paused) v.play(); else v.pause();
    };
    window.stytSeekBy = function(delta) {
      var d = v.duration || 0;
      var target = Math.max(0, Math.min(d > 0 ? d : v.currentTime + delta, v.currentTime + delta));
      v.currentTime = target;
      send({ type: 'tick', current: target, duration: d });
    };
  </script>
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final v = widget.video;
    final ratio = (_totalSeconds > 0 ? _elapsedSeconds / _totalSeconds : 0.0)
        .clamp(0.0, 1.0);
    final currentStepText = v.keySteps.isNotEmpty
        ? v.keySteps[_activeStepIndex]
        : v.description;

    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      appBar: MedVaultGlassAppBar(
        title: 'Trình Phát Bài Tập',
        onBack: () => Navigator.pop(context),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppLayoutTokens.screenPadding,
          16,
          AppLayoutTokens.screenPadding,
          bottomPad + 32,
        ),
        children: [
          // KHUNG TRÌNH PHÁT VIDEO THỰC TẾ CỠ LỚN (16:9)
          SeniorCard(
            padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundDark,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _buildVideoViewport(v),
                  ),
                ),
                const SizedBox(height: 12),

                // Trạng thái & Đồng hồ tiến độ thật (Wrap tự xuống dòng trên màn hẹp)
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.iceBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _hasLoadError
                                  ? (_isNetworkError
                                      ? Icons.wifi_off_rounded
                                      : Icons.error_outline_rounded)
                                  : (_isPlaying
                                      ? Icons.graphic_eq_rounded
                                      : Icons.pause_circle_filled_rounded),
                              color: _hasLoadError
                                  ? AppColors.iceCriticalBadge
                                  : (_isPlaying
                                      ? AppColors.reportTeal
                                      : AppColors.iceCriticalBadge),
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _hasLoadError
                                  ? (_isNetworkError
                                      ? 'Lỗi kết nối mạng'
                                      : 'Không phát được video nhúng')
                                  : (_isPlayerLoading
                                      ? 'Đang kết nối video...'
                                      : (_isPlaying
                                          ? 'Đang phát'
                                          : 'Đang tạm dừng')),
                              style: TextStyle(
                                color: _hasLoadError
                                    ? AppColors.iceCriticalBadge
                                    : (_isPlaying
                                        ? AppColors.reportTeal
                                        : AppColors.iceCriticalBadge),
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_formatClock(_elapsedSeconds)} / ${_formatClock(_totalSeconds)}',
                        style: const TextStyle(
                          color: AppColors.iceTextNavy,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Thẻ nhắc động tác đang thực hiện theo tiến độ video
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.iceBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    currentStepText,
                    textAlign: TextAlign.left,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.iceTextNavy,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Thanh tiến trình thật của video
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 10,
                    backgroundColor: AppColors.divider,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),

                // Nút hành động chính (Primary CTA duy nhất trên màn hình)
                SeniorActionButton(
                  label: _isPlaying ? 'Tạm dừng' : 'Phát tiếp',
                  icon: _isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  variant: SeniorButtonVariant.primary,
                  minHeight: 52,
                  onPressed: _togglePlayPause,
                ),
                const SizedBox(height: 12),

                // 2 nút bấm vật lý rõ ràng dạng lưới 2 cột thay cho thao tác kéo tua nhỏ
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _PlayerOutlineBtn(
                          icon: Icons.replay_10_rounded,
                          label: 'Lùi 15 giây',
                          onTap: () => _seekBy(-15),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _PlayerOutlineBtn(
                          icon: Icons.forward_10_rounded,
                          label: 'Tiến 15 giây',
                          onTap: () => _seekBy(15),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          SeniorActionButton(
            label: VideoPlayerDetailScreen.extractYouTubeId(v.videoUrl) != null
                ? 'Mở xem trên ứng dụng YouTube'
                : 'Mở video gốc toàn màn hình',
            icon: Icons.open_in_new_rounded,
            variant: SeniorButtonVariant.secondaryOutline,
            minHeight: 52,
            onPressed: _openExternalStream,
          ),
          const SizedBox(height: 12),
          SeniorActionButton(
            label: _isSaved
                ? 'Đã lưu vào Video yêu thích'
                : 'Lưu bài tập này để xem lại',
            icon: _isSaved
                ? Icons.bookmark_added_rounded
                : Icons.bookmark_add_outlined,
            variant: SeniorButtonVariant.secondaryOutline,
            minHeight: 52,
            onPressed: () {
              setState(() => _isSaved = !_isSaved);
              widget.onToggleSave?.call();
            },
          ),
          const SizedBox(height: 24),

          // Thông tin chi tiết & Các bước tập chữ to căn lề trái
          SeniorCard(
            padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.iceAccentCream,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${v.category} • Thời lượng: ${v.durationLabel}',
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  v.title,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hướng dẫn: ${v.instructorName}',
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  v.description,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.iceTextSlate,
                    height: 1.45,
                  ),
                ),
                if (v.keySteps.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Hướng dẫn từng bước dễ tập theo:',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < v.keySteps.length; i++) ...[
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(
                        bottom: i < v.keySteps.length - 1 ? 12 : 0,
                      ),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: i == _activeStepIndex
                            ? AppColors.reportTealSoft
                            : AppColors.iceBackground,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PastelIconBadge(
                            icon: i == _activeStepIndex
                                ? Icons.play_arrow_rounded
                                : Icons.check_circle_outline_rounded,
                            iconColor: i == _activeStepIndex
                                ? AppColors.reportTeal
                                : AppColors.primary,
                            backgroundColor: AppColors.surfaceLight,
                            size: 44,
                            iconSize: 22,
                            isCircle: true,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              v.keySteps[i],
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.iceTextNavy,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoViewport(HealthVideo v) {
    if (_hasLoadError) {
      final hasYt = VideoPlayerDetailScreen.extractYouTubeId(v.videoUrl) != null;
      final codeHint = (_errorDetailCode != null && _errorDetailCode!.isNotEmpty)
          ? ' (mã $_errorDetailCode)'
          : '';
      return Container(
        color: const Color(0xFF0F172A),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isNetworkError
                  ? Icons.wifi_off_rounded
                  : Icons.ondemand_video_rounded,
              color: Colors.white70,
              size: 36,
            ),
            const SizedBox(height: 8),
            Text(
              _isNetworkError
                  ? 'Không thể kết nối máy chủ phát video.\nVui lòng kiểm tra Wi-Fi / 4G hoặc thử tải lại.'
                  : 'Không thể phát video trong khung nhúng$codeHint.\nBạn có thể thử tải lại hoặc mở xem trên YouTube.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _loadVideoIntoWebView,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: const Text(
                    'Thử tải lại video',
                    style: TextStyle(fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
                if (hasYt)
                  OutlinedButton.icon(
                    onPressed: _openExternalStream,
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text(
                      'Mở trên YouTube',
                      style: TextStyle(fontSize: 15),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    if (_webController != null && !_isTestEnv) {
      return Stack(
        fit: StackFit.expand,
        children: [
          WebViewWidget(controller: _webController!),
          if (_isPlayerLoading)
            Container(
              color: const Color(0xCC0F172A),
              alignment: Alignment.center,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 10),
                  Text(
                    'Đang tải trình phát video...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    // Môi trường Flutter Test không có native WebViewPlatform: hiển thị khung xem trước + icon phát
    return Stack(
      fit: StackFit.expand,
      children: [
        if (v.thumbnailUrl.startsWith('assets/'))
          Opacity(
            opacity: 0.55,
            child: Image.asset(v.thumbnailUrl, fit: BoxFit.cover),
          ),
        Center(
          child: Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlayerOutlineBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PlayerOutlineBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.tonalBlueBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.heroBlueStart, size: 20),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.heroBlueStart,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
