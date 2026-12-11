# KHU BUS

<img src="assets/icon/app_icon.png" alt="KHU BUS 앱 아이콘" width="104">

**다음 수업까지 15분, 버스를 기다릴지 지금 걸어갈지 판단을 돕는 경희대학교 국제캠퍼스 이동 앱**

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Express](https://img.shields.io/badge/Express-222222?logo=express&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?logo=mysql&logoColor=white)
![OpenCV](https://img.shields.io/badge/OpenCV-5C3EE8?logo=opencv&logoColor=white)

**[앱 시연 영상 보기](https://drive.google.com/file/d/1i85eIuZN76Pu98GmppR7DOny7-ZIg2Kk/view)**

[Overview](#project-overview) · [Problem](#background--problem) · [Design Process](#design-thinking-process) · [Features](#key-features) · [Stack](#tech-stack) · [Architecture](#system-architecture--data-flow) · [Algorithms](#core-algorithms)

[User Testing](#user-testing--results) · [Validation](#code-quality--validation) · [Structure](#project-structure) · [Setup](#getting-started) · [Team](#team--contributions) · [Limitations](#limitations--future-work) · [Resources](#project-resources)

## Project Overview

KHU BUS는 정류장별 도착 정보와 대기인원으로 **내가 탈 수 있을 것으로 예상되는 첫 버스**를 찾습니다. 개인 시간표에서 다음 강의실과 시작 시각을 읽고, 버스 탑승까지 기다리는 시간과 지금 출발했을 때의 도보 시간을 비교해 이동 수단을 안내합니다.

| 항목 | 내용 |
| --- | --- |
| 팀 · 교과목 | IDLE · 경희대학교 디자인적 사고 |
| 개발 기간 | 2026.03.13 ~ 2026.06.20 |
| 대상 | 경희대학교 국제캠퍼스 구성원 |
| 구현 기준 | `refactor/final-cleanup`의 [`d768ff9`](https://github.com/dhtmddn04/designthinking/commit/d768ff9) |

## Background & Problem

국제캠퍼스에서는 강의 건물 사이 거리가 길고 경사가 있어 15분의 수업 간 휴식 시간에 이동이 빠듯합니다. 버스가 곧 도착해도 대기 줄이 길면 한 대 이상 보내야 하므로, 학생에게 필요한 정보는 **지금 기다렸을 때 탈 버스와 수업에 맞춰 도착할 수 있는지**입니다.

팀은 교내 버스를 직접 타며 시간을 쟀고, 정류장 관찰과 대학생 커뮤니티 사례 조사, 학생 4명 인터뷰를 진행했습니다. 초기 현장 측정 사례에서 대기 시간은 **3~10분**, 버스 이동 전체는 **8~16분**이었습니다. 혼잡 시간대 전정대에서 **100명 이상**이 기다리는 사례도 관찰했습니다. 수치는 기말 발표 자료 4~6쪽의 현장 기록에 해당합니다.

## Design Thinking Process

| 단계 | 조사와 설계 결정 |
| --- | --- |
| Empathize | 직접 이동, 정류장 관찰, 커뮤니티 조사, 인터뷰로 도착 시각을 알아도 탑승 가능성을 판단하기 어렵다는 점을 확인했습니다. |
| Define | 다음 수업에 맞출 수 있는 이동 수단 선택을 문제로 정의했습니다. 이동 성향과 신체 부담이 다른 네 가지 페르소나를 만들고, 휠체어를 사용하는 외국인 교원을 Extreme Persona로 설정했습니다. |
| Ideate | Brainwriting과 Brainstorming을 통해 버스·도보 추천, 사전 탑승 의사 표시, 현장 혼잡도 제보, 저상버스 예약을 구상했습니다. |
| Prototype | 종이 프로토타입과 Figma에서 화면 흐름을 검토하고 Flutter로 구현했습니다. 의미가 모호하다는 피드백을 받은 탑승 확률 표기는 제거했습니다. |
| Test | 중간 발표와 설문 피드백을 반영해 대기인원 수집 방식, 추천 설명, 제보 UX, 시간표와 프로필 편집을 다듬고 영어 지원을 추가했습니다. |

| 확인한 문제 | 반영한 설계 |
| --- | --- |
| 사전 탑승 의사만 집계하면 앱을 쓰지 않는 대기자가 빠짐 | 정문 웹캠으로 대기구역 인원을 집계하는 경로를 만들고, 정류장 혼잡도 제보를 대기인원 추정에 활용했습니다. |
| 잔여 좌석과 교내 정류장에서 실제로 태울 수 있는 인원 사이에 차이가 생김 | 정류장별 수용 인원 규칙을 적용하고 사용자가 `아직 대기 중`을 선택하면 다음 후보를 계산하도록 했습니다. |
| 제보에 여러 단계가 필요하고 추천 이유를 이해하기 어려움 | 홈에 원터치 제보를 추가하고 제보 탭에 정류장 반경 확인을 적용했습니다. 추천에는 하차 안내나 선택 이유를 표시하고 가까운 건물에는 도보 규칙을 적용했습니다. |
| 휠체어 이용자가 탈 수 있는 차량과 시각을 미리 알기 어려움 | 9번 저상버스 앱 내부 예약, 중복 제한, 예상 탑승권을 구현했습니다. |

## Key Features

| 화면 | 사용자 흐름 |
| --- | --- |
| [홈](lib/screens/home_screen.dart) | 출발 정류장을 선택하고 다음 수업, 가장 가까운 도착편, 혼잡도, 버스·도보 추천과 추천 이유를 확인합니다. |
| [탑승 예측](lib/screens/boarding_prediction_screen.dart) | 홈에서 버스 줄서기를 선택하면 도착편별 예상 수용 인원, 탑승 가능성, 추천 차량을 확인합니다. 예상 도착 후 `탑승 완료` 또는 `아직 대기 중`을 선택할 수 있습니다. |
| [혼잡도 제보](lib/screens/opinion_screen.dart) | 정류장 근처에서 네 단계 중 하나와 선택 사항인 의견을 제출하고, 다른 이용자의 최근 제보를 확인합니다. 홈에서도 원터치 제보를 할 수 있습니다. |
| [저상버스 예약](lib/screens/reservation_screen.dart) | 휠체어 이용 설정을 활성화한 사용자가 평일 9번 버스를 앱에서 예약·취소하고, 탑승 후보가 확인되면 예상 탑승권을 봅니다. 홈에서 가장 가까운 도착편이 9번이면 다른 이용자도 해당 정류장·시각의 휠체어 예약 여부와 건수를 볼 수 있습니다. |
| [프로필·시간표](lib/screens/profile_screen.dart) | 회원가입·로그인, 휴대전화·휠체어 설정 수정, 시간표 등록·조회·수정·삭제를 지원합니다. 서버는 같은 요일의 수업 시간 겹침을 검사합니다. 비밀번호는 [bcryptjs로 해싱](backend/routes/auth.routes.js)하고 [자동 로그인 설정 시 사용자 정보를 기기에 저장](lib/screens/main_screen.dart)합니다. |

## Tech Stack

| 구성 | 사용 기술 |
| --- | --- |
| 모바일 | Flutter, Dart, `http`, `geolocator`, `shared_preferences`, Flutter Localizations 및 한국어·영어 ARB |
| API | Node.js, Express 5, JSON REST API, `mysql2`, `dotenv`, `bcryptjs` |
| 데이터 | MySQL, 경기버스정보시스템(GBIS) 실시간 도착정보, Express 프로세스 내 최신 대기인원 |
| 영상 집계 | Python, Ultralytics YOLOv8n, OpenCV, `requests` |
| 프로토타입 | 종이 프로토타입, Figma |

## System Architecture & Data Flow

```mermaid
flowchart LR
    GPS["기기 GPS"] --> APP["Flutter 앱"]
    APP <-->|"JSON REST API"| API["Node.js · Express"]
    APP --> REC["기기에서 탑승 예측 및 이동 수단 추천"]
    API <-->|"실시간 도착·좌석"| GBIS["GBIS"]
    API <-->|"사용자·시간표·제보·예약"| DB[("MySQL")]
    CAM["정문 웹캠 · YOLOv8n"] -->|"대기인원 POST"| API
    API <-->|"최신 인원·갱신 시각"| MEM["서버 메모리"]
```

앱은 [ApiService](lib/services/api_service.dart)로 도착편·혼잡도·개인 시간표를 받아 홈에서 추천을 계산합니다. [Express](backend/server.js)는 도착 정보의 형식을 통일하고 제보를 집계하며, 저상버스 탑승 시각을 별도 작업으로 처리합니다. 정문 웹캠 집계 API는 연결되어 있으며, 현재 홈의 테스트 설정은 웹캠 계수 대신 고정값을 사용합니다.

| 정류장 | [버스 도착 데이터](backend/routes/bus.routes.js) |
| --- | --- |
| 정문 | 9·1112·5100·7000·M5107번의 GBIS 실시간 도착 정보 |
| 외대 | 9·1112·5100·7000번의 GBIS 실시간 도착 정보와 정문 M5107번 도착 예상 시각에 1분을 더한 값 |
| 전정대 | 9·1112·5100·7000번의 MySQL 평일 고정 시간표에서 노선별 다음 출발편을 선택하고, 별도 GBIS 정류장으로 조회한 M5107번에서 10분을 빼 합칩니다. M5107 조회 실패 시 고정 시간표 결과를 반환합니다. 주말에는 빈 목록을 반환합니다. |

두 도착 API는 `arrivals` 배열에 노선과 남은 분(`arrivalMinute`), 표시 문구를 담아 시간순으로 반환합니다. 실시간 목록에는 제공되는 차량번호·잔여 좌석을 함께 담고, 고정 시간표에는 예정 출발 시각을 담습니다. 보정 후 남은 시간이 음수인 실시간 항목은 제외합니다.

## Core Algorithms

### Waiting Count Estimation

[정문 웹캠 프로그램](cctv_detection/waiting_counter.py)은 YOLOv8n으로 사람을 검출합니다(`conf=0.35`). 검출 박스 하단의 중앙점을 발 위치로 근사하고, 대기구역(ROI)에 들어온 사람만 집계해 화면 가장자리 통행인이 인원에 포함되는 것을 줄입니다. 최근 최대 7개 프레임의 중앙값을 사용해 순간적인 검출 편차를 완화합니다. 값이 바뀌면 즉시, 그대로면 10초마다 `POST /api/waiting-count`로 인원만 전송합니다. [서버](backend/routes/waiting.routes.js)는 최신 인원과 갱신 시각을 메모리에 저장합니다.

[혼잡도 집계](backend/routes/opinion.routes.js)는 정류장별 최근 5분 제보 중 최신 100건까지 읽어 최다 단계로 요약합니다. 동률이면 여유 → 보통 → 약간 혼잡 → 혼잡 순으로 먼저 나오는 단계를 선택합니다. 홈과 제보 탭은 약 30초마다 요약을 조회합니다. 제보 탭의 GPS 반경은 50m이고, 홈과 제보 탭의 5분 쿨다운은 각 화면의 클라이언트 상태로 관리합니다.

[대기인원 보정](lib/screens/route_recommendation.dart)은 혼잡도 지수 `p`에 정보 없음 0, 여유 1, 보통 2, 약간 혼잡 3, 혼잡 4를 부여하는 휴리스틱입니다. `N_app`은 앱이 사용하는 기초 대기인원입니다.

| 조건 | 예측에 적용하는 인원 `N_wait` |
| --- | --- |
| 정문, 제보 정보 없음 | `max(N_app, 0)` |
| 정문, 제보 있음 | `max(N_app, 10 × p + 5)` |
| 외대·전정대, 제보 정보 없음 | 각각 기본값 20명·40명 |
| 외대·전정대, 제보 있음 | 기본값을 대신해 `10 × p + 5` 적용 |

예를 들어 정문 기초값이 20명이고 `약간 혼잡`이면, 탑승 예측은 `max(20, 10 × 3 + 5) = 35명`을 사용합니다. 이때 현재 테스트 모드의 홈 대기인원 표시는 20명입니다.

### Boarding Prediction

[홈의 탑승 예측](lib/screens/home_screen.dart)은 9번에 기본 30명을 적용하고 다른 노선은 제공된 잔여 좌석을 기본값으로 사용합니다. 같은 차량도 교내에서 어느 정류장에 서느냐에 따라 태울 수 있다고 보는 인원이 다릅니다.

| 정류장 | 해당 정류장의 예상 수용 인원 |
| --- | --- |
| 정문 | 기본값 `C`가 양수면 `max(1, floor(0.8 × C))`, 0 이하면 0명 |
| 외대 | 같은 차량의 정문 기본값에서 `min(정문 기초 대기인원, 정문 수용 인원)`을 빼고 0명 미만은 0명으로 처리합니다. 차량번호를 먼저 대조하고, 매칭되지 않으면 정문 도착 목록에 같은 노선이 한 대뿐일 때 그 차량을 사용합니다. 필요한 정보가 부족하면 외대의 잔여 좌석 또는 9번 기본값을 사용합니다. |
| 전정대 | 노선별 잔여 좌석과 관계없이 30명 |

```mermaid
flowchart TD
    START["추정 대기인원과 도착순 후보 목록 준비"] --> NEXT{"다음 후보가 있는가?"}
    NEXT -- "아니요" --> NONE["탑승 가능한 차량을 특정할 수 없음"]
    NEXT -- "예" --> SKIP{"이전 추천 차량이거나 수용 인원이 없거나 0 이하인가?"}
    SKIP -- "예" --> NEXT
    SKIP -- "아니요" --> FIT{"남은 대기인원이 수용 인원 이하인가?"}
    FIT -- "예" --> PICK["이 차량을 첫 예상 탑승편으로 표시"]
    FIT -- "아니요" --> SUB["남은 대기인원에서 수용 인원 차감"]
    SUB --> NEXT
```

예를 들어 대기 35명에 앞선 두 차량의 수용 인원이 24명과 16명이면, 첫 차를 보낸 뒤 남은 11명이 두 번째 차량의 수용 범위에 들어옵니다. 좌석 정보가 없어 수용 인원을 계산할 수 없는 차량은 `판단 불가`로 표시합니다. 미탑승을 선택하면 직전 차량을 차량번호 또는 노선·시각 조합으로 제외해 다시 계산합니다. 재계산 시 정문은 대기인원 추정치를 다시 구하고 외대·전정대는 남은 대기인원 1명으로 탐색합니다.

### Schedule-Aware Bus or Walk Recommendation

앱은 오늘의 시간표에서 현재 시각 이후 가장 가까운 수업과 그 건물을 찾습니다. 출발 정류장·건물 조합이 도보 전용이거나 정의된 버스 경로가 없으면 도보를 안내합니다. 다음 수업 건물을 알 수 없으면 홈은 버스를 기본 안내로 사용합니다. [정류장별 이동 경로와 시간표 연결](lib/screens/home_screen.dart)

- **버스 예상 시간** `T_bus = T_wait + T_route`. `T_wait`는 첫 예상 탑승편까지 남은 시간이고, `T_route`는 정류장·강의 건물 조합별로 정의한 시간입니다. 하차 후 도보 구간이 있는 조합에는 해당 시간도 포함됩니다.
- **도보 예상 시간** `T_walk = ceil(d / 67)`. `d`는 현재 GPS 위치와 건물 좌표 사이의 Haversine 거리(m)입니다. 속도는 분당 67m를 사용합니다.
- **선택 규칙** 버스로 수업 시작 시각까지 도착 가능하면 버스를 우선합니다. 그 조건을 충족하지 않으면 두 수단 중 예상 시간이 더 짧은 쪽을 선택하고, 동률이면 버스를 선택합니다. 계산 가능한 수단이 하나면 그 수단을, 둘 다 없으면 버스를 기본값으로 반환합니다. [추천 로직](lib/screens/route_recommendation.dart)

예를 들어 수업까지 10분이고 정문에서 전자정보대학관까지 버스 경로가 8분, 탑승 대기가 3분, 도보가 9분이면 도보를 추천합니다. 탑승 대기가 1분이고 도보가 8분이라면 버스 이동으로도 수업에 맞출 수 있어 버스를 추천합니다. 추천 함수는 선택한 수단의 시간이 수업까지 남은 시간을 초과하는지도 계산하며, 현재 홈 카드는 추천 수단과 이유를 표시합니다.

### Low-Floor Bus Ticket

[예약 API](backend/routes/reservation.routes.js)는 휠체어 이용 설정과 동일 사용자·정류장·예약 시각의 활성 예약 중복을 확인합니다. 서버는 예약 시각 **60분 전부터 15분 전까지** 해당 정류장에서 마감 시각까지 이용할 수 있는 9번을 찾습니다. 정문·외대는 GBIS, 전정대는 평일 DB 시간표를 사용합니다. 예상 탑승 시각은 DB에 기록하고, 서버 시작 시와 이후 1분마다 탑승 시각이 미확정인 활성 예약을 확인합니다. 탑승권은 앱 내부 탑승 지원 프로토타입입니다. [탑승권 탐색 로직](backend/routes/bus.routes.js)

## User Testing & Results

기말 발표 자료 23쪽에 수록된 5점 척도 평균입니다.

| 평가 항목 | 평균 / 5 |
| --- | ---: |
| 혼잡도 제보 간편성 | 4.57 |
| GPS 기반 줄서기 제한 적절성 | 4.52 |
| 예약 과정 편의성 | 4.29 |
| 탑승 예측 정보 이해도 | 4.24 |
| 시간표 등록·수정 직관성 | 4.24 |
| 시간표 기반 추천 유용성 | 4.00 |
| 추천 기능 직관성 | 3.86 |

가장 유용하다고 고른 기능은 대기인원·줄서기 8건, 혼잡도 제보 5건, 시간표 기반 이동 안내 3건, 추천 이동 수단 3건, 자동 로그인 2건이었습니다. 항목별 응답 합계는 21건이며, 설문 원본이 없어 응답자 수는 확인할 수 없습니다. 수치는 설문에서 보고한 기능 만족도와 선호를 나타냅니다.

추천 기능 직관성이 3.86점으로 가장 낮았습니다. 피드백을 바탕으로 정류장 선택 문구와 추천 이유를 다듬었고, 근거리 건물에 버스를 추천하는 문제는 도보 우선 규칙으로 처리했습니다. 시간표는 중복 등록을 막고 수정할 수 있게 바꿨으며, 프로필 수정과 영어 지원을 추가했습니다. 발표 당시 설문 항목과 현재 테스트 설정의 차이는 [Limitations](#limitations--future-work)에 정리했습니다.

## Code Quality & Validation

[`d768ff9`](https://github.com/dhtmddn04/designthinking/commit/d768ff9)는 Dart·JavaScript·Python 소스 24개를 정리한 리팩터링 커밋입니다. 주요 규칙에 한국어 주석을 보강하고 중복과 미사용 코드를 줄였습니다.

| 변경 | 확인한 사례 |
| --- | --- |
| 정류장·시간 처리 공통화 | 앱의 [정류장 이름·좌표](lib/utils/campus_stations.dart)와 [시간표 파싱](lib/utils/campus_time.dart), 서버의 [요일·시각 변환](backend/utils/local-time.js)을 공통 함수로 사용합니다. |
| API 호출·응답 처리 공통화 | [버스 라우터](backend/routes/bus.routes.js)는 실시간 응답 정규화 로직을 재사용합니다. [제보 라우터](backend/routes/opinion.routes.js)는 단건·전체 요약에서 집계 함수를 공유하고, [인증 라우터](backend/routes/auth.routes.js)는 로그인·프로필 조회용 사용자 응답 객체를 공통 함수로 생성합니다. |
| 전송·입력 검증 공통화 | [ApiService](lib/services/api_service.dart)는 예약 취소·시간표 삭제의 JSON 요청 처리를 공유하고, [시간표 라우터](backend/routes/schedule.routes.js)는 등록·수정에서 공통 입력 검증을 사용합니다. |

이전 독립 검수에서 리팩터링 전후 **백엔드 모의 비교 309/309건 일치**, 비교 범위 내 신규 회귀 결함 미발견, 종합 **`CONDITIONAL PASS`**가 보고되었습니다. 검수 원본은 제공되지 않았으며 Flutter SDK 부재로 일부 검증은 당시 재현되지 않았습니다. `309/309`는 해당 모의 비교 범위의 응답 일치 건수입니다. 저장소의 [`widget_test.dart`](test/widget_test.dart)는 Flutter 기본 카운터 템플릿이라 KHU BUS의 추천·예약 기능 검증 범위에서 제외합니다.

## Project Structure

| 경로 | 역할 |
| --- | --- |
| [`lib/screens/`](lib/screens/) | 홈, 탑승 예측, 예약, 혼잡도 제보, 프로필·시간표, 버스·도보 추천 |
| [`lib/services/`](lib/services/) · [`lib/utils/`](lib/utils/) | 앱 API 클라이언트, 언어 설정, 공통 정류장·시간 처리 |
| [`lib/widgets/`](lib/widgets/) · [`lib/l10n/`](lib/l10n/) | UI 구성 요소, 한국어·영어 리소스와 생성 코드 |
| [`backend/`](backend/) · [`backend/routes/`](backend/routes/) · [`backend/utils/`](backend/utils/) | Express 서버, MySQL 연결, API 라우터, 서버 시간 처리 |
| [`cctv_detection/`](cctv_detection/) | 정문 웹캠의 대기구역 인원 탐지 및 전송 |
| [`assets/`](assets/) · [`test/`](test/) | 앱 아이콘, Flutter 템플릿 테스트 |

## Getting Started

### Prerequisites

- Flutter 3.44.0 이상과 호환되는 Dart 3.12.0 이상 4.0.0 미만을 사용합니다. [Flutter 설정](pubspec.yaml) · [잠금 파일](pubspec.lock)
- 백엔드는 Node.js 18 이상이 필요합니다. 내장 `fetch`를 사용하고 Express 5 및 잠금 파일의 버전 범위를 따라야 하므로 Node.js 22 이상을 권장합니다. [백엔드 잠금 파일](backend/package-lock.json)
- MySQL과 경기버스 도착정보 조회용 GBIS API 키가 필요합니다. 웹캠 집계에는 OpenCV와 Ultralytics가 지원하는 Python 환경과 웹캠이 필요합니다. 저장소에 Python 버전·의존성 잠금 파일은 없습니다.
- 운행 시간표와 예약 판단에 로컬 시각을 사용하므로 서버와 테스트 기기의 시간대를 한국 시간으로 맞춥니다. [서버 시간 처리](backend/utils/local-time.js) · [앱의 다음 수업 계산](lib/screens/home_screen.dart)

```sh
git clone --branch refactor/final-cleanup https://github.com/dhtmddn04/designthinking.git
cd designthinking
```

### Backend

기존 프로젝트 MySQL 스키마를 준비합니다. 소스는 `users`, `user_schedules`, `reservations`, `app_meta`, `crowd_reports`, `bus_timetables` 테이블을 참조하며, 전정대 고정 출발편에는 `bus_timetables`의 평일 데이터가 필요합니다. 저장소에 DDL·마이그레이션·시드가 없어 기능 전체를 실행하려면 팀의 스키마와 시간표 데이터가 별도로 필요합니다.

`backend/.env` 파일을 만들어 아래 값을 채웁니다. 해당 파일은 [Git 추적에서 제외](.gitignore)되어 있습니다. [DB 연결 설정](backend/db.js) · [GBIS 연동](backend/routes/bus.routes.js)

```dotenv
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=your_db_user
DB_PASSWORD=your_db_password
DB_NAME=your_db_name
GBIS_API_KEY=your_gbis_api_key
```

```sh
cd backend
npm ci
npm start
```

다른 터미널에서 Express 응답과 MySQL 연결을 확인합니다. 첫 요청은 `status: ok`, 둘째 요청은 DB에 연결되면 `status: ok`와 `result: 2`를 반환합니다. [서버 상태 엔드포인트](backend/server.js)

```sh
curl http://localhost:3000/api/health
curl http://localhost:3000/api/db-test
```

### Flutter App

실행할 환경에 맞춰 [ApiService의 `baseUrl`](lib/services/api_service.dart)을 로컬 테스트용으로 설정합니다. 기본 주소는 소스의 상수입니다.

| 환경 | API 주소와 연결 |
| --- | --- |
| Android Emulator | `http://10.0.2.2:3000/api`로 개발 PC의 서버에 접근합니다. [Android Emulator 네트워크 문서](https://developer.android.com/studio/run/emulator-networking-address) |
| 실제 휴대전화 | 개발 PC와 같은 네트워크에서 `http://<개발-PC의-LAN-IP>:3000/api`를 사용하고 방화벽에서 해당 연결을 허용합니다. iOS에서 HTTP 연결이 제한되면 장치에서 접근 가능한 HTTPS 주소를 사용합니다. |

저장소 루트에서 실행합니다. 홈의 도보 시간과 제보 탭의 거리 확인을 사용하려면 위치 서비스를 켜고 앱의 사용 중 위치 권한을 허용합니다. 에뮬레이터에서는 캠퍼스 근처 위치를 설정해 제보 탭 동작을 확인할 수 있습니다.

```sh
flutter pub get
flutter devices
flutter run
```

### Webcam Counter

[스크립트의 `SERVER_URL`](cctv_detection/waiting_counter.py)을 `http://localhost:3000/api/waiting-count`로 설정합니다. 다른 PC에서 웹캠을 실행하면 해당 PC에서 접근 가능한 서버 주소를 사용합니다. `yolov8n.pt`가 없으면 Ultralytics의 초기 가중치 다운로드를 위한 인터넷 연결이 필요합니다.

```sh
cd cctv_detection
python -m pip install ultralytics opencv-python requests
python waiting_counter.py
```

웹캠 화면에서 `q`를 누르면 종료됩니다. 집계 수신은 `GET /api/waiting-count`에 `station=정문`을 전달해 확인할 수 있습니다. 홈에서도 실측값을 사용하려면 자신의 테스트 사본에서 [`useTestMainGateWaitingCount`](lib/screens/home_screen.dart)를 `false`로 설정해야 합니다.

## Team & Contributions

역할은 기말 발표 자료 27쪽의 팀원별 정리를 기준으로 작성했습니다. 문제 조사, 아이디어 도출, 프로토타입과 사용자 테스트는 팀이 함께 진행했습니다.

| 팀원 | 주요 기여 |
| --- | --- |
| 이채원 | 팀 일정·역할 조율, 사용자 조사·인터뷰와 문제 정의, 홈·프로필 Figma 디자인, 로그인·시간표·탑승 예측 화면, 원터치 제보, 정문 웹캠 집계 API 및 앱 연동, 앱 아이콘, 사용자 피드백 반영과 발표 자료 정리 |
| 오승우 | 저상버스 이용 페르소나와 예약 화면 설계, Flutter 초기 환경·하단 내비게이션, Node.js·Express 서버와 MySQL·GBIS 연동, 예약 API·중복 제한과 9번 탑승권, ngrok 테스트 환경, 한국어·영어 지원과 사용자 테스트 |
| 윤준영 | 페르소나와 실시간 혼잡도 제보 설계, 제보 화면, GPS 50m 접근 판단, 도보 시간 산정과 버스·도보 추천 로직, 추천·제보 UI 정리, 사용자 테스트 아이디어와 시연 영상 제작 |

## Limitations & Future Work

| 현재 범위 | 후속 과제 |
| --- | --- |
| 정문 웹캠은 단일 대기구역 프로토타입입니다. 현재 홈 표시에는 20명 고정값을 쓰고, 탑승 예측은 그 값에 혼잡도 하한을 적용합니다. 외대 매칭에도 정문 기초값 20명을 사용합니다. 서버는 가장 최근 계수만 메모리에 보관합니다. | 카메라별 집계 범위와 측정 시각을 관리하고, 실제 대기·탑승 기록으로 정류장별 수용 인원과 혼잡도 기준을 보정합니다. |
| 현재 홈의 근접 검사는 항상 `true`를 반환해 줄서기와 원터치 제보 팝업에 거리 제한이 적용되지 않습니다. 50m 제한은 전용 혼잡도 제보 탭에서 동작하고, 거리와 쿨다운은 클라이언트에서 처리합니다. | 홈의 근접 판정을 복원하고 제보 정책을 서버와 일관되게 적용합니다. |
| 도보는 좌표 간 거리와 고정 속도, 버스 경로는 사전 정의 시간을 사용합니다. | 실제 보행로, 경사와 이동 접근성을 반영하고 예상 소요 시간을 현장 기록과 비교합니다. |
| 저상버스 탑승권은 앱 내부 예상 안내입니다. 운송사·기사 시스템과 연결하려면 별도 연동이 필요합니다. | 운송사와 탑승 지원 절차를 검증하고 운영 시스템 연동을 검토합니다. |
| API 주소는 소스 상수이며 서버 인증·인가, 저장 데이터 관리, 일부 한국어 고정 문구와 DB 초기화 자료에 개선 여지가 있습니다. | 환경별 주소 관리, 서버 검증, 현지화 및 스키마·시드 제공을 정비합니다. |

## Project Resources

- [앱 시연 영상 · Google Drive](https://drive.google.com/file/d/1i85eIuZN76Pu98GmppR7DOny7-ZIg2Kk/view)
- [소스 저장소](https://github.com/dhtmddn04/designthinking) · [구현 기준 커밋](https://github.com/dhtmddn04/designthinking/commit/d768ff9)
- 조사·설문·팀 역할 출처는 IDLE 기말 발표 자료 4~6쪽, 23~25쪽, 27쪽입니다.

<!-- 공개용 발표 자료 링크와 앱 화면 원본을 확보하면 여기에 추가합니다. -->
