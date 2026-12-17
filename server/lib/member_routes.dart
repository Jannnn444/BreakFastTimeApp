import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'http_util.dart';
import 'member_db.dart';

/// Member-facing API. Everything except register/login needs
/// `Authorization: Bearer <session token>` (the token login returns).
///
///   POST /api/auth/register   {phone, name, password} → {token, member}
///   POST /api/auth/login      {phone, password}       → {token, member}
///   POST /api/auth/logout
///   GET  /api/me                                      → member
///   GET  /api/me/coupons                              → [coupon]
///   GET  /api/me/orders                               → [order]
///   POST /api/orders          {storeName?, couponId?, items:[{productId, quantity}]}
void addMemberRoutes(Router router, MemberDb db) {
  int requireMember(Request req) {
    final token = bearerToken(req);
    final id = token == null ? null : db.memberIdForToken(token);
    if (id == null) throw AppError('請先登入', status: 401);
    return id;
  }

  router
    ..post('/api/auth/register', (Request req) async {
      final b = await readJson(req);
      final r = db.register(
        (b['phone'] as String? ?? '').trim(),
        b['name'] as String? ?? '',
        b['password'] as String? ?? '',
      );
      return jsonOk({'token': r.token, 'member': r.member}, status: 201);
    })
    ..post('/api/auth/login', (Request req) async {
      final b = await readJson(req);
      final r = db.login((b['phone'] as String? ?? '').trim(), b['password'] as String? ?? '');
      return jsonOk({'token': r.token, 'member': r.member});
    })
    ..post('/api/auth/logout', (Request req) {
      final token = bearerToken(req);
      if (token != null) db.logout(token);
      return Response(204);
    })
    ..get('/api/me', (Request req) => jsonOk(db.memberById(requireMember(req))))
    ..get('/api/me/coupons', (Request req) => jsonOk(db.coupons(requireMember(req))))
    ..get('/api/me/orders', (Request req) => jsonOk(db.orders(requireMember(req))))
    ..post('/api/orders', (Request req) async {
      final memberId = requireMember(req);
      final b = await readJson(req);
      final items = [
        for (final i in (b['items'] as List? ?? const []))
          (productId: i['productId'] as String, quantity: i['quantity'] as int),
      ];
      final order = db.placeOrder(
        memberId,
        items: items,
        storeName: b['storeName'] as String?,
        couponId: b['couponId'] as int?,
      );
      return jsonOk({'order': order, 'member': db.memberById(memberId)}, status: 201);
    });
}

/// Admin API for the 會員 tab of /admin. Mounted behind the admin-token check.
///
///   GET    /api/admin/members?q=           → [member + orderCount]
///   GET    /api/admin/members/<id>         → {member, coupons, orders}
///   POST   /api/admin/members/<id>/points  {delta}
///   POST   /api/admin/members/<id>/coupons {title, discount, minSpend, expiresAt?}
///   DELETE /api/admin/coupons/<id>
void addAdminMemberRoutes(Router router, MemberDb db) {
  int parseId(String s) => int.tryParse(s) ?? (throw AppError('id 錯誤'));

  router
    ..get('/api/admin/members', (Request req) {
      return jsonOk(db.searchMembers(req.url.queryParameters['q'] ?? ''));
    })
    ..get('/api/admin/members/<id>', (Request req, String id) {
      final mid = parseId(id);
      final m = db.memberById(mid);
      if (m == null) throw AppError('找不到會員', status: 404);
      return jsonOk({'member': m, 'coupons': db.coupons(mid), 'orders': db.orders(mid)});
    })
    ..post('/api/admin/members/<id>/points', (Request req, String id) async {
      final b = await readJson(req);
      final delta = b['delta'] as int? ?? 0;
      if (delta == 0) throw AppError('請輸入要增加或扣除的點數');
      return jsonOk(db.adjustPoints(parseId(id), delta));
    })
    ..post('/api/admin/members/<id>/coupons', (Request req, String id) async {
      final b = await readJson(req);
      final expires = (b['expiresAt'] as String?)?.trim();
      return jsonOk(
        db.issueCoupon(
          parseId(id),
          b['title'] as String? ?? '',
          b['discount'] as int? ?? 0,
          b['minSpend'] as int? ?? 0,
          (expires == null || expires.isEmpty) ? null : expires,
        ),
        status: 201,
      );
    })
    ..delete('/api/admin/coupons/<id>', (Request req, String id) {
      if (!db.deleteCoupon(parseId(id))) throw AppError('找不到優惠券', status: 404);
      return Response(204);
    });
}
