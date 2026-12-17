import 'dart:convert';

import 'package:shelf/shelf.dart';

import 'member_db.dart';

const jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

Response jsonOk(Object? data, {int status = 200}) =>
    Response(status, body: jsonEncode(data), headers: jsonHeaders);

Response jsonError(String message, {int status = 400}) =>
    Response(status, body: jsonEncode({'error': message}), headers: jsonHeaders);

/// Reads the request body as a JSON object, or throws AppError.
Future<Map<String, dynamic>> readJson(Request req) async {
  try {
    final data = jsonDecode(await req.readAsString());
    if (data is Map<String, dynamic>) return data;
  } on FormatException {
    // fall through
  }
  throw AppError('資料格式錯誤 (需要 JSON)');
}

/// The token from `Authorization: Bearer <token>`, or null.
String? bearerToken(Request req) {
  final h = req.headers['authorization'];
  if (h == null || !h.startsWith('Bearer ')) return null;
  final t = h.substring(7).trim();
  return t.isEmpty ? null : t;
}

/// Turns AppError (and bad casts from sloppy JSON) into JSON error responses.
Middleware handleErrors() => (inner) => (req) async {
      try {
        return await inner(req);
      } on AppError catch (e) {
        return jsonError(e.message, status: e.status);
      } on TypeError {
        return jsonError('資料格式錯誤');
      }
    };
