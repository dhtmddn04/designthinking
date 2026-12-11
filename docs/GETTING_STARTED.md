# 설치 및 실행

[KHU BUS README](../README.md)

## 준비 사항

- Flutter 3.44.0 이상과 호환되는 Dart 3.12.0 이상 4.0.0 미만을 사용합니다. [Flutter 설정](../pubspec.yaml) · [잠금 파일](../pubspec.lock)
- 백엔드는 Node.js 18 이상이 필요합니다. 내장 `fetch`를 사용하며 Express 5 및 잠금 파일의 버전 범위를 고려해 Node.js 22 이상을 권장합니다. [백엔드 잠금 파일](../backend/package-lock.json)
- MySQL과 경기버스 도착정보 조회용 GBIS API 키가 필요합니다. 웹캠 집계에는 OpenCV와 Ultralytics가 지원하는 Python 환경과 웹캠이 필요합니다. 저장소에는 Python 버전·의존성 잠금 파일이 없습니다.
- 앱과 서버는 운행 시간표와 예약 판단에 로컬 시각을 사용하므로 서버와 테스트 기기의 시간대를 한국 시간으로 맞춥니다. [서버 시간 처리](../backend/utils/local-time.js) · [앱의 다음 수업 계산](../lib/screens/home_screen.dart)

```sh
git clone --branch refactor/final-cleanup https://github.com/dhtmddn04/designthinking.git
cd designthinking
```

## MySQL과 Express

기존 프로젝트 MySQL 스키마를 준비합니다. 소스는 `users`, `user_schedules`, `reservations`, `app_meta`, `crowd_reports`, `bus_timetables` 테이블을 참조합니다. 전정대 고정 출발편에는 `bus_timetables`의 평일 데이터가 필요합니다. 저장소에 DDL·마이그레이션·시드가 없어 기능 전체를 실행하려면 팀의 스키마와 시간표 데이터가 별도로 필요합니다.

`backend/.env` 파일을 만들어 아래 값을 채웁니다. 이 파일은 Git 추적에서 제외됩니다. [Git 설정](../.gitignore) · [DB 연결 설정](../backend/db.js) · [GBIS 연동](../backend/routes/bus.routes.js)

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

다른 터미널에서 Express 응답과 MySQL 연결을 확인합니다. 첫 요청은 `status: ok`, 둘째 요청은 DB 연결이 정상일 때 `status: ok`와 `result: 2`를 반환합니다. [서버 상태 엔드포인트](../backend/server.js)

```sh
curl http://localhost:3000/api/health
curl http://localhost:3000/api/db-test
```

## Flutter 앱

실행 환경에 맞춰 `ApiService`의 소스 상수 `baseUrl`을 로컬 테스트용으로 설정합니다. [API 클라이언트](../lib/services/api_service.dart)

- **Android Emulator** · `http://10.0.2.2:3000/api`로 개발 PC의 서버에 접근합니다. [Android Emulator 네트워크 문서](https://developer.android.com/studio/run/emulator-networking-address)
- **실제 휴대전화** · 개발 PC와 같은 네트워크에서 `http://<개발-PC의-LAN-IP>:3000/api`를 사용하고 방화벽에서 해당 연결을 허용합니다. iOS에서 HTTP 연결이 제한되면 기기에서 접근 가능한 HTTPS 주소를 사용합니다.

저장소 루트에서 실행합니다.

```sh
flutter pub get
flutter devices
flutter run
```

홈 도보 시간과 제보 탭 거리 확인을 사용하려면 위치 서비스를 켜고 앱의 사용 중 위치 권한을 허용합니다. 에뮬레이터에서는 위치를 캠퍼스 근처로 설정해 제보 탭을 확인할 수 있습니다.

## 웹캠 집계

스크립트의 `SERVER_URL`을 `http://localhost:3000/api/waiting-count`로 설정합니다. 다른 PC에서 웹캠을 실행하면 해당 PC에서 접근할 수 있는 서버 주소를 사용합니다. `yolov8n.pt`가 없으면 Ultralytics가 초기 가중치를 받기 위해 인터넷 연결이 필요합니다. [웹캠 스크립트](../cctv_detection/waiting_counter.py)

저장소 루트에서 실행합니다.

```sh
cd cctv_detection
python -m pip install ultralytics opencv-python requests
python waiting_counter.py
```

웹캠 화면에서 `q`를 누르면 종료됩니다. 집계 수신은 `GET /api/waiting-count`에 `station=정문`을 전달해 확인할 수 있습니다. 홈에서 실측값을 사용하려면 자신의 테스트 사본에서 `useTestMainGateWaitingCount`를 `false`로 설정합니다. [홈 집계 설정](../lib/screens/home_screen.dart)
