import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

/// Talks to the server in /server (see server/bin/server.dart).
///
/// Base URL defaults to localhost, which works on the iOS Simulator.
/// For a real iPhone, use your Mac's Wi-Fi IP:
///   flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8080
class AnnouncementApi {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  final http.Client _client;
  AnnouncementApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Announcement>> fetchAll() async {
    final res = await _client
        .get(Uri.parse('$baseUrl/api/announcements'))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) {
      throw Exception('伺服器錯誤 (${res.statusCode})');
    }
    // utf8.decode: make sure Chinese text decodes correctly.
    final list = jsonDecode(utf8.decode(res.bodyBytes)) as List;
    return list
        .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
