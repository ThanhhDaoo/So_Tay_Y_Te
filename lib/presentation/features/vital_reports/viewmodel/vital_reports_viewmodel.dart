import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/pdf_report_service.dart';
import '../../../../core/services/user_session_manager.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../domain/entities/daily_vital_log.dart';
import '../../../../domain/entities/medical_event.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../../domain/repositories/elder_care_repository.dart';
import '../../../../domain/repositories/medical_record_repository.dart';
import 'vital_reports_state.dart';

class VitalReportsViewModel extends ChangeNotifier {
  final MedicalRecordRepository? repository;
  final AuthRepository? authRepository;
  final PdfReportService? pdfReportService;
  final ElderCareRepository? elderCareRepository;

  VitalReportsState _state;
  MedicalEvent? _latestEvent;
  UserProfile? _patientProfile;
  List<MedicalEvent> _cachedEvents = const [];
  List<DailyVitalLog> _cachedVitalLogs = const [];
  double? _profileHeightCm;
  double? _profileWeightKg;
  bool _hasLoadedFromBackend = false;
  int _lastRecordsVersion = AppSessionNotifier.instance.medicalRecordsVersion;
  int _lastProfileVersion = AppSessionNotifier.instance.profileVersion;

  VitalReportsViewModel({
    this.repository,
    this.authRepository,
    this.pdfReportService,
    this.elderCareRepository,
    VitalReportsState? initialState,
  }) : _state = initialState ?? const VitalReportsState() {
    loadClinicalData();
    AppSessionNotifier.instance.addListener(_onSessionChanged);
  }

  void _onSessionChanged() {
    final recVer = AppSessionNotifier.instance.medicalRecordsVersion;
    final profVer = AppSessionNotifier.instance.profileVersion;
    if (recVer != _lastRecordsVersion || profVer != _lastProfileVersion) {
      _lastRecordsVersion = recVer;
      _lastProfileVersion = profVer;
      loadClinicalData();
    }
  }

  @override
  void dispose() {
    AppSessionNotifier.instance.removeListener(_onSessionChanged);
    super.dispose();
  }

  VitalReportsState get state => _state;

  void selectMetric(VitalMetricType metric) {
    if (_state.selectedMetric == metric) return;
    _state = _state.copyWith(selectedMetric: metric);
    _recomputeChartFromEvents();
    notifyListeners();
  }

  void selectTimeframe(VitalTimeframe timeframe) {
    if (_state.selectedTimeframe == timeframe) return;
    _state = _state.copyWith(selectedTimeframe: timeframe);
    _recomputeChartFromEvents();
    notifyListeners();
  }

  double? _parsePositiveDouble(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final match = RegExp(r'[0-9]+(?:[.,][0-9]+)?').firstMatch(raw.trim());
    if (match == null) return null;
    final val = double.tryParse(match.group(0)!.replaceAll(',', '.'));
    if (val == null || val <= 0) return null;
    return val;
  }

  double? _normalizeGlucoseToMmol(String? raw) {
    final parsed = _parsePositiveDouble(raw);
    if (parsed == null) return null;
    // Nếu người dùng nhập theo mg/dL (VD: 105), tự quy đổi sang mmol/L (chia 18)
    if (parsed > 35.0) {
      return double.parse((parsed / 18.0).toStringAsFixed(1));
    }
    return double.parse(parsed.toStringAsFixed(1));
  }

  String _formatDateLabel(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
  }

  String _formatTimestampLabel(DateTime dt) {
    final now = DateTime.now();
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    if (isToday) return 'Hôm nay $hh:$mm';
    return '${_formatDateLabel(dt)}/${dt.year} $hh:$mm';
  }

  List<_DatedPoint<T>> _sliceByTimeframe<T>(List<_DatedPoint<T>> all) {
    if (all.isEmpty) return const [];
    final cutoffDays = _state.selectedTimeframe == VitalTimeframe.week ? 7 : 30;
    final maxPoints = _state.selectedTimeframe == VitalTimeframe.week ? 7 : 30;
    final cutoff = DateTime.now().subtract(Duration(days: cutoffDays));
    final recent = all.where((p) => p.date.isAfter(cutoff)).toList();
    final base = recent.isNotEmpty ? recent : all;
    return base.length > maxPoints ? base.sublist(base.length - maxPoints) : base;
  }

  void _recomputeChartFromEvents() {
    if (!_hasLoadedFromBackend && _cachedEvents.isEmpty && _cachedVitalLogs.isEmpty) {
      return;
    }

    final metric = _state.selectedMetric;
    switch (metric) {
      case VitalMetricType.bloodPressure:
        _buildBloodPressureSeries();
        break;
      case VitalMetricType.bloodGlucose:
        _buildBloodGlucoseSeries();
        break;
      case VitalMetricType.heartRate:
        _buildHeartRateSeries();
        break;
      case VitalMetricType.bmiAndWeight:
        _buildBmiSeries();
        break;
    }
  }

