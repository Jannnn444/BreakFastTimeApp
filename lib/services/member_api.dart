import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/models.dart';
import 'announcement_api.dart';

/// An error to show the user. [message] is the server's Chinese error text
/// when there is one. [isUnauthorized] means the login expired (HTTP 401).
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Member endpoints on the server (see server/lib/member_routes.dart).
/// Methods that need login take the session [token] returned by login/register.
class MemberApi {
  static const baseUrl = AnnouncementApi.baseUrl;

  final http.Client _client;
  MemberApi({http.Client? client}) : _client = client ?? http.Client();

  // ── auth ──

  Future<({String token, Member member})> register(String phone, String name, String password) =>
      _auth('/api/auth/register', {'phone': phone, 'name': name, 'password': password});

  Future<({String token, Member member})> login(String phone, String password) =>
      _auth('/api/auth/login', {'phone': phone, 'password': password});

  Future<({String token, Member member})> _auth(String path, Map<String, String> body) async {
    final json = await _send('POST', path, body: body) as Map<String, dynamic>;
    return (
      token: json['token'] as String,
      member: Member.fromJson(json['member'] as Map<String, dynamic>),
    );
  }

  Future<void> logout(String token) => _send('POST', '/api/auth/logout', token: token);

  // ── member data ──

  Future<Member> me(String token) async =>
      Member.fromJson(await _send('GET', '/api/me', token: token) as Map<String, dynamic>);

  Future<List<Coupon>> coupons(String token) async =>
      (await _send('GET', '/api/me/coupons', token: token) as List)
          .map((e) => Coupon.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<List<MemberOrder>> orders(String token) async =>
      (await _send('GET', '/api/me/orders', token: token) as List)
          .map((e) => MemberOrder.fromJson(e as Map<String, dynamic>))
          .toList();

  /// Sends the cart. Only product ids + quantities go up; the server works
  /// out the prices, applies the coupon and adds points.
  Future<({MemberOrder order, Member member})> placeOrder(
    String token, {
    required List<CartItem> items,
    String? storeName,
    int? couponId,
  }) async {
    final json = await _send('POST', '/api/orders', token: token, body: {
      'storeName': storeName,
      'couponId': couponId,
      'items': [
        for (final i in items) {'productId': i.product.id, 'quantity': i.quantity},
      ],
    }) as Map<String, dynamic>;
    return (
      order: MemberOrder.fromJson(json['order'] as Map<String, dynamic>),
      member: Member.fromJson(json['member'] as Map<String, dynamic>),
    );
  }

  // ── plumbing ──

  /// Sends a request and returns the decoded JSON (or null for 204).
  /// Turns every failure into an [ApiException] with a readable message.
  Future<Object?> _send(String method, String path, {String? token, Object? body}) async {
    final req = http.Request(method, Uri.parse('$baseUrl$path'));
    req.headers['content-type'] = 'application/json';
    if (token != null) req.headers['authorization'] = 'Bearer $token';
    if (body != null) req.body = jsonEncode(body);

    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await _client.send(req).timeout(const Duration(seconds: 10)),
      );
    } on TimeoutException {
      throw ApiException('連線逾時，請稍後再試');
    } on SocketException {
      throw ApiException('無法連線到伺服器，請確認伺服器是否已啟動');
    } on http.ClientException {
      throw ApiException('無法連線到伺服器，請確認伺服器是否已啟動');
    }

    final text = utf8.decode(res.bodyBytes); // utf8: Chinese text
    final data = text.isEmpty ? null : jsonDecode(text);
    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final serverMessage = data is Map ? data['error'] as String? : null;
    throw ApiException(serverMessage ?? '伺服器錯誤 (${res.statusCode})', statusCode: res.statusCode);
  }
}
