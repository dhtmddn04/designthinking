<p align="center">
  <img src="assets/icon/app_icon.png" alt="KHU BUS 앱 아이콘" width="92">
</p>

<h1 align="center">KHU BUS</h1>

<p align="center">
  <strong>기다릴까, 걸어갈까?</strong><br>
  <sub>교내 이동 불확실성을 줄이는 버스·도보 추천 서비스</sub>
</p>

<p align="center">
  <img src="docs/images/tech-stack.svg" alt="기술 스택: Flutter, Dart, Node.js, MySQL, YOLOv8n" width="406">
</p>

<p align="center">2026.03.13 — 2026.06.20 · Team IDLE</p>

<p align="center">
  <a href="https://drive.google.com/file/d/1i85eIuZN76Pu98GmppR7DOny7-ZIg2Kk/view"><img src="docs/images/icons/play.svg" alt="" width="18" height="18"> <strong>앱 시연 영상 보기</strong></a><br>
  <a href="https://drive.google.com/file/d/1Q1vR57dkp_oRNDyw_xjXBDmCABXSkCAF/view?usp=sharing">발표 PPT 보기</a>
</p>

## Overview

KHU BUS는 경희대학교 국제캠퍼스에서 다음 수업까지 15분 안에 이동하는 학생을 돕습니다. 버스 도착 정보와 정류장 대기인원으로 **내가 탈 수 있을 것으로 예상되는 첫 버스**를 찾고, GPS와 개인 시간표를 바탕으로 버스를 기다릴지 지금 걸어갈지 안내합니다.

<p align="center">
  <img src="docs/images/overview.svg" alt="지원 정류장 3곳, 지원 버스 노선 5개, 지원 목적지 건물 8곳" width="660">
</p>

## Preview

