import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../l10n/app_localizations.dart';
import '../services/api_service.dart';
import '../utils/campus_stations.dart';
import '../utils/campus_time.dart';
import 'route_recommendation.dart';

const List<String> _congestionLevels = ['여유', '보통', '약간 혼잡', '혼잡'];
const Duration _cooldown = Duration(minutes: 5);

const double _nearStationThresholdMeters = 50.0;

/// 정류장별 혼잡도 제보와 최근 집계를 표시하는 탭.
class OpinionScreen extends StatefulWidget {
  final int? userId;

  const OpinionScreen({super.key, required this.userId});

  @override
  State<OpinionScreen> createState() => _OpinionScreenState();
}

class _OpinionScreenState extends State<OpinionScreen>
    with AutomaticKeepAliveClientMixin {
  // 드롭다운 선택 상태 (null = 미선택)
  String? _selectedLocation;
  String? _selectedCongestion;
  StreamSubscription<Position>? _positionSubscription;
  Position? _currentPosition;
  bool _locationPermissionGranted = false;

  // 테스트 모드를 켜면 정류장 선택만으로 위치 조건을 통과한다.
  static const bool _useTestNearStation = false;

  bool get _isWeekend => isWeekend(DateTime.now());

  // 탭 선택 상태
  int _selectedTab = 0;

  // 혼잡도 카운트 데이터
  final Map<String, Map<String, int>> _counts = {
    for (final loc in campusStationNames)
      loc: {for (final level in _congestionLevels) level: 0},
  };

  // 사용자별 제보 시각으로 5분 쿨다운을 계산한다.
  static final Map<int, DateTime> _lastReportedAtByUser = {};

  DateTime? get _lastReportedAt {
    final userId = widget.userId;
    if (userId == null) return null;

    return _lastReportedAtByUser[userId];
  }

  // 1초 타이머 (쿨다운 카운트다운)
  Timer? _ticker;
  Timer? _summaryTimer;

  // 테마 색상
  static const Color _primary = Color(0xFF2563EB);
  static const Color _barColor = Color(0xFF2563EB);
  static const Color _barBg = Color(0xFFE5E7EB);
  static const Color _textDark = Color(0xFF111827);
  static const Color _textGray = Color(0xFF6B7280);

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _loadOpinionSummaries();
    _initLocation();

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_canReport) setState(() {});
    });

    _summaryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _loadOpinionSummaries();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _summaryTimer?.cancel();
    _positionSubscription?.cancel();
    super.dispose();
  }

  // 쿨다운 계산
  Duration get _remainingCooldown {
    if (_lastReportedAt == null) return Duration.zero;
    final elapsed = DateTime.now().difference(_lastReportedAt!);
    if (elapsed >= _cooldown) return Duration.zero;
    return _cooldown - elapsed;
  }

  bool get _canReport => _remainingCooldown == Duration.zero;

  String get _cooldownText {
    final l10n = AppLocalizations.of(context)!;

    final r = _remainingCooldown;
    final m = r.inMinutes;
    final s = r.inSeconds % 60;

    if (m > 0) return l10n.cooldownMinutesSeconds(m, s);
    return l10n.cooldownSeconds(s);
  }

  String _congestionDisplayText(String level) {
    final l10n = AppLocalizations.of(context)!;

    switch (level) {
      case '여유':
        return l10n.congestionLight;
      case '보통':
        return l10n.congestionNormal;
      case '약간 혼잡':
        return l10n.congestionBusy;
      case '혼잡':
        return l10n.congestionCrowded;
      default:
        return level;
    }
  }

  bool get _isNearSelectedLocation {
    final location = _selectedLocation;

    if (location == null) return false;

    // 테스트용: 정류장을 선택하면 무조건 근처로 처리
    if (_useTestNearStation) return true;

    if (!_locationPermissionGranted || _currentPosition == null) return false;

    final coords = stationCoordinates[location];
    if (coords == null) return false;

    final distance = RouteRecommender.haversineMeters(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      coords['lat']!,
      coords['lng']!,
    );

    return distance <= _nearStationThresholdMeters;
  }

  String get _locationStatusText {
    final l10n = AppLocalizations.of(context)!;

    if (_selectedLocation == null) {
      return l10n.selectStopToCheckDistance;
    }

    if (_useTestNearStation) {
      return l10n.testModeNearStop(
        stationDisplayName(context, _selectedLocation!),
      );
    }

    if (!_locationPermissionGranted) {
      return l10n.cannotCheckLocation;
    }

    if (_currentPosition == null) {
      return l10n.checkingLocation;
    }

    final coords = stationCoordinates[_selectedLocation];
    if (coords == null) {
      return l10n.cannotCheckStopLocation;
    }

    final distance = RouteRecommender.haversineMeters(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      coords['lat']!,
      coords['lng']!,
    );

    final distanceText = distance < 1000
        ? '${distance.toStringAsFixed(0)}m'
        : '${(distance / 1000).toStringAsFixed(1)}km';

    if (distance <= _nearStationThresholdMeters) {
      return l10n.nearSelectedStop(
        stationDisplayName(context, _selectedLocation!),
        distanceText,
      );
    }

    return l10n.reportOnlyWithin50m(distanceText);
  }

  bool get _canReportByLocation {
    if (_useTestNearStation) {
      return _selectedLocation != null;
    }

    return _selectedLocation != null &&
        _locationPermissionGranted &&
        _currentPosition != null &&
        _isNearSelectedLocation;
  }

  Future<void> _initLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      if (!mounted) return;
      setState(() {
        _locationPermissionGranted = false;
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      setState(() {
        _locationPermissionGranted = false;
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _locationPermissionGranted = true;
    });

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (!mounted) return;
      setState(() {
        _currentPosition = position;
      });
    } catch (_) {}

    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 0,
          ),
        ).listen((position) {
          if (!mounted) return;

          setState(() {
            _currentPosition = position;
          });
        });
  }

  void _showWeekendReportDialog() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            l10n.reportUnavailable,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Text(l10n.weekendReportUnavailable),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.ok),
            ),
          ],
        );
      },
    );
  }

  // 제보 처리
  Future<void> _submitReport() async {
    final l10n = AppLocalizations.of(context)!;
    if (widget.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.loginRequired),
          backgroundColor: const Color(0xFFF59E0B),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }
    if (_isWeekend) {
      _showWeekendReportDialog();
      return;
    }
    if (_selectedLocation == null || _selectedCongestion == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedLocation == null
                ? l10n.selectReportLocationMessage
                : l10n.selectCongestionMessage,
          ),
          backgroundColor: const Color(0xFFF59E0B),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    if (_currentPosition == null && _locationPermissionGranted) {
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        if (!mounted) return;

        setState(() {
          _currentPosition = position;
        });
      } catch (_) {}
    }

    if (!_isNearSelectedLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_locationStatusText),
          backgroundColor: const Color(0xFFF59E0B),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    if (!_canReport) {
      _showCooldownDialog();
      return;
    }

    try {
      final result = await ApiService.submitOpinion(
        userId: widget.userId!,
        stopName: _selectedLocation!,
        congestionLevel: _selectedCongestion!,
        comment: null,
      );
      if (!mounted) return;

      if (result['success'] == true) {
        setState(() {
          _lastReportedAtByUser[widget.userId!] = DateTime.now();
        });

        final tabIndex = campusStationNames.indexOf(_selectedLocation!);
        if (tabIndex != -1) {
          setState(() {
            _selectedTab = tabIndex;
          });
        }

        await _loadOpinionSummaries();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.reportSubmitSuccess(
                stationDisplayName(context, _selectedLocation!),
                _congestionDisplayText(_selectedCongestion!),
              ),
            ),
            backgroundColor: _primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.reportSubmitFailed),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.serverConnectionFailed),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  Future<void> _loadOpinionSummaries() async {
    try {
      final result = await ApiService.getOpinionSummaries();

      if (!mounted) return;

      if (result['success'] == true) {
        final summaries = result['summaries'] as Map<String, dynamic>;

        setState(() {
          for (final location in campusStationNames) {
            final summary = summaries[location];
            if (summary == null) continue;

            final levelCounts = summary['levelCounts'] as Map<String, dynamic>;

            for (final level in _congestionLevels) {
              _counts[location]![level] = levelCounts[level] ?? 0;
            }
          }
        });
      }
    } catch (e) {
      // 홈/의견 화면 진입 때마다 에러 팝업 뜨면 거슬리니까 일단 조용히 무시
    }
  }

  // 쿨다운 다이얼로그
  void _showCooldownDialog() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.timer_outlined, color: Color(0xFFF59E0B)),
            const SizedBox(width: 8),
            Text(
              l10n.cooldownTitle,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        content: Text(
          l10n.cooldownMessage(_cooldownText),
          style: const TextStyle(fontSize: 14, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n.ok,
              style: const TextStyle(
                color: Color(0xFF2563EB),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 현재 탭 전체 건수
  int get _currentTotal {
    final loc = campusStationNames[_selectedTab];
    return _counts[loc]!.values.fold(0, (a, b) => a + b);
  }

  // 동률이면 혼잡도 표시 순서에서 먼저 나오는 단계를 강조한다.
  String? get _highlightLevel {
    final loc = campusStationNames[_selectedTab];
    final map = _counts[loc]!;
    final total = map.values.fold(0, (a, b) => a + b);
    if (total == 0) return null;
    return map.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final l10n = AppLocalizations.of(context)!;
    final bool canSubmitNow =
        !_isWeekend && _canReport && _isNearSelectedLocation;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 제목
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 44, 20, 0),
                child: Text(
                  l10n.reportTitle,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  l10n.reportSubtitle,
                  style: const TextStyle(fontSize: 14, color: _textGray),
                ),
              ),
              const SizedBox(height: 24),

              // 드롭다운
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.reportLocation,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildDropdown(
                            value: _selectedLocation,
                            hint: l10n.selectLocation,
                            items: campusStationNames,
                            onChanged: (v) =>
                                setState(() => _selectedLocation = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.feltCongestion,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildDropdown(
                            value: _selectedCongestion,
                            hint: l10n.selectCongestion,
                            items: _congestionLevels,
                            onChanged: (v) =>
                                setState(() => _selectedCongestion = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              _buildLocationStatusBox(),

              const SizedBox(height: 16),

              // 제보하기 버튼
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _submitReport,
                    icon: Icon(
                      _isWeekend
                          ? Icons.block
                          : !_canReport
                          ? Icons.lock_clock
                          : !_isNearSelectedLocation
                          ? Icons.location_on_outlined
                          : Icons.play_arrow,
                      size: 20,
                    ),
                    label: Text(
                      _isWeekend
                          ? l10n.reportUnavailable
                          : !_canReport
                          ? l10n.canReportAfter(_cooldownText)
                          : !_isNearSelectedLocation
                          ? l10n.reportNearStopOnly
                          : l10n.submitReport,
                      style: TextStyle(
                        fontSize: canSubmitNow ? 16 : 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canSubmitNow
                          ? _primary
                          : const Color(0xFF9CA3AF),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // 실시간 제보 현황 헤더
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      l10n.realtimeReportStatus,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'LIVE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  l10n.reportStatusSubtitle,
                  style: const TextStyle(fontSize: 13, color: _textGray),
                ),
              ),
              const SizedBox(height: 16),

              // 탭 바
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: List.generate(campusStationNames.length, (i) {
                      final isSelected = _selectedTab == i;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? _primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              stationDisplayName(
                                context,
                                campusStationNames[i],
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : _textGray,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 혼잡도 카드
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            stationDisplayName(
                              context,
                              campusStationNames[_selectedTab],
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          Text(
                            l10n.totalReports(_currentTotal),
                            style: const TextStyle(
                              fontSize: 13,
                              color: _textGray,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      ...() {
                        final loc = campusStationNames[_selectedTab];
                        final total = _currentTotal;
                        final highlight = _highlightLevel;
                        return _congestionLevels.map((level) {
                          final count = _counts[loc]![level] ?? 0;
                          return _CongestionBar(
                            label: _congestionDisplayText(level),
                            count: count,
                            total: total,
                            highlight: highlight != null && level == highlight,
                            barColor: _barColor,
                            barBg: _barBg,
                          );
                        });
                      }(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 하단 안내 문구 (가운데 정렬)
              SizedBox(
                width: double.infinity,
                child: Text(
                  l10n.recentReportNotice,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // CCTV 보완 안내 박스
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.cctvSupplementNotice,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationStatusBox() {
    final bool canReportHere = _canReportByLocation;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: canReportHere
              ? const Color(0xFFEFFDF4)
              : const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: canReportHere
                ? const Color(0xFFBBF7D0)
                : const Color(0xFFFDE68A),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              canReportHere
                  ? Icons.check_circle_outline_rounded
                  : Icons.location_on_outlined,
              size: 18,
              color: canReportHere
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFF59E0B),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _locationStatusText,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: canReportHere
                      ? const Color(0xFF166534)
                      : const Color(0xFF92400E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 드롭다운 빌더
  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: value == null
              ? const Color(0xFF2563EB)
              : const Color(0xFFD1D5DB),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            hint,
            style: const TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
          ),
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF6B7280),
          ),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF111827),
          ),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    items == _congestionLevels
                        ? _congestionDisplayText(e)
                        : items == campusStationNames
                        ? stationDisplayName(context, e)
                        : e,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _CongestionBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final bool highlight;
  final Color barColor;
  final Color barBg;

  const _CongestionBar({
    required this.label,
    required this.count,
    required this.total,
    required this.highlight,
    required this.barColor,
    required this.barBg,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ratio = total > 0 ? count / total : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
                color: highlight
                    ? const Color(0xFF111827)
                    : const Color(0xFF6B7280),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                children: [
                  Container(height: 10, color: barBg),
                  FractionallySizedBox(
                    widthFactor: ratio.clamp(0.0, 1.0),
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: highlight ? barColor : const Color(0xFFBFDBFE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 36,
            child: Text(
              l10n.reportCount(count),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
                color: highlight
                    ? const Color(0xFF111827)
                    : const Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
