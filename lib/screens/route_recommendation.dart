import 'dart:math';

/// 추천 이동 수단
enum RecommendedMode { bus, walk }

/// 추천 수단과 예상 소요 시간, 지각 여부, 화면에 표시할 이유를 담는다.
class RouteDecision {
  final RecommendedMode mode;

  final int? busTotalMinutes; // T_bus_total = T_wait + T_travel
  final int? walkMinutes; // T_walk
  final int? waitMinutes; // T_wait (추천 버스 도착까지)
  final int? travelMinutes; // T_travel (출발 정류장 -> 다음 수업 건물 방향 버스 이동)
  final int? limitMinutes; // T_limit (수업까지 남은 시간)

  final int waitingCount; // N_wait (보정된 대기 인원)
  final int failedBusCount; // K (만차로 보낸 버스 수)

  /// 추천 수단으로 가도 수업 시간 안에 못 들어가는 경우 true
  final bool willBeLate;

  final String reason; // UI에 보여줄 한 줄 설명

  const RouteDecision({
    required this.mode,
    required this.waitingCount,
    required this.failedBusCount,
    required this.willBeLate,
    required this.reason,
    this.busTotalMinutes,
    this.walkMinutes,
    this.waitMinutes,
    this.travelMinutes,
    this.limitMinutes,
  });

  bool get isBus => mode == RecommendedMode.bus;
  bool get isWalk => mode == RecommendedMode.walk;
}

/// 탑승 예측과 위치·수업 정보를 바탕으로 버스 또는 도보를 추천한다.
class RouteRecommender {
  /// 도보 소요 시간에 적용하는 분당 이동 거리(m). 약 1.1m/s.
  static const double walkingSpeedMetersPerMin = 67.0;

  /// 지구 반지름 (m) - Haversine 계산용
  static const double earthRadiusMeters = 6371000.0;

  /// 제보 혼잡도를 여유=1, 보통=2, 약간 혼잡=3, 혼잡=4로 변환한다.
  /// 나머지 입력은 0을 반환한다.
  static int congestionLevelToIndex(String? level) {
    switch (level?.trim()) {
      case '여유':
        return 1;
      case '보통':
        return 2;
      case '약간 혼잡':
        return 3;
      case '혼잡':
        return 4;
      default:
        return 0;
    }
  }

  /// 확인된 대기 인원 [nApp]과 제보 기반 추정치 중 큰 값을 반환한다.
  /// 추정치는 혼잡도 지수 [p]가 0 이하일 때 0이며, 양수일 때 10p + 5다.
  static int estimateWaitingCount({required int nApp, required int p}) {
    final reportEstimate = (p <= 0) ? 0 : (10 * p) + 5;
    return max(nApp, reportEstimate);
  }

  /// 두 위도·경도 좌표 사이 지표면 거리를 Haversine 공식으로 계산한다(m).
  static double haversineMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    double toRad(double deg) => deg * pi / 180;

    final dLat = toRad(lat2 - lat1);
    final dLng = toRad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(toRad(lat1)) * cos(toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusMeters * c;
  }

  /// 거리(m)로부터 도보 소요 시간(분)을 올림 계산.
  static int walkMinutesFromDistance(double distanceMeters) {
    if (distanceMeters <= 0) return 0;
    return (distanceMeters / walkingSpeedMetersPerMin).ceil();
  }

  /// 현재 좌표 -> 목적지 좌표 도보 시간(분).
  static int walkMinutesBetween(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) {
    final distance = haversineMeters(fromLat, fromLng, toLat, toLng);
    return walkMinutesFromDistance(distance);
  }

  /// 버스 총 소요 시간은 [waitMinutes]와 [travelMinutes]의 합이다.
  /// 버스로 [limitMinutes] 이내에 도착하면 버스를 우선한다. 그 외에는
  /// [walkMinutes]와 버스 총 소요 시간이 더 짧은 쪽을 고르며, 같으면 버스를 고른다.
  /// 한 수단의 소요 시간만 있으면 해당 수단을, 둘 다 없으면 버스를 반환한다.
  static RouteDecision decide({
    required int waitingCount, // N_wait
    required int failedBusCount, // K
    int? waitMinutes, // T_wait (추천 버스 없으면 null)
    int? travelMinutes, // T_travel, home_screen.dart에서 계산한 버스 이동 시간
    int? walkMinutes, // T_walk (GPS 없으면 null)
    int? limitMinutes, // T_limit (수업 없으면 null)
  }) {
    // T_bus_total: 추천 버스가 있고 이동시간도 알 때만 계산 가능
    final int? busTotal = (waitMinutes != null && travelMinutes != null)
        ? waitMinutes + travelMinutes
        : null;

    RecommendedMode mode;
    String reason;
    bool willBeLate = false;

    if (busTotal == null && walkMinutes == null) {
      mode = RecommendedMode.bus;
      reason = waitMinutes == null
          ? '현재 확인 가능한 버스 도착 정보가 없어, 도보 이동을 함께 고려해 주세요.'
          : '도보 이동 정보를 확인할 수 없어, 현재 버스 도착 정보를 기준으로 안내합니다.';
    } else if (busTotal == null) {
      // 버스 총 소요 시간을 계산할 수 없으면 도보를 안내한다.
      mode = RecommendedMode.walk;
      reason = '대기 인원이 많아 가까운 버스 탑승이 어려울 수 있어, 도보 이동을 추천합니다.';
      willBeLate = (limitMinutes != null && walkMinutes! > limitMinutes);
    } else if (walkMinutes == null) {
      // 도보 소요 시간을 계산할 수 없으면 버스 정보를 기준으로 안내한다.
      mode = RecommendedMode.bus;
      reason = '도보 이동 정보를 확인할 수 없어, 현재 버스 도착 정보를 기준으로 안내합니다.';
      willBeLate = (limitMinutes != null && busTotal > limitMinutes);
    } else if (limitMinutes != null && busTotal <= limitMinutes) {
      // 버스로 수업 시간 안에 도착 가능 -> 버스 우선
      mode = RecommendedMode.bus;
      reason = '버스 도착 시간과 다음 수업까지 남은 시간을 기준으로, 버스 이동을 추천합니다.';
      willBeLate = false;
    } else {
      // 버스가 수업 시간을 못 맞추거나 수업 일정이 없음 -> 더 빠른 수단
      if (walkMinutes < busTotal) {
        mode = RecommendedMode.walk;
        reason = limitMinutes == null
            ? '예상 이동 시간이 더 짧아, 도보 이동을 추천합니다.'
            : '버스 이동으로는 다음 수업 시간에 맞추기 어려워, 도보 이동을 추천합니다.';
      } else {
        mode = RecommendedMode.bus;
        reason = limitMinutes == null
            ? '예상 이동 시간이 더 짧아, 버스 이동을 추천합니다.'
            : '도보 이동보다 버스 이동의 예상 소요 시간이 더 짧아, 버스 이동을 추천합니다.';
      }

      final chosen = (mode == RecommendedMode.walk) ? walkMinutes : busTotal;
      willBeLate = (limitMinutes != null && chosen > limitMinutes);
    }

    return RouteDecision(
      mode: mode,
      waitingCount: waitingCount,
      failedBusCount: failedBusCount,
      willBeLate: willBeLate,
      reason: reason,
      busTotalMinutes: busTotal,
      walkMinutes: walkMinutes,
      waitMinutes: waitMinutes,
      travelMinutes: travelMinutes,
      limitMinutes: limitMinutes,
    );
  }
}