[앱 시연 영상](https://drive.google.com/file/d/1i85eIuZN76Pu98GmppR7DOny7-ZIg2Kk/view)에서 이동 추천, 탑승 예측, 저상버스 예약, 혼잡도 제보 화면을 확인할 수 있습니다.

화면 코드 · [이동&nbsp;추천](lib/screens/home_screen.dart) · [탑승&nbsp;예측](lib/screens/boarding_prediction_screen.dart) · [저상버스&nbsp;예약](lib/screens/reservation_screen.dart) · [혼잡도&nbsp;제보](lib/screens/opinion_screen.dart)

<p align="center">
  <img src="docs/images/이동추천.png" alt="이동 추천 화면. 전정대에서 버스 탑승을 추천하고 5100번 도착 정보와 도보 선택지를 보여줍니다." width="160">
  <img src="docs/images/탑승예측.png" alt="탑승 예측 화면. 1112번 예상 탑승편과 도착 예정 시각, 탑승 상태 선택 버튼을 보여줍니다." width="160">
  <img src="docs/images/저상버스예약.png" alt="저상버스 예약 화면. 출발 정류장 선택과 시간대별 예약 및 탑승권 버튼을 보여줍니다." width="160">
  <img src="docs/images/혼잡도제보.png" alt="혼잡도 제보 화면. 전정대 정류장의 혼잡도를 제보하고 최근 제보 집계를 확인할 수 있습니다." width="160">
  <img src="docs/images/이동추천.png" alt="이동 추천 화면. 전정대에서 버스 탑승을 추천하고 5100번 도착 정보와 도보 선택지를 보여줍니다." width="160">
</p>

## Key Features

<table role="presentation">
  <tbody>
    <tr>
      <td align="center" valign="middle" width="72"><img src="docs/images/icons/route.svg" alt="" width="44" height="44"></td>
      <td><strong>개인 맞춤형 이동 추천</strong><br>GPS와 개인 시간표로 버스 대기·이동 시간과 도보 시간을 비교해 이동 수단을 추천합니다.</td>
    </tr>
    <tr>
      <td align="center" valign="middle" width="72"><img src="docs/images/icons/bus.svg" alt="" width="44" height="44"></td>
      <td><strong>탑승 가능편 예측</strong><br>정류장별 대기인원과 차량별 예상 수용 인원으로 첫 탑승편을 예측합니다.</td>
    </tr>
    <tr>
      <td align="center" valign="middle" width="72"><img src="docs/images/icons/detection.svg" alt="" width="44" height="44"></td>
      <td><strong>AI 기반 대기인원 측정</strong><br>YOLOv8n으로 정문 웹캠 영상에서 사람을 검출하고 대기구역 안의 인원만 집계합니다.</td>
    </tr>
    <tr>
      <td align="center" valign="middle" width="72"><img src="docs/images/icons/accessibility.svg" alt="" width="44" height="44"></td>
      <td><strong>교통약자 이동 지원</strong><br>휠체어 사용자는 평일 9번 저상버스를 예약하고 앱에서 예상 탑승권을 확인할 수 있습니다.</td>
    </tr>
  </tbody>
</table>

[탑승 예측과 버스·도보 추천의 계산 방식](docs/ALGORITHMS.md)

## System Architecture

<p align="center">
  <img src="docs/images/architecture.svg" alt="Flutter 앱과 Express는 REST API로 통신하고, Express는 MySQL과 GBIS에서 데이터를 조회합니다. Python 웹캠 집계 모듈은 Express에 대기인원을 전송합니다." width="660">
</p>

**Flutter 앱**이 탑승편과 이동 수단을 계산합니다. **Express**는 GBIS 도착 정보를 앱에 제공하고, MySQL에서 사용자·시간표·제보·예약 데이터를 조회하고 저장합니다.

정문 웹캠에서 Express로 인원을 보내는 경로는 구현되어 있습니다. **현재 앱은 정문 기초 대기인원으로 테스트값 20명을 사용합니다.** [정류장별 데이터 흐름](docs/ARCHITECTURE.md#정류장별-도착-데이터)

## Team IDLE

### 팀원별 기여도

#### 이채원 · 팀 리드, 홈·탑승 예측

- 회의 소집, 역할 분담과 일정 관리를 맡았습니다. 교내 버스 이용 문제를 조사하고 최종 문제 정의와 페르소나 1·2를 정리했습니다. 아이디어 도출과 저충실도 프로토타입 제작에 참여했고, Figma 홈·프로필 화면과 앱 아이콘을 디자인했습니다. 전체 화면 흐름에 피드백을 주고 수정 방향을 정리했습니다.
- 홈, 프로필, 회원가입·로그인, 시간표, 내 탑승 예상 화면을 구현했습니다. 자동 로그인, GPS 기반 제보 가능 여부 표시와 원터치 혼잡도 제보 바텀시트, 탑승 완료·아직 대기 중 처리를 구현했습니다.
- CCTV 대기인원 연동 API를 구현하고 탑승 예측 화면에 대기인원·버스 도착·좌석 데이터를 연결했습니다. 시간표 등록·수정·삭제와 프로필 수정 API를 연결하고 시간표에 겹치는 시간대를 입력하지 못하도록 했습니다.
- 한국어·영어 테스트 설문을 만들고 결과를 정리해 수정 방향을 결정하고 앱에 피드백을 반영했습니다. 중간·기말 발표 자료와 대본을 제작하고 발표했으며, 중간 발표 피드백 정리와 기말 시연 영상 시나리오 작성에도 참여했습니다.

#### 오승우 · 저상버스 예약, 서버·데이터 연동

- 혼자 다니는 대학생의 문제를 조사하고 페르소나 4를 제작했습니다. 아이디어 도출과 저충실도 프로토타입 제작에 참여했고, Figma에서 예약·찜 화면과 흐름을 설계했습니다. Flutter 프로젝트를 GitHub에 처음 올리고 협업 규칙을 작성했습니다.
- 하단 내비게이션과 화면 상태 유지, 예약 화면 UI와 기능, 9번 저상버스 탑승권, 한국어·영어 지원을 구현했습니다.
- Node.js 서버와 MySQL을 연동하고 예약 생성·조회·삭제 API와 중복 예약 방지, 주말 예약 제한, 예약 가능 시간 검증을 구현했습니다. 경기버스정보시스템 API를 연결해 정류장별 버스 도착 예정 시각, 남은 정류장 수, 좌석 정보 등을 수집했습니다.
- ngrok 기반 외부 테스트 환경을 구성하고 테스트 설문 문항을 작성했습니다. 피드백 반영 방향을 제안하고 영어 버전을 추가했으며, 중간 발표 자료와 대본을 제작하고 발표했습니다.

#### 윤준영 · 이동 추천, 혼잡도 제보

- 공감하기 단계의 문제 3을 조사하고 페르소나 3(김민수)을 정의했습니다. 아이디어 도출과 저충실도 프로토타입에 실시간 제보 아이디어를 보탰으며, Figma에서 실시간 혼잡도 제보 화면을 담당했습니다.
- 실시간 제보 화면과 정류장 50m 이내에서 제보를 활성화하는 GPS 기능을 구현했습니다. 수업까지 남은 시간, 실시간 제보·혼잡도, 버스 도착 정보와 도보 소요 시간을 반영한 버스·도보 추천 로직을 구성하고, 도보 이동 시간 계산과 UI 글꼴을 정리했습니다.
- 테스트 설문 아이디어를 제안하고 앱 데모 영상을 제작했습니다. 중간 발표에서 기능 동작 구조, 코멘트와 향후 계획을 다뤘으며, 발표 자료·대본 제작과 발표에 참여했습니다. 기말 시연 영상 시나리오와 대본 작성, 발표에도 참여했습니다.

[설계 과정과 팀원별 기여 요약](docs/DESIGN_PROCESS.md#team-contributions)

## Technical Documentation

<p>
  <img src="docs/images/icons/document.svg" alt="" width="18" height="18">
  <a href="docs/DESIGN_PROCESS.md"><strong>Design Process &amp; User Research</strong></a><br>
  현장 관찰과 인터뷰, 설계 과정, 사용자 설문 결과
</p>

<p>
  <img src="docs/images/icons/document.svg" alt="" width="18" height="18">
  <a href="docs/ARCHITECTURE.md"><strong>System Architecture</strong></a><br>
  앱과 서버의 역할, 정류장별 도착 데이터와 저장소 구조
</p>

<p>
  <img src="docs/images/icons/document.svg" alt="" width="18" height="18">
  <a href="docs/ALGORITHMS.md"><strong>Core Algorithms</strong></a><br>
  대기인원 보정, 탑승편 및 이동 수단 추천, 저상버스 탑승권 처리
</p>

<p>
  <img src="docs/images/icons/document.svg" alt="" width="18" height="18">
  <a href="docs/GETTING_STARTED.md"><strong>Installation Guide</strong></a><br>
  MySQL과 Express, Flutter 앱, 웹캠 집계 모듈 실행
</p>

<p>
  <img src="docs/images/icons/document.svg" alt="" width="18" height="18">
  <a href="docs/VALIDATION.md"><strong>Limitations &amp; Improvements</strong></a><br>
  대기인원 테스트값, GPS 제한, 저상버스 운영 연동 등 현재 한계와 후속 과제
</p>
