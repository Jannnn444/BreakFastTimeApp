import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/announcement_api.dart';

class StoreState extends ChangeNotifier {
  Store? _selected;
  Store? get selected => _selected;

  void select(Store store) {
    _selected = store;
    notifyListeners();
  }
}

class CartState extends ChangeNotifier {
  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);

  int get totalCount => _items.fold(0, (sum, i) => sum + i.quantity);
  int get totalPrice => _items.fold(0, (sum, i) => sum + i.subtotal);

  void add(Product product, {int quantity = 1}) {
    final existing = _items.where((i) => i.product.id == product.id);
    if (existing.isNotEmpty) {
      existing.first.quantity += quantity;
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }
    notifyListeners();
  }

  void increment(CartItem item) {
    item.quantity++;
    notifyListeners();
  }

  void decrement(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(item);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

/// 活動公告 for the home page, loaded from the backend.
class AnnouncementState extends ChangeNotifier {
  final AnnouncementApi _api;
  AnnouncementState({AnnouncementApi? api}) : _api = api ?? AnnouncementApi();

  List<Announcement> _items = [];
  bool _loading = false;
  String? _error;

  List<Announcement> get items => List.unmodifiable(_items);
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _api.fetchAll();
    } catch (e) {
      _error = '無法載入公告，請確認伺服器是否已啟動';
      debugPrint('AnnouncementState.load failed: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
