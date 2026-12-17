import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/models.dart';
import '../services/member_api.dart';

/// Where the login token is kept between app launches.
abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> delete();
}

/// Keychain on iOS / encrypted storage on Android.
class SecureTokenStore implements TokenStore {
  static const _key = 'member_session_token';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: _key);
  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);
  @override
  Future<void> delete() => _storage.delete(key: _key);
}

/// Login status + the logged-in member's points, coupons and orders.
class MemberState extends ChangeNotifier {
  final MemberApi _api;
  final TokenStore _tokens;

  MemberState({MemberApi? api, TokenStore? tokens})
      : _api = api ?? MemberApi(),
        _tokens = tokens ?? SecureTokenStore();

  String? _token;
  Member? _member;
  List<Coupon> _coupons = [];
  List<MemberOrder> _orders = [];
  bool _restoring = true;
  bool _loading = false;
  String? _error;

  Member? get member => _member;
  bool get isLoggedIn => _member != null;
  List<Coupon> get coupons => List.unmodifiable(_coupons);
  List<Coupon> get usableCoupons => _coupons.where((c) => c.usable).toList();
  List<MemberOrder> get orders => List.unmodifiable(_orders);

  /// True while checking a saved login at app start.
  bool get isRestoring => _restoring;
  bool get isLoading => _loading;

  /// Last error from [refresh], for showing on the member page.
  String? get error => _error;

  /// Call once at startup: if a token was saved, log back in with it.
  Future<void> restore() async {
    try {
      _token = await _tokens.read();
      if (_token != null) await refresh();
    } catch (e) {
      debugPrint('MemberState.restore: $e');
    } finally {
      _restoring = false;
      notifyListeners();
    }
  }

  Future<void> login(String phone, String password) async {
    final r = await _api.login(phone, password); // throws ApiException → shown on login page
    await _signedIn(r.token, r.member);
  }

  Future<void> register(String phone, String name, String password) async {
    final r = await _api.register(phone, name, password);
    await _signedIn(r.token, r.member);
  }

  Future<void> _signedIn(String token, Member member) async {
    _token = token;
    _member = member;
    await _tokens.write(token);
    notifyListeners();
    await refresh();
  }

  Future<void> logout() async {
    final token = _token;
    await _clear();
    if (token != null) {
      // Tell the server too, but don't block logout if it's unreachable.
      _api.logout(token).catchError((Object e) => debugPrint('logout: $e'));
    }
  }

  Future<void> _clear() async {
    _token = null;
    _member = null;
    _coupons = [];
    _orders = [];
    _error = null;
    await _tokens.delete();
    notifyListeners();
  }

  /// Reload member info, coupons and orders (pull-to-refresh, after login, …).
  Future<void> refresh() async {
    final token = _token;
    if (token == null) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      // Run the three requests at the same time; if any fails, Future.wait
      // throws the first error.
      final results = await Future.wait<Object>([
        _api.me(token),
        _api.coupons(token),
        _api.orders(token),
      ]);
      _member = results[0] as Member;
      _coupons = results[1] as List<Coupon>;
      _orders = results[2] as List<MemberOrder>;
    } catch (e) {
      await _handleError(e);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _handleError(Object e) async {
    if (e is ApiException && e.isUnauthorized) {
      await _clear(); // token expired / logged out elsewhere
      return;
    }
    _error = e is ApiException ? e.message : '發生錯誤，請稍後再試';
    debugPrint('MemberState: $e');
  }

  /// Sends the cart as an order. Throws [ApiException] (e.g. coupon not
  /// usable) so the cart page can show it. Updates points/coupons/orders.
  Future<MemberOrder> placeOrder({
    required List<CartItem> items,
    String? storeName,
    Coupon? coupon,
  }) async {
    final token = _token;
    if (token == null) throw ApiException('請先登入', statusCode: 401);
    try {
      final r = await _api.placeOrder(token,
          items: items, storeName: storeName, couponId: coupon?.id);
      _member = r.member;
      _orders = [r.order, ..._orders];
      notifyListeners();
      refresh(); // coupon is now used; reload in background
      return r.order;
    } on ApiException catch (e) {
      if (e.isUnauthorized) await _clear();
      rethrow;
    }
  }
}
