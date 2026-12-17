import 'package:sqlite3/sqlite3.dart';

import 'password.dart';

/// Thrown for problems the caller should show to the user (400-type errors).
class AppError implements Exception {
  final String message;
  final int status;
  AppError(this.message, {this.status = 400});
}

/// Every 50 元 spent earns 1 point.
const pointsPerDollars = 50;

/// SQLite storage for members, login sessions, coupons and orders.
class MemberDb {
  final Database db;
  final Map<String, ({String name, int price})> products;

  MemberDb(String path, this.products) : db = sqlite3.open(path) {
    db.execute('PRAGMA foreign_keys = ON');
    db.execute('''
      CREATE TABLE IF NOT EXISTS members (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        phone         TEXT NOT NULL UNIQUE,
        name          TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        points        INTEGER NOT NULL DEFAULT 0,
        created_at    TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS sessions (
        token      TEXT PRIMARY KEY,
        member_id  INTEGER NOT NULL REFERENCES members(id) ON DELETE CASCADE,
        created_at TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS coupons (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id  INTEGER NOT NULL REFERENCES members(id) ON DELETE CASCADE,
        title      TEXT NOT NULL,
        discount   INTEGER NOT NULL,          -- 元 off
        min_spend  INTEGER NOT NULL DEFAULT 0,
        expires_at TEXT,                      -- ISO date, null = never
        used_at    TEXT,                      -- null = not used yet
        created_at TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS orders (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id     INTEGER NOT NULL REFERENCES members(id) ON DELETE CASCADE,
        store_name    TEXT,
        subtotal      INTEGER NOT NULL,
        discount      INTEGER NOT NULL,
        total         INTEGER NOT NULL,
        points_earned INTEGER NOT NULL,
        coupon_title  TEXT,
        created_at    TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS order_items (
        order_id   INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
        product_id TEXT NOT NULL,
        name       TEXT NOT NULL,
        price      INTEGER NOT NULL,
        quantity   INTEGER NOT NULL
      );
    ''');
  }

  static String _now() => DateTime.now().toUtc().toIso8601String();

  // ───────────────────────── auth ─────────────────────────

  /// Creates a member and returns a new session token.
  ({String token, Map<String, Object?> member}) register(
      String phone, String name, String password) {
    if (!RegExp(r'^09\d{8}$').hasMatch(phone)) {
      throw AppError('手機號碼格式錯誤（例如 0912345678）');
    }
    if (name.trim().isEmpty) throw AppError('請輸入暱稱');
    if (password.length < 6) throw AppError('密碼至少 6 個字元');
    final exists = db.select('SELECT 1 FROM members WHERE phone = ?', [phone]);
    if (exists.isNotEmpty) throw AppError('這個手機號碼已經註冊過了', status: 409);

    db.execute(
      'INSERT INTO members (phone, name, password_hash, created_at) VALUES (?, ?, ?, ?)',
      [phone, name.trim(), Passwords.hash(password), _now()],
    );
    final id = db.lastInsertRowId;
    // Welcome gift so new members have something in 我的優惠券.
    db.execute(
      'INSERT INTO coupons (member_id, title, discount, min_spend, created_at) VALUES (?, ?, ?, ?, ?)',
      [id, '新會員見面禮 折 30 元', 30, 150, _now()],
    );
    return (token: _newSession(id), member: memberById(id)!);
  }

  ({String token, Map<String, Object?> member}) login(String phone, String password) {
    final rows = db.select('SELECT id, password_hash FROM members WHERE phone = ?', [phone]);
    // Same message for "no such phone" and "wrong password", so nobody can
    // probe which phone numbers are registered.
    if (rows.isEmpty || !Passwords.verify(password, rows.first['password_hash'] as String)) {
      throw AppError('手機號碼或密碼錯誤', status: 401);
    }
    final id = rows.first['id'] as int;
    return (token: _newSession(id), member: memberById(id)!);
  }

  String _newSession(int memberId) {
    final token = Passwords.randomToken();
    db.execute('INSERT INTO sessions (token, member_id, created_at) VALUES (?, ?, ?)',
        [token, memberId, _now()]);
    return token;
  }

  /// Member id for a session token, or null if not logged in.
  int? memberIdForToken(String token) {
    final rows = db.select('SELECT member_id FROM sessions WHERE token = ?', [token]);
    return rows.isEmpty ? null : rows.first['member_id'] as int;
  }

  void logout(String token) => db.execute('DELETE FROM sessions WHERE token = ?', [token]);

  // ───────────────────────── members ─────────────────────────

  Map<String, Object?>? memberById(int id) {
    final rows = db.select(
        'SELECT id, phone, name, points, created_at FROM members WHERE id = ?', [id]);
    return rows.isEmpty ? null : _member(rows.first);
  }

  Map<String, Object?> _member(Row r) => {
        'id': r['id'],
        'phone': r['phone'],
        'name': r['name'],
        'points': r['points'],
        'createdAt': r['created_at'],
      };

  /// For the admin page: search by phone or name.
  List<Map<String, Object?>> searchMembers(String q) {
    final like = '%${q.trim()}%';
    return db.select('''
      SELECT m.id, m.phone, m.name, m.points, m.created_at,
             (SELECT COUNT(*) FROM orders o WHERE o.member_id = m.id) AS order_count
      FROM members m
      WHERE m.phone LIKE ? OR m.name LIKE ?
      ORDER BY m.id DESC
      LIMIT 100
    ''', [like, like]).map((r) => {..._member(r), 'orderCount': r['order_count']}).toList();
  }

