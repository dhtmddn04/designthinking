/// 주어진 날짜의 요일이 토요일 또는 일요일인지 확인한다.
bool isWeekend(DateTime date) {
  return date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
}

/// 시간표 조회 값에서 시와 분을 읽어 자정부터 경과한 분으로 변환한다.
///
/// 두 정수로 파싱할 수 없으면 null을 반환한다. 시·분 범위를 검사하는
/// 입력 처리에는 별도의 검증이 필요하다.
int? parseScheduleTimeToMinutes(String? text) {
  if (text == null) return null;
  final parts = text.trim().split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  return hour * 60 + minute;
}
