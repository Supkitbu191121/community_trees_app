import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

class BuTreeApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://buapi.gamification.in.th',
  );

  static const String teamId = String.fromEnvironment(
    'TEAM_ID',
    defaultValue: 'team-2569-0006',
  );

  Map<String, String> get _headers => {
        'X-Team-ID': teamId.trim(),
        'Content-Type': 'application/json',
      };

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final scenario = response.headers['x-scenario'];
    final requestId = response.headers['x-request-id'];

    if (response.statusCode == 401) {
      throw ApiException(
        'ไม่มีสิทธิ์เข้าถึง (HTTP 401)',
        scenario: scenario,
        requestId: requestId,
      );
    }
    if (response.statusCode == 403) {
      throw ApiException(
        'ตรวจสอบ Team ID ($teamId) และยืนยันอีเมลสมาชิกในกลุ่ม (HTTP 403)',
        scenario: scenario,
        requestId: requestId,
      );
    }
    if (response.statusCode == 429) {
      throw ApiException(
        'ส่งคำขอถี่เกินกำหนด กรุณารอสักครู่แล้วลองใหม่ (HTTP 429)',
        scenario: scenario,
        requestId: requestId,
      );
    }
    if (response.statusCode >= 500) {
      throw ApiException(
        'เซิร์ฟเวอร์ขัดข้องชั่วคราว (HTTP ${response.statusCode})',
        scenario: scenario,
        requestId: requestId,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        'คำขอไม่สำเร็จ (HTTP ${response.statusCode})',
        scenario: scenario,
        requestId: requestId,
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('รูปแบบ JSON จาก API ไม่ถูกต้อง');
    }
    return decoded;
  }

  // ชุดข้อมูลที่ 1: รายการต้นไม้ชุมชน
  Future<List<TreeItem>> fetchTrees({String search = ''}) async {
    final query = <String, String>{'page': '1', 'limit': '50'};
    if (search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    final uri = Uri.parse('$baseUrl/api/v1/trees/trees')
        .replace(queryParameters: query);

    final response = await http
        .get(uri, headers: {'X-Team-ID': teamId.trim()})
        .timeout(const Duration(seconds: 40));

    final body = _decodeResponse(response);
    final data = body['data'];
    if (data is! List) {
      throw const FormatException('ไม่พบรายการ data ในข้อมูลต้นไม้');
    }
    return data.map((e) {
      if (e is! Map<String, dynamic>) {
        throw const FormatException('ข้อมูลต้นไม้แต่ละรายการผิดรูปแบบ');
      }
      return TreeItem.fromJson(e);
    }).toList();
  }

  // ชุดข้อมูลที่ 2: รายการสายพันธุ์ไม้
  Future<List<SpeciesItem>> fetchSpecies() async {
    final uri = Uri.parse('$baseUrl/api/v1/trees/species?page=1&limit=50');
    final response = await http
        .get(uri, headers: {'X-Team-ID': teamId.trim()})
        .timeout(const Duration(seconds: 40));

    final body = _decodeResponse(response);
    final data = body['data'];
    if (data is! List) {
      throw const FormatException('ไม่พบรายการ data ในข้อมูลสายพันธุ์');
    }
    return data.map((e) {
      if (e is! Map<String, dynamic>) {
        throw const FormatException('ข้อมูลสายพันธุ์ผิดรูปแบบ');
      }
      return SpeciesItem.fromJson(e);
    }).toList();
  }

  // ชุดข้อมูลที่ 3: รายการทีมอาสาสมัคร
  Future<List<VolunteerItem>> fetchVolunteers() async {
    final uri = Uri.parse('$baseUrl/api/v1/trees/volunteers?page=1&limit=50');
    final response = await http
        .get(uri, headers: {'X-Team-ID': teamId.trim()})
        .timeout(const Duration(seconds: 40));

    final body = _decodeResponse(response);
    final data = body['data'];
    if (data is! List) {
      throw const FormatException('ไม่พบรายการ data ในข้อมูลอาสาสมัคร');
    }
    return data.map((e) {
      if (e is! Map<String, dynamic>) {
        throw const FormatException('ข้อมูลอาสาสมัครผิดรูปแบบ');
      }
      return VolunteerItem.fromJson(e);
    }).toList();
  }

  // ฟีเจอร์เขียน API ตัวที่ 1: ลงทะเบียนต้นไม้ใหม่ (POST)
  Future<TreeItem> createTree({
    required String title,
    required String commonName,
    required String description,
    required String communityName,
    required String healthStatus,
    required double heightM,
    required int wateringIntervalDays,
    required String speciesId,
    required String volunteerId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/trees/trees');
    final payload = {
      'title': title.trim(),
      'common_name': commonName.trim(),
      'description': description.trim(),
      'status': 'active',
      'health_status': healthStatus,
      'height_m': heightM,
      'watering_interval_days': wateringIntervalDays,
      'species_id': speciesId,
      'caretaker_id': volunteerId,
      'related': {
        'species_id': speciesId,
        'volunteers_id': volunteerId,
      },
      'location': {
        'name': communityName.trim(),
        'address': 'พื้นที่สีเขียว$communityName',
      },
    };

    final response = await http
        .post(uri, headers: _headers, body: jsonEncode(payload))
        .timeout(const Duration(seconds: 40));

    final body = _decodeResponse(response);
    if (body['data'] is! Map<String, dynamic>) {
      throw const FormatException('เซิร์ฟเวอร์ไม่ส่งข้อมูลต้นไม้ที่สร้างกลับมา');
    }
    return TreeItem.fromJson(body['data'] as Map<String, dynamic>);
  }

  // ฟีเจอร์เขียน API ตัวที่ 2: อัปเดตสถานะสุขภาพและรอบรดน้ำ (PATCH)
  Future<TreeItem> updateTreeHealth({
    required TreeItem tree,
    required String newHealthStatus,
    required int newWateringDays,
    required String updatedNote,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/trees/trees/${tree.id}');
    // กฎของ BU API: PATCH ต้องส่ง title มาด้วยเสมอ
    final payload = {
      'title': tree.title,
      'health_status': newHealthStatus,
      'watering_interval_days': newWateringDays,
      'description': updatedNote.trim(),
    };

    final response = await http
        .patch(uri, headers: _headers, body: jsonEncode(payload))
        .timeout(const Duration(seconds: 40));

    final body = _decodeResponse(response);
    if (body['data'] is! Map<String, dynamic>) {
      throw const FormatException('เซิร์ฟเวอร์ไม่ส่งข้อมูลที่อัปเดตกลับมา');
    }
    return TreeItem.fromJson(body['data'] as Map<String, dynamic>);
  }

  // ลบรายการต้นไม้ (DELETE)
  Future<void> deleteTree(String id) async {
    final uri = Uri.parse('$baseUrl/api/v1/trees/trees/$id');
    final response = await http
        .delete(uri, headers: {'X-Team-ID': teamId.trim()})
        .timeout(const Duration(seconds: 40));

    _decodeResponse(response);
  }
}