  Map<String, Object?> adjustPoints(int memberId, int delta) {
    final m = memberById(memberId);
    if (m == null) throw AppError('找不到會員', status: 404);
    if ((m['points'] as int) + delta < 0) throw AppError('點數不能小於 0');
    db.execute('UPDATE members SET points = points + ? WHERE id = ?', [delta, memberId]);
    return memberById(memberId)!;
  }

  // ───────────────────────── coupons ─────────────────────────

  List<Map<String, Object?>> coupons(int memberId) => db
      .select('SELECT * FROM coupons WHERE member_id = ? ORDER BY used_at IS NOT NULL, id DESC',
          [memberId])
      .map(_coupon)
      .toList();

  Map<String, Object?> _coupon(Row r) {
    final expiresAt = r['expires_at'] as String?;
    final expired = expiresAt != null && _isPast(expiresAt);
    return {
      'id': r['id'],
      'title': r['title'],
      'discount': r['discount'],
      'minSpend': r['min_spend'],
      'expiresAt': expiresAt,
      'usedAt': r['used_at'],
      'usable': r['used_at'] == null && !expired,
    };
  }

  /// expiresAt is a date like 2026-12-31; it's valid through that whole day.
  static bool _isPast(String date) {
    final d = DateTime.tryParse(date);
    if (d == null) return false;
    return DateTime.now().isAfter(DateTime(d.year, d.month, d.day).add(const Duration(days: 1)));
  }

  Map<String, Object?> issueCoupon(
      int memberId, String title, int discount, int minSpend, String? expiresAt) {
    if (memberById(memberId) == null) throw AppError('找不到會員', status: 404);
    if (title.trim().isEmpty) throw AppError('請輸入優惠券名稱');
    if (discount <= 0) throw AppError('折扣金額要大於 0');
    if (minSpend < 0) throw AppError('最低消費不能小於 0');
    if (expiresAt != null && DateTime.tryParse(expiresAt) == null) {
      throw AppError('到期日格式錯誤');
    }
    db.execute(
      'INSERT INTO coupons (member_id, title, discount, min_spend, expires_at, created_at) VALUES (?, ?, ?, ?, ?, ?)',
      [memberId, title.trim(), discount, minSpend, expiresAt, _now()],
    );
    return _coupon(db.select('SELECT * FROM coupons WHERE id = ?', [db.lastInsertRowId]).first);
  }

  bool deleteCoupon(int couponId) {
    db.execute('DELETE FROM coupons WHERE id = ?', [couponId]);
    return db.updatedRows > 0;
  }

  // ───────────────────────── orders ─────────────────────────

  /// Places an order. Prices come from the server's product list, never from
  /// the app, so nobody can send a fake price.
  Map<String, Object?> placeOrder(
    int memberId, {
    required List<({String productId, int quantity})> items,
    String? storeName,
    int? couponId,
  }) {
    if (items.isEmpty) throw AppError('購物車是空的');

    var subtotal = 0;
    final lines = <({String id, String name, int price, int qty})>[];
    for (final it in items) {
      final p = products[it.productId];
      if (p == null) throw AppError('找不到商品 ${it.productId}');
      if (it.quantity < 1 || it.quantity > 99) throw AppError('數量錯誤');
      subtotal += p.price * it.quantity;
      lines.add((id: it.productId, name: p.name, price: p.price, qty: it.quantity));
    }

    db.execute('BEGIN');
    try {
      var discount = 0;
      String? couponTitle;
      if (couponId != null) {
        final rows = db.select('SELECT * FROM coupons WHERE id = ? AND member_id = ?',
            [couponId, memberId]);
        if (rows.isEmpty) throw AppError('找不到這張優惠券');
        final c = _coupon(rows.first);
        if (c['usable'] != true) throw AppError('這張優惠券已使用或已過期');
        if (subtotal < (c['minSpend'] as int)) {
          throw AppError('未達優惠券最低消費 ${c['minSpend']} 元');
        }
        discount = (c['discount'] as int).clamp(0, subtotal);
        couponTitle = c['title'] as String;
        db.execute('UPDATE coupons SET used_at = ? WHERE id = ?', [_now(), couponId]);
      }

      final total = subtotal - discount;
      final points = total ~/ pointsPerDollars;
      db.execute('''
        INSERT INTO orders (member_id, store_name, subtotal, discount, total, points_earned, coupon_title, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
      ''', [memberId, storeName, subtotal, discount, total, points, couponTitle, _now()]);
      final orderId = db.lastInsertRowId;
      final insertItem = db.prepare(
          'INSERT INTO order_items (order_id, product_id, name, price, quantity) VALUES (?, ?, ?, ?, ?)');
      for (final l in lines) {
        insertItem.execute([orderId, l.id, l.name, l.price, l.qty]);
      }
      insertItem.close();
      db.execute('UPDATE members SET points = points + ? WHERE id = ?', [points, memberId]);
      db.execute('COMMIT');
      return orders(memberId).firstWhere((o) => o['id'] == orderId);
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  }

  List<Map<String, Object?>> orders(int memberId) {
    final orderRows =
        db.select('SELECT * FROM orders WHERE member_id = ? ORDER BY id DESC', [memberId]);
    return [
      for (final o in orderRows)
        {
          'id': o['id'],
          'storeName': o['store_name'],
          'subtotal': o['subtotal'],
          'discount': o['discount'],
          'total': o['total'],
          'pointsEarned': o['points_earned'],
          'couponTitle': o['coupon_title'],
          'createdAt': o['created_at'],
          'items': db
              .select('SELECT * FROM order_items WHERE order_id = ?', [o['id']])
              .map((i) => {
                    'productId': i['product_id'],
                    'name': i['name'],
                    'price': i['price'],
                    'quantity': i['quantity'],
                  })
              .toList(),
        }
    ];
  }
}
