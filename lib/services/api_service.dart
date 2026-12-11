import 'dart:convert';

import 'package:http/http.dart' as http;

/// Flutter 화면에서 사용하는 백엔드 HTTP 요청과 JSON 응답 처리를 모은다.
class ApiService {
  // Android Emulator에서 PC의 localhost로 접근할 때는 10.0.2.2 사용
  //static const String baseUrl = 'http://10.0.2.2:3000/api';
  static const String baseUrl =
      'https://pushup-purr-overfull.ngrok-free.dev/api';

  static Future<Map<String, dynamic>> signup({
    required String username,
    required String password,
    required String phone,
    required bool needsWheelchair,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'phone': phone,
        'needsWheelchair': needsWheelchair,
      }),
    );

    // 회원가입 화면에서는 중복 아이디 응답을 HTTP 상태 코드로 구분한다.
    final Map<String, dynamic> data = jsonDecode(response.body);

    return {...data, 'statusCode': response.statusCode};
  }

  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateProfile({
    required int userId,
    required String phone,
    required bool needsWheelchair,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/profile/$userId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone, 'needsWheelchair': needsWheelchair}),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createReservation({
    required int userId,
    required String stopName,
    required String busNumber,
    required String reservedTime,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reservations'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'stopName': stopName,
        'busNumber': busNumber,
        'reservedTime': reservedTime,
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> cancelReservation({
    required int userId,
    required String stopName,
    required String reservedTime,
  }) async {
    return _deleteWithJsonBody(Uri.parse('$baseUrl/reservations'), {
      'userId': userId,
      'stopName': stopName,
      'reservedTime': reservedTime,
    });
  }

  static Future<Map<String, dynamic>> getUserReservations({
    required int userId,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/reservations/user/$userId'),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getAllReservations() async {
    final response = await http.get(Uri.parse('$baseUrl/reservations'));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> submitOpinion({
    required int userId,
    required String stopName,
    required String congestionLevel,
    String? comment,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/opinions'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'stopName': stopName,
        'congestionLevel': congestionLevel,
        'comment': comment,
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getOpinionSummaries() async {
    final response = await http.get(Uri.parse('$baseUrl/opinions/summary/all'));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getSchedules({
    required int userId,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/schedules/user/$userId'),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addSchedule({
    required int userId,
    required String dayOfWeek,
    required String startTime,
    required String endTime,
    required String buildingName,
    required String roomNumber,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/schedules'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'buildingName': buildingName,
        'roomNumber': roomNumber,
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateSchedule({
    required int userId,
    required int scheduleId,
    required String dayOfWeek,
    required String startTime,
    required String endTime,
    required String buildingName,
    required String roomNumber,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/schedules/$scheduleId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'buildingName': buildingName,
        'roomNumber': roomNumber,
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteSchedule({
    required int userId,
    required int scheduleId,
  }) async {
    return _deleteWithJsonBody(Uri.parse('$baseUrl/schedules/$scheduleId'), {
      'userId': userId,
    });
  }

  // 예약 취소와 시간표 삭제 API는 DELETE 본문으로 식별 정보를 받는다.
  static Future<Map<String, dynamic>> _deleteWithJsonBody(
    Uri uri,
    Map<String, dynamic> body,
  ) async {
    final request = http.Request('DELETE', uri);
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode(body);

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body);
  }

  /// 전정대 고정 시간표 조회. 백엔드에서 dayOfWeek와 time을 지정해 평일을 재현할 수 있다.
  static Future<Map<String, dynamic>> getNextBusTimetable({
    required String stationName,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/bus/timetable/next',
    ).replace(queryParameters: {'stationName': stationName});

    final response = await http.get(uri);

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getRealtimeNextBus({
    required String stationName,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/bus/realtime/next',
    ).replace(queryParameters: {'stationName': stationName});

    final response = await http.get(uri);

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getBoardingRecommendation({
    required int userId,
    required String stationName,
    required String reservedTime,
  }) async {
    final uri = Uri.parse('$baseUrl/bus/boarding-recommendation').replace(
      queryParameters: {
        'userId': userId.toString(),
        'stationName': stationName,
        'reservedTime': reservedTime,
      },
    );

    final response = await http.get(uri);

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getBoardingStatus({
    required String stationName,
    required String busNumber,
    required String boardingTime,
  }) async {
    final uri = Uri.parse('$baseUrl/reservations/boarding-status').replace(
      queryParameters: {
        'stationName': stationName,
        'busNumber': busNumber,
        'boardingTime': boardingTime,
      },
    );

    final response = await http.get(uri);

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getWaitingCount({
    required String stationName,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/waiting-count',
    ).replace(queryParameters: {'station': stationName});

    final response = await http.get(uri);

    return jsonDecode(response.body);
  }
}
