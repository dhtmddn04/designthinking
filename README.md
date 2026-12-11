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
  <a href="https://drive.google.com/file/d/1i85eIuZN76Pu98GmppR7DOny7-ZIg2Kk/view"><img src="docs/images/icons/play.svg" alt="" width="18" height="18"> <strong>앱 시연 영상 보기</strong></a>
</p>

## Overview

KHU BUS는 경희대학교 국제캠퍼스에서 다음 수업까지 15분 안에 이동하는 학생을 돕습니다. 버스 도착 정보와 정류장 대기인원으로 **내가 탈 수 있을 것으로 예상되는 첫 버스**를 찾고, GPS와 개인 시간표를 바탕으로 버스를 기다릴지 지금 걸어갈지 안내합니다.

<p align="center">
  <img src="docs/images/overview.svg" alt="지원 정류장 3곳, 지원 버스 노선 5개, 지원 목적지 건물 8곳" width="660">
</p>

## Preview

[앱 시연 영상](https://drive.google.com/file/d/1i85eIuZN76Pu98GmppR7DOny7-ZIg2Kk/view)에서 이동 추천, 탑승 예측, 저상버스 예약, 혼잡도 제보 화면을 확인할 수 있습니다.

화면 코드 · [이동&nbsp;추천](lib/screens/home_screen.dart) · [탑승&nbsp;예측](lib/screens/boarding_prediction_screen.dart) · [저상버스&nbsp;예약](lib/screens/reservation_screen.dart) · [혼잡도&nbsp;제보](lib/screens/opinion_screen.dart)

<!--
아래 네 경로에 실제 앱 캡처를 추가한 뒤 이 주석에서 <table>부터 </table>까지 꺼내면 4열 미리보기가 표시됩니다.
<table>
  <thead>
    <tr>
      <th scope="col">이동 추천</th>
      <th scope="col">탑승 예측</th>
      <th scope="col">저상버스 예약</th>
      <th scope="col">혼잡도 제보</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center" width="25%"><img src="docs/images/screenshots/home.png" alt="이동 추천 화면" width="160"></td>
      <td align="center" width="25%"><img src="docs/images/screenshots/boarding-prediction.png" alt="탑승 예측 화면" width="160"></td>
      <td align="center" width="25%"><img src="docs/images/screenshots/reservation.png" alt="저상버스 예약 화면" width="160"></td>
      <td align="center" width="25%"><img src="docs/images/screenshots/congestion-report.png" alt="혼잡도 제보 화면" width="160"></td>
    </tr>
  </tbody>
</table>
-->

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

<h2>Team IDLE</h2>

<p>경희대학교 디자인적 사고</p>

<!-- 실제 사진을 추가하면 해당 팀원 img의 src를 docs/images/team/chaewon.png, docs/images/team/seungwoo.png, docs/images/team/junyoung.png 중 대응 경로로 바꿉니다. 정사각형 이미지를 사용하고 alt에 팀원 이름을 넣습니다. -->
<table width="100%">
  <tr>
    <td width="33.33%" align="center" valign="top">
      <img src="docs/images/icons/user-blue.svg" width="72" alt="이채원 프로필 아이콘" />
      <h3>이채원</h3>
      <p><strong>Team Lead / Develop&shy;ment</strong></p>
      <p>
        사용자 조사<br>
        홈·탑승예측<br>
        웹캠 연동
      </p>
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="docs/images/icons/user-blue.svg" width="72" alt="오승우 프로필 아이콘" />
      <h3>오승우</h3>
      <p><strong>Backend / Develop&shy;ment</strong></p>
      <p>
        API·DB 연동<br>
        저상버스 예약<br>
        탑승권
      </p>
    </td>
    <td width="33.33%" align="center" valign="top">
      <img src="docs/images/icons/user-blue.svg" width="72" alt="윤준영 프로필 아이콘" />
      <h3>윤준영</h3>
      <p><strong>Algo&shy;rithm / Develop&shy;ment</strong></p>
      <p>
        이동 추천<br>
        혼잡도 제보<br>
        시연 영상
      </p>
    </td>
  </tr>
</table>

<p>
  <a href="docs/DESIGN_PROCESS.md#team-contributions">팀원별 세부 기여</a>
</p>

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
