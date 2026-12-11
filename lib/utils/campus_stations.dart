import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

/// 정류장 선택 목록과 제보 탭에서 사용하는 표시 순서.
const campusStationNames = ['정문', '외대', '전정대'];

/// 홈과 혼잡도 제보 화면의 거리 계산에 사용하는 정류장 위도·경도.
const Map<String, Map<String, double>> stationCoordinates = {
  '정문': {'lat': 37.2475167, 'lng': 127.0779039},
  '외대': {'lat': 37.24512, 'lng': 127.078460},
  '전정대': {'lat': 37.24051, 'lng': 127.0825},
};

/// API 정류장 이름을 현재 언어의 화면 표시 이름으로 변환한다.
String stationDisplayName(BuildContext context, String station) {
  final l10n = AppLocalizations.of(context)!;
  switch (station) {
    case '정문':
      return l10n.mainGateStation;
    case '외대':
      return l10n.oedaeStation;
    case '전정대':
      return l10n.jeonjeongdaeStation;
    default:
      return station;
  }
}
