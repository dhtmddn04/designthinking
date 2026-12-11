# 시스템 아키텍처 및 데이터 흐름

[KHU BUS README](../README.md)

## 구성과 기술 스택

| 구성 | 사용 기술 |
| --- | --- |
| 모바일 | Flutter, Dart, `http`, `geolocator`, `shared_preferences`, Flutter Localizations 및 한국어·영어 ARB |
| API | Node.js, Express 5, JSON REST API, `mysql2`, `dotenv`, `bcryptjs` |
| 데이터 | MySQL, 경기버스정보시스템(GBIS) 실시간 도착정보, Express 프로세스 내 최신 대기인원 |
| 영상 집계 | Python, Ultralytics YOLOv8n, OpenCV, `requests` |
| 프로토타입 | 종이 프로토타입, Figma |

```mermaid
flowchart LR
    GPS["기기 GPS"] --> APP["Flutter 앱"]
    APP --> REC["탑승 예측·이동 수단 추천"]
    APP <-->|"JSON REST API"| API["Node.js · Express"]
    API <-->|"실시간 도착·좌석"| GBIS["GBIS"]
    API <-->|"사용자·시간표·제보·예약"| DB[("MySQL")]
    CAM["정문 웹캠 · YOLOv8n"] -->|"대기인원 POST"| API
    API <-->|"최신 인원·갱신 시각"| MEM["서버 메모리"]
```

## 데이터 흐름

- **도착과 추천** · 앱은 [ApiService](../lib/services/api_service.dart)로 도착편·혼잡도·개인 시간표를 받아 홈에서 탑승편과 이동 수단을 계산합니다. [Express 서버](../backend/server.js)는 도착 정보를 정규화하고 제보를 집계합니다. [계산 방식](ALGORITHMS.md)
- **대기인원** · [웹캠 프로그램](../cctv_detection/waiting_counter.py)은 인원수를 보내고 [대기인원 API](../backend/routes/waiting.routes.js)는 최신 인원과 갱신 시각을 메모리에 저장합니다. 현재 홈의 테스트 설정은 정문 기초값으로 고정값 20명을 사용합니다. [테스트 설정과 한계](VALIDATION.md#현재-한계와-개선-방향)
- **프로필과 시간표** · [인증 API](../backend/routes/auth.routes.js)는 비밀번호를 `bcryptjs`로 해싱합니다. 자동 로그인을 켜면 [앱이 사용자 정보를 기기에 저장](../lib/screens/main_screen.dart)합니다. 회원가입·로그인, 휴대전화·휠체어 설정 수정, 시간표 등록·조회·수정·삭제를 지원하며 [시간표 API](../backend/routes/schedule.routes.js)는 같은 요일 수업의 시간 겹침을 검사합니다.
- **저상버스 예약** · 예약을 MySQL에 저장하고 서버의 주기 작업에서 예상 탑승 시각을 확정합니다. 홈에서 가장 가까운 도착편이 9번이면, 휠체어 이용 설정과 관계없이 해당 정류장·시각에 휠체어 예약이 있는지와 예약 건수를 볼 수 있습니다. [홈 화면](../lib/screens/home_screen.dart) · [예약 처리 규칙](ALGORITHMS.md#저상버스-탑승권)

## 서비스 화면

- **홈** · 출발 정류장을 선택해 다음 수업, 가장 가까운 도착편, 혼잡도, 버스·도보 추천과 이유를 확인합니다. 홈에서 원터치 제보와 버스 줄서기를 이용할 수 있습니다. [홈 화면](../lib/screens/home_screen.dart)
- **탑승 예측** · 도착편별 예상 수용 인원과 탑승 가능성, 추천 차량을 확인합니다. 버스 도착이 예상된 시각 이후에는 탑승을 완료하거나 다음 후보를 계산할 수 있습니다. [탑승 예측 화면](../lib/screens/boarding_prediction_screen.dart)
- **혼잡도 제보** · 정류장 근처에서 네 단계 중 하나를 고르고, 필요하면 의견을 덧붙입니다. 다른 이용자의 최근 제보도 확인할 수 있습니다. [제보 화면](../lib/screens/opinion_screen.dart)
- **저상버스 예약** · 휠체어 이용 설정을 켠 사용자는 평일 9번을 예약·취소하고 탑승 후보가 확인되면 예상 탑승권을 봅니다. [예약 화면](../lib/screens/reservation_screen.dart)
- **프로필·시간표** · 휴대전화와 휠체어 이용 설정을 수정하고 수업 일정을 관리할 수 있습니다. [프로필 화면](../lib/screens/profile_screen.dart)

## 정류장별 도착 데이터

| 정류장 | 출처 및 보정 |
| --- | --- |
| 정문 | GBIS의 9·1112·5100·7000·M5107번 실시간 도착 정보 |
| 외대 | GBIS의 9·1112·5100·7000번 실시간 도착 정보와 정문 M5107번 도착 예상 시각에 1분을 더한 값 |
| 전정대 | MySQL 평일 고정 시간표에서 9·1112·5100·7000번의 노선별 다음 출발편을 선택합니다. 별도 GBIS 정류장에서 조회한 M5107번 도착까지 남은 시간에서 10분을 빼 합칩니다. M5107 조회 실패 시 고정 시간표 결과를 반환하고, 주말에는 빈 목록을 반환합니다. |

두 도착 API는 `arrivals` 배열에 노선, 남은 분(`arrivalMinute`), 표시 문구를 담아 시간순으로 반환합니다. 실시간 목록은 제공되는 차량번호·잔여 좌석을 담고, 고정 시간표는 예정 출발 시각을 담습니다. 보정 후 남은 시간이 음수인 실시간 항목은 제외합니다. [버스 라우터](../backend/routes/bus.routes.js)

## 저장소 구조

- [`lib/screens/`](../lib/screens/) · 홈, 탑승 예측, 예약, 혼잡도 제보, 프로필·시간표, 버스·도보 추천
- [`lib/services/`](../lib/services/) · 앱 API 클라이언트와 언어 설정
- [`lib/utils/`](../lib/utils/) · 공통 정류장 및 시간 처리
- [`lib/widgets/`](../lib/widgets/)와 [`lib/l10n/`](../lib/l10n/) · UI 구성 요소, 한국어·영어 리소스와 생성 코드
- [`backend/`](../backend/) · Express 서버와 MySQL 연결, [API 라우터](../backend/routes/)와 [서버 시간 처리](../backend/utils/)
- [`cctv_detection/`](../cctv_detection/) · 정문 웹캠의 대기구역 인원 탐지 및 전송
- [`assets/`](../assets/)와 [`test/`](../test/) · 앱 아이콘과 Flutter 기본 템플릿 테스트
