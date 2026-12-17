// BreakFastTimeApp API + admin page.
//
// Run:   cd server && dart run bin/server.dart
// Admin: http://localhost:8080/admin
//
// Announcements (活動公告)
//   GET    /api/announcements        public, newest first
//   POST   /api/announcements        admin  {title, body}
//   PUT    /api/announcements/<id>   admin  {title, body}
//   DELETE /api/announcements/<id>   admin
// Members (會員): see lib/member_routes.dart
//   /api/auth/*, /api/me*, /api/orders   member session token
//   /api/admin/*                         admin
//
// Admin requests need the header  Authorization: Bearer <admin token>.
// The token comes from the ADMIN_TOKEN env var, or is generated once and
// saved to data/.admin_token (git-ignored) and printed at startup.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

import 'package:order_server/member_db.dart';
import 'package:order_server/member_routes.dart';
import 'package:order_server/http_util.dart' show handleErrors;

final _dataDir = Directory.fromUri(Platform.script.resolve('../data/'));
final _dataFile = File('${_dataDir.path}announcements.json');
final _tokenFile = File('${_dataDir.path}.admin_token');
final _productsFile = File('${_dataDir.path}products.json');
final _membersDbPath = '${_dataDir.path}members.db';
final _adminPage = File.fromUri(Platform.script.resolve('../web/admin.html'));

const _json = {'content-type': 'application/json; charset=utf-8'};

Future<void> main() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final token = await _loadToken();
  final store = AnnouncementStore(_dataFile);
  final memberDb = MemberDb(_membersDbPath, await _loadProducts());

  final router = Router()
    ..get('/', (Request _) => Response.found('/admin'))
    ..get('/admin', (Request _) async => Response.ok(
          await _adminPage.readAsString(),
          headers: {'content-type': 'text/html; charset=utf-8'},
        ))
    ..get('/api/announcements', (Request _) async => _ok(await store.all()))
    ..post('/api/announcements', (Request req) async {
      final input = await _readInput(req);
      if (input == null) return _bad('title is required');
      return _ok(await store.create(input.$1, input.$2), status: 201);
    })
    ..put('/api/announcements/<id>', (Request req, String id) async {
      final input = await _readInput(req);
      if (input == null) return _bad('title is required');
      final updated = await store.update(id, input.$1, input.$2);
      return updated == null ? _notFound() : _ok(updated);
    })
    ..delete('/api/announcements/<id>', (Request _, String id) async {
      return await store.delete(id) ? Response(204) : _notFound();
    });
  addMemberRoutes(router, memberDb);
  addAdminMemberRoutes(router, memberDb);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(handleErrors())
      .addMiddleware(_requireAdmin(token))
      .addHandler(router.call);

  // anyIPv4 so a real iPhone on the same Wi-Fi can reach it too.
  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  stdout
    ..writeln('API    http://localhost:${server.port}/api/announcements')
    ..writeln('Admin  http://localhost:${server.port}/admin')
    ..writeln('Admin token: $token');
}

/// Admin token required for /api/admin/* and for changing announcements.
/// (Member routes check their own session token instead.)
Middleware _requireAdmin(String token) => (inner) => (req) {
      final path = req.url.path; // no leading slash
      final isRead = req.method == 'GET' || req.method == 'HEAD';
      final needsAdmin = path.startsWith('api/admin/') ||
          (path.startsWith('api/announcements') && !isRead);
      if (!needsAdmin) return inner(req);
      if (req.headers['authorization'] != 'Bearer $token') {
        return Response(401, body: jsonEncode({'error': 'wrong admin token'}), headers: _json);
      }
      return inner(req);
    };

/// Server-side price list (data/products.json) — order totals use these prices.
Future<Map<String, ({String name, int price})>> _loadProducts() async {
  final list = jsonDecode(await _productsFile.readAsString()) as List;
  return {
    for (final p in list)
      p['id'] as String: (name: p['name'] as String, price: p['price'] as int),
  };
}

Future<String> _loadToken() async {
  final fromEnv = Platform.environment['ADMIN_TOKEN'];
  if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
  if (await _tokenFile.exists()) return (await _tokenFile.readAsString()).trim();
  final rnd = Random.secure();
  final token = List.generate(16, (_) => rnd.nextInt(16).toRadixString(16)).join();
  await _tokenFile.writeAsString(token);
  return token;
}

/// Returns (title, body), or null if the JSON is invalid or has no title.
Future<(String, String)?> _readInput(Request req) async {
  try {
    final data = jsonDecode(await req.readAsString());
    if (data is! Map) return null;
    final title = (data['title'] as String? ?? '').trim();
    final body = (data['body'] as String? ?? '').trim();
    return title.isEmpty ? null : (title, body);
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
}

Response _ok(Object data, {int status = 200}) =>
    Response(status, body: jsonEncode(data), headers: _json);
Response _bad(String msg) => Response(400, body: jsonEncode({'error': msg}), headers: _json);
Response _notFound() => Response(404, body: jsonEncode({'error': 'not found'}), headers: _json);

/// Announcements kept in a JSON file. Fine for a demo / single admin.
class AnnouncementStore {
  final File file;
  AnnouncementStore(this.file);

  Future<List<Map<String, dynamic>>> _read() async {
    if (!await file.exists()) return [];
    final list = jsonDecode(await file.readAsString()) as List;
    return list.cast<Map<String, dynamic>>();
  }

  Future<void> _write(List<Map<String, dynamic>> items) =>
      file.writeAsString(const JsonEncoder.withIndent('  ').convert(items));

  /// Newest first.
  Future<List<Map<String, dynamic>>> all() async => (await _read())
    ..sort((a, b) => (b['createdAt'] as String).compareTo(a['createdAt'] as String));

  Future<Map<String, dynamic>> create(String title, String body) async {
    final items = await _read();
    final item = {
      'id': DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      'title': title,
      'body': body,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    await _write(items..add(item));
    return item;
  }

  Future<Map<String, dynamic>?> update(String id, String title, String body) async {
    final items = await _read();
    final i = items.indexWhere((e) => e['id'] == id);
    if (i < 0) return null;
    items[i] = {...items[i], 'title': title, 'body': body};
    await _write(items);
    return items[i];
  }

  Future<bool> delete(String id) async {
    final items = await _read();
    final before = items.length;
    items.removeWhere((e) => e['id'] == id);
    if (items.length == before) return false;
    await _write(items);
    return true;
  }
}