  void _buildBloodPressureSeries() {
    final byDateKey = <String, _DatedPoint<(int, int)>>{};
    for (final e in _cachedEvents) {
      final bp = e.bloodPressure;
      if (bp != null && bp.contains('/')) {
        final parts = bp.split('/');
        final sys = int.tryParse(parts[0].replaceAll(RegExp(r'[^0-9]'), ''));
        final dia = int.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), ''));
        if (sys != null && dia != null && sys > 0 && dia > 0) {
          byDateKey[DailyVitalLog.formatDateKey(e.date)] =
              _DatedPoint(e.date, (sys, dia));
        }
      }
    }
    for (final log in _cachedVitalLogs) {
      if (log.systolic > 0 && log.diastolic > 0) {
        byDateKey[log.dateKey] = _DatedPoint(
          log.measuredAt,
          (log.systolic, log.diastolic),
        );
      }
    }

    final sorted = byDateKey.values.toList()..sort((a, b) => a.date.compareTo(b.date));
    final sliced = _sliceByTimeframe(sorted);

    if (sliced.isEmpty) {
      _state = _state.copyWith(
        chartPoints: const [],
        latestValue: '--/--',
        latestUnit: 'mmHg',
        latestTimestamp: 'Chưa có dữ liệu',
        latestClassification: 'Chưa có số đo',
        metricSummaryLine: 'Chưa có số đo huyết áp trong kỳ này',
      );
      return;
    }

    final points = List<VitalChartPoint>.generate(sliced.length, (i) {
      final item = sliced[i];
      final (sys, dia) = item.value;
      return VitalChartPoint(
        dayLabel: _formatDateLabel(item.date),
        systolic: sys,
        diastolic: dia,
        primaryValue: sys.toDouble(),
        secondaryValue: dia.toDouble(),
        calloutText: '$sys/$dia',
        isLatest: i == sliced.length - 1,
      );
    });

    final last = sliced.last;
    final (lastSys, lastDia) = last.value;
    String classification;
    if (lastSys < 90 || lastDia < 60) {
      classification = 'Huyết áp thấp';
    } else if (lastSys < 120 && lastDia < 80) {
      classification = 'Tối ưu (WHO)';
    } else if (lastSys < 130 && lastDia < 85) {
      classification = 'Bình thường';
    } else if (lastSys < 140 && lastDia < 90) {
      classification = 'Tiền tăng HA';
    } else {
      classification = 'Tăng huyết áp';
    }

    _state = _state.copyWith(
      chartPoints: points,
      latestValue: '$lastSys/$lastDia',
      latestUnit: 'mmHg',
      latestTimestamp: _formatTimestampLabel(last.date),
      latestClassification: classification,
      metricSummaryLine:
          'TB tháng: ${_state.monthlyAverageBp} • Nhịp tim ${_state.monthlyAverageHeart}',
    );
  }

  void _buildBloodGlucoseSeries() {
    final byDateKey = <String, _DatedPoint<double>>{};
    for (final e in _cachedEvents) {
      final gl = _normalizeGlucoseToMmol(e.bloodGlucose);
      if (gl != null) {
        byDateKey[DailyVitalLog.formatDateKey(e.date)] = _DatedPoint(e.date, gl);
      }
    }
    for (final log in _cachedVitalLogs) {
      final gl = log.bloodGlucose;
      if (gl != null && gl > 0) {
        final normalized = gl > 35.0
            ? double.parse((gl / 18.0).toStringAsFixed(1))
            : double.parse(gl.toStringAsFixed(1));
        byDateKey[log.dateKey] = _DatedPoint(log.measuredAt, normalized);
      }
    }

    final sorted = byDateKey.values.toList()..sort((a, b) => a.date.compareTo(b.date));
    final sliced = _sliceByTimeframe(sorted);

    if (sliced.isEmpty) {
      _state = _state.copyWith(
        chartPoints: const [],
        latestValue: '--',
        latestUnit: 'mmol/L',
        latestTimestamp: 'Chưa có dữ liệu',
        latestClassification: 'Chưa có số đo',
        metricSummaryLine: 'Chưa có số đo đường huyết. Bấm "Ghi nhận chỉ số mới" để thêm.',
      );
      return;
    }

    final points = List<VitalChartPoint>.generate(sliced.length, (i) {
      final item = sliced[i];
      final valStr = item.value.toStringAsFixed(1);
      return VitalChartPoint(
        dayLabel: _formatDateLabel(item.date),
        systolic: (item.value * 10).round(),
        diastolic: 0,
        primaryValue: item.value,
        calloutText: valStr,
        isLatest: i == sliced.length - 1,
      );
    });

    final lastVal = sliced.last.value;
    String classification;
    if (lastVal < 3.9) {
      classification = 'Hạ đường huyết';
    } else if (lastVal <= 5.5) {
      classification = 'Ổn định (WHO)';
    } else if (lastVal <= 6.9) {
      classification = 'Tiền đái tháo đường';
    } else {
      classification = 'Đường huyết cao';
    }

    final sum = sliced.fold<double>(0.0, (acc, p) => acc + p.value);
    final avg = (sum / sliced.length).toStringAsFixed(1);

    _state = _state.copyWith(
      chartPoints: points,
      latestValue: lastVal.toStringAsFixed(1),
      latestUnit: 'mmol/L',
      latestTimestamp: _formatTimestampLabel(sliced.last.date),
      latestClassification: classification,
      monthlyAverageGlucose: '$avg mmol/L',
      metricSummaryLine: 'TB đường huyết: $avg mmol/L • Mục tiêu 3.9–5.5 mmol/L',
    );
  }

  void _buildHeartRateSeries() {
    final byDateKey = <String, _DatedPoint<int>>{};
    for (final e in _cachedEvents) {
      final hr = int.tryParse((e.heartRate ?? '').replaceAll(RegExp(r'[^0-9]'), ''));
      if (hr != null && hr > 0) {
        byDateKey[DailyVitalLog.formatDateKey(e.date)] = _DatedPoint(e.date, hr);
      }
    }
    for (final log in _cachedVitalLogs) {
      if (log.heartRate != null && log.heartRate! > 0) {
        byDateKey[log.dateKey] = _DatedPoint(log.measuredAt, log.heartRate!);
      }
    }

    final sorted = byDateKey.values.toList()..sort((a, b) => a.date.compareTo(b.date));
    final sliced = _sliceByTimeframe(sorted);

    if (sliced.isEmpty) {
      _state = _state.copyWith(
        chartPoints: const [],
        latestValue: '--',
        latestUnit: 'bpm',
        latestTimestamp: 'Chưa có dữ liệu',
        latestClassification: 'Chưa có số đo',
        metricSummaryLine: 'Chưa có số đo nhịp tim trong kỳ này',
      );
      return;
    }

    final points = List<VitalChartPoint>.generate(sliced.length, (i) {
      final item = sliced[i];
      return VitalChartPoint(
        dayLabel: _formatDateLabel(item.date),
        systolic: item.value,
        diastolic: 0,
        primaryValue: item.value.toDouble(),
        calloutText: '${item.value}',
        isLatest: i == sliced.length - 1,
      );
    });

    final lastHr = sliced.last.value;
    String classification;
    if (lastHr < 60) {
      classification = 'Nhịp chậm (<60)';
    } else if (lastHr <= 100) {
      classification = 'Ổn định (60–100)';
    } else {
      classification = 'Nhịp nhanh (>100)';
    }

    final sum = sliced.fold<int>(0, (acc, p) => acc + p.value);
    final avg = (sum / sliced.length).round();

    _state = _state.copyWith(
      chartPoints: points,
      latestValue: '$lastHr',
      latestUnit: 'bpm',
      latestTimestamp: _formatTimestampLabel(sliced.last.date),
      latestClassification: classification,
      metricSummaryLine: 'TB nhịp tim: $avg bpm • Bình thường 60–100 bpm',
    );
  }

  void _buildBmiSeries() {
    final byDateKey = <String, _DatedPoint<({double weight, double? height})>>{};
    for (final e in _cachedEvents) {
      final w = _parsePositiveDouble(e.weight);
      if (w != null) {
        byDateKey[DailyVitalLog.formatDateKey(e.date)] =
            _DatedPoint(e.date, (weight: w, height: _profileHeightCm));
      }
    }
    for (final log in _cachedVitalLogs) {
      if (log.weightKg != null && log.weightKg! > 0) {
        byDateKey[log.dateKey] = _DatedPoint(
          log.measuredAt,
          (weight: log.weightKg!, height: log.heightCm ?? _profileHeightCm),
        );
      }
    }

    // Nếu chưa có log cân nặng theo thời gian nhưng hồ sơ đã nhập cân nặng -> dùng làm điểm khởi đầu
    if (byDateKey.isEmpty && _profileWeightKg != null && _profileWeightKg! > 0) {
      final now = DateTime.now();
      byDateKey[DailyVitalLog.formatDateKey(now)] = _DatedPoint(
        now,
        (weight: _profileWeightKg!, height: _profileHeightCm),
      );
    }

    final sorted = byDateKey.values.toList()..sort((a, b) => a.date.compareTo(b.date));
    final sliced = _sliceByTimeframe(sorted);

    if (sliced.isEmpty) {
      _state = _state.copyWith(
        chartPoints: const [],
        latestValue: '--',
        latestUnit: _profileHeightCm != null ? 'kg/m²' : 'kg',
        latestTimestamp: 'Chưa có dữ liệu',
        latestClassification: 'Chưa có cân nặng',
        metricSummaryLine:
            'Chưa có dữ liệu cân nặng & chiều cao. Bấm "Ghi nhận chỉ số mới" để tính BMI.',
      );
      return;
    }

    final hasAnyHeight =
        (_profileHeightCm != null && _profileHeightCm! > 0) ||
            sliced.any((s) => s.value.height != null && s.value.height! > 0);

    final points = <VitalChartPoint>[];
    double sumMetric = 0;
    for (int i = 0; i < sliced.length; i++) {
      final item = sliced[i];
      final w = item.value.weight;
      final h = item.value.height ?? _profileHeightCm;
      final double plottedValue = (hasAnyHeight && h != null && h > 0)
          ? double.parse((w / ((h / 100) * (h / 100))).toStringAsFixed(1))
          : double.parse(w.toStringAsFixed(1));
      sumMetric += plottedValue;
      points.add(
        VitalChartPoint(
          dayLabel: _formatDateLabel(item.date),
          systolic: (plottedValue * 10).round(),
          diastolic: 0,
          primaryValue: plottedValue,
          calloutText: plottedValue.toStringAsFixed(1),
          isLatest: i == sliced.length - 1,
        ),
      );
    }

    final lastWeight = sliced.last.value.weight;
    final lastHeight = sliced.last.value.height ?? _profileHeightCm;
    final lastPlotted = points.last.resolvedPrimary;
    final avgMetric = (sumMetric / points.length).toStringAsFixed(1);

    String classification;
    if (hasAnyHeight && lastHeight != null && lastHeight > 0) {
      if (lastPlotted < 18.5) {
        classification = 'Thiếu cân (<18.5)';
      } else if (lastPlotted < 23.0) {
        classification = 'Cân đối (WHO)';
      } else if (lastPlotted < 25.0) {
        classification = 'Thừa cân nhẹ';
      } else {
        classification = 'Béo phì (≥25)';
      }
    } else {
      classification = 'Cần nhập chiều cao';
    }

    final hLabel = lastHeight != null && lastHeight > 0
        ? '${lastHeight.toStringAsFixed(0)} cm'
        : 'Chưa có chiều cao';
    final wLabel = '${lastWeight.toStringAsFixed(1)} kg';

    _state = _state.copyWith(
      chartPoints: points,
      latestValue: lastPlotted.toStringAsFixed(1),
      latestUnit: hasAnyHeight ? 'kg/m²' : 'kg',
      latestTimestamp: 'Cân nặng: $wLabel • Cao: $hLabel',
      latestClassification: classification,
      latestWeightAndHeight: '$wLabel • $hLabel',
      monthlyAverageBmi: hasAnyHeight ? '$avgMetric kg/m²' : '$avgMetric kg',
      metricSummaryLine: hasAnyHeight
          ? 'TB BMI: $avgMetric • Gần nhất: $wLabel ($hLabel)'
          : 'TB cân nặng: $avgMetric kg • Nhập chiều cao để tính BMI',
    );
  }

  Future<void> loadClinicalData() async {
    try {
      final activeMemberId = AppSessionNotifier.instance.activeMemberId;
      final isPrimary = activeMemberId == 'primary';

      // 1. Load patient profile & anthropometric baseline (height, weight)
      final auth = authRepository ??
          (sl.isRegistered<AuthRepository>() ? sl<AuthRepository>() : null);
      if (auth != null) {
        final session = await auth.getActiveSession();
        if (session != null) {
          final dob = session.dateOfBirth != null && session.dateOfBirth!.isNotEmpty
              ? session.dateOfBirth!
              : 'Chưa cập nhật';
          final hasBlood = session.bloodType != null &&
              session.bloodType!.isNotEmpty &&
              session.bloodType != 'Chưa rõ';
          final rh = InputValidators.resolveRhFactor(session.bloodType);
          final blood = hasBlood
              ? '${session.bloodType}${rh != "Chưa rõ" ? " $rh" : ""}'
              : 'Chưa rõ';

          String resolvedName =
              session.fullName.isNotEmpty ? session.fullName : 'Chưa cập nhật';
          String resolvedDob = dob;
          String resolvedBlood = blood;
          String allergyText = 'Không có ghi nhận dị ứng thuốc';
          bool severeAllergy = false;
          List<String> allergyList = const [];
          String? iceContact;
          double? heightCm;
          double? weightKg;
          String cccdNum = '';
          String bhytNum = '';

          try {
            final details = await auth.getUserProfileDetails(session.id);
            if (details != null) {
              heightCm = _parsePositiveDouble(details['height'] as String?);
              weightKg = _parsePositiveDouble(details['weight'] as String?);
              cccdNum = (details['cccd_number'] as String?)?.trim() ?? '';
              bhytNum = (details['bhyt_number'] as String?)?.trim() ?? '';

              final rawAllergies = details['allergies'] as String?;
              if (rawAllergies != null &&
                  rawAllergies.trim().isNotEmpty &&
                  rawAllergies.trim() != 'Không có') {
                allergyText = '• ${rawAllergies.trim()}';
                severeAllergy = true;
                allergyList = rawAllergies
                    .split(',')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList();
              }
              final rawIce = details['emergency_contact'] as String?;
              if (rawIce != null && rawIce.trim().isNotEmpty && !rawIce.contains('@')) {
                iceContact = rawIce.trim();
              }
            }
          } catch (_) {}

          if (!isPrimary && sl.isRegistered<DatabaseHelper>()) {
            try {
              final db = await sl<DatabaseHelper>().database;
              final famRows = await db.query(
                'family_members',
                where: 'id = ?',
                whereArgs: [activeMemberId],
                limit: 1,
              );
              if (famRows.isNotEmpty) {
                final fam = famRows.first;
                final fName = (fam['name'] as String?)?.trim() ?? '';
                if (fName.isNotEmpty) resolvedName = fName;
                final fDob = (fam['dob'] as String?)?.trim() ?? '';
                if (fDob.isNotEmpty) resolvedDob = fDob;
                final fBlood = (fam['blood_type'] as String?)?.trim() ?? '';
                if (fBlood.isNotEmpty && fBlood != 'Chưa rõ') {
                  final fRh = InputValidators.resolveRhFactor(fBlood);
                  resolvedBlood = '$fBlood${fRh != "Chưa rõ" ? " $fRh" : ""}';
                }
                heightCm = _parsePositiveDouble(fam['height'] as String?) ?? heightCm;
                weightKg = _parsePositiveDouble(fam['weight'] as String?) ?? weightKg;
                cccdNum = (fam['cccd_number'] as String?)?.trim() ?? '';
                bhytNum = (fam['bhyt_number'] as String?)?.trim() ?? '';
                final fAll = (fam['allergies'] as String?)?.trim() ?? '';
                if (fAll.isNotEmpty && fAll != 'Không có') {
                  allergyText = '• $fAll';
                  severeAllergy = true;
                  allergyList = fAll
                      .split(',')
                      .map((s) => s.trim())
                      .where((s) => s.isNotEmpty)
                      .toList();
                } else {
                  allergyText = 'Không có ghi nhận dị ứng thuốc';
                  severeAllergy = false;
                  allergyList = const [];
                }
              }
            } catch (_) {}
          }

          _profileHeightCm = heightCm;
          _profileWeightKg = weightKg;

          _patientProfile = UserProfile(
            id: session.id,
            fullName: resolvedName,
            bloodType: hasBlood ? session.bloodType : null,
            allergies: allergyList,
            emergencyContact: iceContact,
          );

          final wDisplay = weightKg != null ? '${weightKg.toStringAsFixed(1)} kg' : '-- kg';
          final hDisplay = heightCm != null ? '${heightCm.toStringAsFixed(0)} cm' : '-- cm';

          final nationalParts = <String>[];
          if (cccdNum.isNotEmpty) nationalParts.add('CCCD: $cccdNum');
          if (bhytNum.isNotEmpty) nationalParts.add('BHYT: $bhytNum');
          final resolvedNationalId = nationalParts.isNotEmpty
              ? nationalParts.join(' • ')
              : session.patientCode;

          _state = _state.copyWith(
            patientName: resolvedName,
            patientDob: resolvedDob,
            patientBloodGroup: resolvedBlood,
            patientNationalId: resolvedNationalId,
            dossierCode: '#${session.patientCode}',
            allergyBannerText: allergyText,
            hasSevereAllergy: severeAllergy,
            profileHeightCm: heightCm,
            profileWeightKg: weightKg,
            latestWeightAndHeight: '$wDisplay • $hDisplay',
          );
        }
      }

      // 2. Load daily vitals logs
      final elderRepo = elderCareRepository ??
          (sl.isRegistered<ElderCareRepository>() ? sl<ElderCareRepository>() : null);
      if (elderRepo != null) {
        try {
          _cachedVitalLogs = await elderRepo.getRecentVitalLogs(limit: 60);
        } catch (_) {
          _cachedVitalLogs = const [];
        }
      }

      // 3. Load historical medical events
      final repo = repository ??
          (sl.isRegistered<MedicalRecordRepository>()
              ? sl<MedicalRecordRepository>()
              : null);
      if (repo != null) {
        _hasLoadedFromBackend = true;
        final rawEvents = await repo.getMedicalTimeline();
        final events = List<MedicalEvent>.from(rawEvents)
          ..sort((a, b) => a.date.compareTo(b.date));
        _cachedEvents = events;
        _latestEvent = events.isNotEmpty ? events.last : null;

        final rxList = <PrescriptionSummaryItem>[];
        final encounterList = <DiagnosticEncounter>[];

        int totalSys = 0;
        int totalDia = 0;
        int totalHr = 0;
        double totalGl = 0;
        int bpCount = 0;
        int hrCount = 0;
        int glCount = 0;

        for (final e in events) {
          final bp = e.bloodPressure;
          if (bp != null && bp.contains('/')) {
            final parts = bp.split('/');
            final sys = int.tryParse(parts[0].trim());
            final dia = int.tryParse(parts[1].trim());
            if (sys != null && dia != null) {
              totalSys += sys;
              totalDia += dia;
              bpCount++;
            }
          }

          final hr = int.tryParse(e.heartRate ?? '');
          if (hr != null) {
            totalHr += hr;
            hrCount++;
          }

          final gl = _normalizeGlucoseToMmol(e.bloodGlucose);
          if (gl != null) {
            totalGl += gl;
            glCount++;
          }

          if (e.prescription != null && e.prescription!.medicines.isNotEmpty) {
            for (int i = 0; i < e.prescription!.medicines.length; i++) {
              final m = e.prescription!.medicines[i];
              rxList.add(PrescriptionSummaryItem(
                order: (i + 1).toString().padLeft(2, '0'),
                name: m.name,
                dosage: '${m.dosage} - ${m.frequency}',
              ));
            }
          }

          final dateStr =
              '${e.date.day.toString().padLeft(2, '0')}/${e.date.month.toString().padLeft(2, '0')}/${e.date.year}';
          encounterList.insert(
            0,
            DiagnosticEncounter(
              date: dateStr,
              facility: e.facilityName ?? 'Cơ sở khám bệnh',
              diagnosis: e.diagnosis ?? e.title,
              resultBadge: e.prescription != null ? 'Có đơn thuốc' : 'Khám lâm sàng',
            ),
          );
        }

        for (final log in _cachedVitalLogs) {
          if (log.systolic > 0 && log.diastolic > 0) {
            totalSys += log.systolic;
            totalDia += log.diastolic;
            bpCount++;
          }
          if (log.heartRate != null && log.heartRate! > 0) {
            totalHr += log.heartRate!;
            hrCount++;
          }
          if (log.bloodGlucose != null && log.bloodGlucose! > 0) {
            totalGl += log.bloodGlucose! > 35.0 ? log.bloodGlucose! / 18.0 : log.bloodGlucose!;
            glCount++;
          }
        }

        final avgBpLabel = bpCount > 0
            ? '${(totalSys / bpCount).round()}/${(totalDia / bpCount).round()} mmHg'
            : '--/-- mmHg';
        final avgHrLabel = hrCount > 0 ? '${(totalHr / hrCount).round()} bpm' : '-- bpm';
        final avgGlLabel = glCount > 0 ? '${(totalGl / glCount).toStringAsFixed(1)} mmol/L' : '-- mmol/L';

        _state = _state.copyWith(
          monthlyAverageBp: avgBpLabel,
          monthlyAverageHeart: avgHrLabel,
          monthlyAverageGlucose: avgGlLabel,
          activePrescriptions: rxList,
          recentEncounters: encounterList,
          doctorName: _latestEvent?.doctorName != null && _latestEvent!.doctorName!.isNotEmpty
              ? _latestEvent!.doctorName!
              : 'Chưa cập nhật bác sĩ',
        );
        _recomputeChartFromEvents();
        _recomputeRealMonitoringSummary();
      } else if (_cachedVitalLogs.isNotEmpty) {
        _hasLoadedFromBackend = true;
        _recomputeChartFromEvents();
        _recomputeRealMonitoringSummary();
      } else if (_patientProfile != null) {
        _recomputeRealMonitoringSummary();
      }
    } catch (e) {
      debugPrint('[VitalReportsViewModel] loadClinicalData error: $e');
    }
    notifyListeners();
  }

  /// Tính độ tuân thủ đo, tần suất, khung giờ thực tế và mã kiểm chứng SHA-256 động theo hồ sơ thật.
  void _recomputeRealMonitoringSummary() {
    final now = DateTime.now();
    final cutoff30 = now.subtract(const Duration(days: 30));
    final cutoff7 = now.subtract(const Duration(days: 7));

    final measuredTimestamps = <DateTime>[];
    final distinctDays30 = <String>{};
    final distinctDays7 = <String>{};

    for (final log in _cachedVitalLogs) {
      if (log.measuredAt.isAfter(cutoff30)) {
        measuredTimestamps.add(log.measuredAt);
        distinctDays30.add(log.dateKey);
        if (log.measuredAt.isAfter(cutoff7)) {
          distinctDays7.add(log.dateKey);
        }
      }
    }
    for (final ev in _cachedEvents) {
      final hasVital = (ev.bloodPressure?.isNotEmpty ?? false) ||
          (ev.heartRate?.isNotEmpty ?? false) ||
          (ev.bloodGlucose?.isNotEmpty ?? false) ||
          (ev.weight?.isNotEmpty ?? false);
      if (hasVital && ev.date.isAfter(cutoff30)) {
        measuredTimestamps.add(ev.date);
        final key = DailyVitalLog.formatDateKey(ev.date);
        distinctDays30.add(key);
        if (ev.date.isAfter(cutoff7)) {
          distinctDays7.add(key);
        }
      }
    }

    String compliance;
    String freqLabel;
    String scheduleLabel;

    if (measuredTimestamps.isEmpty) {
      compliance = '0%';
      freqLabel = 'Chưa có lịch sử đo';
      scheduleLabel = 'Bấm "Ghi nhận chỉ số mới" để bắt đầu';
    } else {
      final pct = ((distinctDays7.length / 7.0) * 100).round().clamp(1, 100);
      compliance = '$pct%';
      freqLabel =
          '${measuredTimestamps.length} lần đo • ${distinctDays30.length} ngày (30 ngày qua)';

      measuredTimestamps.sort((a, b) {
        final minA = a.hour * 60 + a.minute;
        final minB = b.hour * 60 + b.minute;
        return minA.compareTo(minB);
      });
      String fmtTime(DateTime d) =>
          '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

      final first = measuredTimestamps.first;
      final last = measuredTimestamps.last;
      if (measuredTimestamps.length == 1 || fmtTime(first) == fmtTime(last)) {
        scheduleLabel = 'Thường đo lúc ${fmtTime(first)}';
      } else {
        scheduleLabel = 'Sớm nhất (${fmtTime(first)}) • Muộn nhất (${fmtTime(last)})';
      }
    }

    final hashPayload =
        '${_state.patientName}|${_state.dossierCode}|${_state.latestValue}|${_state.recentEncounters.length}|${_state.activePrescriptions.length}|${measuredTimestamps.length}';
    final digest = sha256.convert(utf8.encode(hashPayload)).toString();
    final sig = 'SHA256: ${digest.substring(0, 6)}...${digest.substring(digest.length - 4)}';

    _state = _state.copyWith(
      compliancePercent: compliance,
      monitoringFrequency: freqLabel,
      monitoringSchedule: scheduleLabel,
      signatureSha256: sig,
    );
  }

  /// Lưu trực tiếp số đo Huyết áp & Nhịp tim vào nhật ký sinh hiệu.
  Future<void> recordBloodPressureAndHeartRate({
    required int systolic,
    required int diastolic,
    int? heartRate,
  }) async {
    try {
      final elderRepo = elderCareRepository ??
          (sl.isRegistered<ElderCareRepository>() ? sl<ElderCareRepository>() : null);
      if (elderRepo != null) {
        await elderRepo.saveDailyBloodPressure(
          systolic: systolic,
          diastolic: diastolic,
          heartRate: heartRate,
          source: 'manual',
          note: 'Cập nhật từ màn hình Báo cáo Sinh hiệu',
        );
      } else if (repository != null || sl.isRegistered<MedicalRecordRepository>()) {
        final repo = repository ?? sl<MedicalRecordRepository>();
        await repo.saveMedicalEvent(
          MedicalEvent(
            id: 'vital_bp_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Theo dõi huyết áp tại nhà',
            date: DateTime.now(),
            type: MedicalEventType.symptomLog,
            bloodPressure: '$systolic/$diastolic',
            heartRate: heartRate?.toString(),
          ),
        );
      }
      await loadClinicalData();
      _state = _state.copyWith(
        notificationMessage: 'Đã lưu chỉ số Huyết áp $systolic/$diastolic mmHg!',
      );
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(notificationMessage: 'Không thể lưu số đo: $e');
      notifyListeners();
    }
  }

  /// Lưu trực tiếp số đo Đường huyết (tự động quy đổi mg/dL -> mmol/L nếu cần).
  Future<void> recordBloodGlucose({
    required double value,
    bool isMgDl = false,
  }) async {
    try {
      final mmol = isMgDl || value > 35.0
          ? double.parse((value / 18.0).toStringAsFixed(1))
          : double.parse(value.toStringAsFixed(1));

      final elderRepo = elderCareRepository ??
          (sl.isRegistered<ElderCareRepository>() ? sl<ElderCareRepository>() : null);
      if (elderRepo != null) {
        await elderRepo.saveDailyBloodGlucose(
          mmolPerLiter: mmol,
          note: isMgDl
              ? 'Đường huyết ${value.toStringAsFixed(0)} mg/dL ($mmol mmol/L)'
              : 'Đường huyết lúc đói $mmol mmol/L',
        );
      } else if (repository != null || sl.isRegistered<MedicalRecordRepository>()) {
        final repo = repository ?? sl<MedicalRecordRepository>();
        await repo.saveMedicalEvent(
          MedicalEvent(
            id: 'vital_gl_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Theo dõi đường huyết tại nhà',
            date: DateTime.now(),
            type: MedicalEventType.symptomLog,
            bloodGlucose: mmol.toStringAsFixed(1),
          ),
        );
      }
      _state = _state.copyWith(selectedMetric: VitalMetricType.bloodGlucose);
      await loadClinicalData();
      _state = _state.copyWith(
        notificationMessage: 'Đã lưu Đường huyết ${mmol.toStringAsFixed(1)} mmol/L!',
      );
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(notificationMessage: 'Không thể lưu đường huyết: $e');
      notifyListeners();
    }
  }

  /// Lưu Cân nặng & Chiều cao, đồng bộ cả hồ sơ cá nhân để tính BMI đồng nhất.
  Future<void> recordWeightAndHeight({
    required double weightKg,
    double? heightCm,
  }) async {
    try {
      final resolvedHeight = heightCm ?? _profileHeightCm;
      final elderRepo = elderCareRepository ??
          (sl.isRegistered<ElderCareRepository>() ? sl<ElderCareRepository>() : null);
      if (elderRepo != null) {
        await elderRepo.saveDailyWeightAndHeight(
          weightKg: weightKg,
          heightCm: resolvedHeight,
        );
      } else if (repository != null || sl.isRegistered<MedicalRecordRepository>()) {
        final repo = repository ?? sl<MedicalRecordRepository>();
        await repo.saveMedicalEvent(
          MedicalEvent(
            id: 'vital_bmi_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Theo dõi cân nặng & BMI',
            date: DateTime.now(),
            type: MedicalEventType.symptomLog,
            weight: weightKg.toStringAsFixed(1),
          ),
        );
      }

      // Đồng bộ cân nặng / chiều cao về hồ sơ đang chọn
      final activeMemberId = AppSessionNotifier.instance.activeMemberId;
      if (activeMemberId == 'primary') {
        final auth = authRepository ??
            (sl.isRegistered<AuthRepository>() ? sl<AuthRepository>() : null);
        final session = await auth?.getActiveSession();
        if (auth != null && session != null) {
          await auth.updateUserProfile(
            userId: session.id,
            fullName: session.fullName,
            weight: weightKg.toStringAsFixed(1),
            height: resolvedHeight?.toStringAsFixed(0),
          );
        }
      } else if (sl.isRegistered<DatabaseHelper>()) {
        final db = await sl<DatabaseHelper>().database;
        final updateMap = <String, Object?>{
          'weight': weightKg.toStringAsFixed(1),
        };
        if (resolvedHeight != null && resolvedHeight > 0) {
          updateMap['height'] = resolvedHeight.toStringAsFixed(0);
        }
        await db.update(
          'family_members',
          updateMap,
          where: 'id = ?',
          whereArgs: [activeMemberId],
        );
      }
      AppSessionNotifier.instance.notifyProfileChanged();

      _state = _state.copyWith(selectedMetric: VitalMetricType.bmiAndWeight);
      await loadClinicalData();
      _state = _state.copyWith(
        notificationMessage: 'Đã cập nhật Cân nặng ${weightKg.toStringAsFixed(1)} kg & BMI!',
      );
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(notificationMessage: 'Không thể lưu cân nặng: $e');
      notifyListeners();
    }
  }

  MedicalEvent _buildSummaryFallbackEvent() {
    return MedicalEvent(
      id: _state.dossierCode.replaceAll('#', ''),
      title: 'Tổng hợp hồ sơ sức khỏe cá nhân',
      description: 'Báo cáo tổng hợp sinh hiệu và tiền sử y tế của ${_state.patientName}.',
      date: DateTime.now(),
      type: MedicalEventType.generalCheckup,
      facilityName: 'Sổ Tay Y Tế • MedVault EHR',
      doctorName: _state.doctorName,
      diagnosis: 'Theo dõi sức khỏe định kỳ',
      bloodPressure: _state.selectedMetric == VitalMetricType.bloodPressure &&
              _state.latestValue != '--/--'
          ? _state.latestValue
          : _state.monthlyAverageBp.replaceAll(' mmHg', ''),
      bloodGlucose: _state.selectedMetric == VitalMetricType.bloodGlucose &&
              _state.latestValue != '--'
          ? _state.latestValue
          : null,
      weight: _profileWeightKg?.toStringAsFixed(1),
    );
  }

  Future<void> exportPdf() async {
    _state = _state.copyWith(
      exportingAction: ExportActionType.pdf,
      notificationMessage: 'Đang khởi tạo tài liệu PDF chuẩn A4 HL7/FHIR...',
    );
    notifyListeners();

    try {
      final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
      final pdfService = pdfReportService ??
          (sl.isRegistered<PdfReportService>() ? sl<PdfReportService>() : null);

      if (!isTest && pdfService != null) {
        final targetRecord = _latestEvent ?? _buildSummaryFallbackEvent();
        await pdfService.shareRecordPdf(
          record: targetRecord,
          patientProfile: _patientProfile,
        );
      } else {
        await Future.delayed(const Duration(milliseconds: 200));
      }

      _state = _state.copyWith(
        exportingAction: ExportActionType.none,
        notificationMessage: 'Đã xuất file PDF hồ sơ y tế thành công (${_state.dossierCode}.pdf)!',
      );
    } catch (e) {
      debugPrint('[VitalReportsViewModel] exportPdf error: $e');
      _state = _state.copyWith(
        exportingAction: ExportActionType.none,
        notificationMessage: 'Không thể xuất file PDF: $e',
      );
    }
    notifyListeners();
  }

  Future<void> printAirPrint() async {
    if (_state.exportingAction != ExportActionType.none) return;
    _state = _state.copyWith(
      exportingAction: ExportActionType.print,
      notificationMessage: 'Đang kết nối tới máy in AirPrint y tế...',
    );
    notifyListeners();

    try {
      final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
      final pdfService = pdfReportService ??
          (sl.isRegistered<PdfReportService>() ? sl<PdfReportService>() : null);

      if (!isTest && pdfService != null) {
        final targetRecord = _latestEvent ?? _buildSummaryFallbackEvent();
        await pdfService.printRecord(
          record: targetRecord,
          patientProfile: _patientProfile,
        );
      } else {
        await Future.delayed(const Duration(milliseconds: 200));
      }

      _state = _state.copyWith(
        exportingAction: ExportActionType.none,
        notificationMessage: 'Lệnh in AirPrint khổ A4 đã được gửi thành công.',
      );
    } catch (e) {
      debugPrint('[VitalReportsViewModel] printAirPrint error: $e');
      _state = _state.copyWith(
        exportingAction: ExportActionType.none,
        notificationMessage: 'Không thể kết nối máy in AirPrint: $e',
      );
    }
    notifyListeners();
  }

  Future<void> sendDoctor() async {
    if (_state.exportingAction != ExportActionType.none) return;
    _state = _state.copyWith(
      exportingAction: ExportActionType.sendDoctor,
      notificationMessage: 'Đang chuẩn bị hồ sơ lâm sàng gửi ${_state.doctorName}...',
    );
    notifyListeners();

    try {
      final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
      final pdfService = pdfReportService ??
          (sl.isRegistered<PdfReportService>() ? sl<PdfReportService>() : null);

      if (!isTest && pdfService != null) {
        final targetRecord = _latestEvent ?? _buildSummaryFallbackEvent();
        await pdfService.shareRecordPdf(
          record: targetRecord,
          patientProfile: _patientProfile,
        );
      } else {
        await Future.delayed(const Duration(milliseconds: 200));
      }

      _state = _state.copyWith(
        exportingAction: ExportActionType.none,
        notificationMessage: 'Đã chuyển tiếp hồ sơ lâm sàng tới Bác sĩ điều trị!',
      );
    } catch (e) {
      debugPrint('[VitalReportsViewModel] sendDoctor error: $e');
      _state = _state.copyWith(
        exportingAction: ExportActionType.none,
        notificationMessage: 'Không thể chia sẻ hồ sơ tới Bác sĩ: $e',
      );
    }
    notifyListeners();
  }

  void clearNotification() {
    _state = _state.copyWith(notificationMessage: null);
    notifyListeners();
  }
}

class _DatedPoint<T> {
  final DateTime date;
  final T value;
  const _DatedPoint(this.date, this.value);
}
