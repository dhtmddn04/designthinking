const koreanWeekdays = ['일', '월', '화', '수', '목', '금', '토'];

/** 서버 로컬 날짜의 한글 요일을 반환한다. */
function getKoreanWeekday(date) {
  return koreanWeekdays[date.getDay()];
}

/** 시간표 시각에서 시·분만 읽어 자정 기준 분으로 변환한다. */
function timeToMinute(time) {
  const [hour, minute] = time.split(':').map(Number);
  return hour * 60 + minute;
}

module.exports = { getKoreanWeekday, timeToMinute };
