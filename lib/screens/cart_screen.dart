import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/models.dart';
import '../services/member_api.dart';
import '../state/app_state.dart';
import '../state/member_state.dart';
import '../widgets/product_tile.dart';
import 'coupons_screen.dart' show CouponCard;
import 'login_screen.dart';

/// Every 50 元 earns 1 point (same rule as the server; the server's number wins).
const _pointsPerDollars = 50;

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Coupon? _coupon;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartState>();
    final store = context.watch<StoreState>().selected;
    final members = context.watch<MemberState>();

    // Drop the chosen coupon if it no longer applies (cart changed, logged out…).
    final subtotal = cart.totalPrice;
    final coupon = (_coupon != null &&
            members.isLoggedIn &&
            members.usableCoupons.any((c) => c.id == _coupon!.id) &&
            _coupon!.appliesTo(subtotal))
        ? _coupon
        : null;
    final discount = coupon == null ? 0 : coupon.discount.clamp(0, subtotal);
    final total = subtotal - discount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('購物車', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(onPressed: cart.clear, child: const Text('清空')),
        ],
      ),
      body: cart.items.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text('購物車是空的', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (store != null)
                  Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(Icons.storefront, color: AppColors.primary),
                      title: Text('取餐門市：${store.name}'),
                      subtitle: Text(store.address),
                    ),
                  ),
                const SizedBox(height: 8),
                ...cart.items.map(
                  (item) => Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ProductImage(product: item.product, size: 72),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.product.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 4),
                                Text('\$${item.subtotal}'),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () => cart.decrement(item),
                          ),
                          Text('${item.quantity}', style: const TextStyle(fontSize: 16)),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () => cart.increment(item),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (members.isLoggedIn)
                  _CouponPicker(
                    selected: coupon,
                    subtotal: subtotal,
                    coupons: members.usableCoupons,
                    onChanged: (c) => setState(() => _coupon = c),
                  )
                else
                  Card(
                    color: const Color(0xFFFFF3E0),
                    child: ListTile(
                      leading: const Icon(Icons.stars, color: AppColors.accent),
                      title: const Text('登入會員，這筆訂單可累積點數'),
                      trailing: TextButton(
                        onPressed: () => Navigator.push(
                            context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                        child: const Text('登入'),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                _Summary(
                  subtotal: subtotal,
                  discount: discount,
                  total: total,
                  points: members.isLoggedIn ? total ~/ _pointsPerDollars : null,
                ),
              ],
            ),
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: _busy ? null : () => _checkout(coupon),
                  child: _busy
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : Text(
                          '結帳・\$$total',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
    );
  }

  Future<void> _checkout(Coupon? coupon) async {
    final cart = context.read<CartState>();
    final members = context.read<MemberState>();
    final store = context.read<StoreState>().selected;

    // Guest: same as before — nothing is sent to the server.
    if (!members.isLoggedIn) {
      await _showDone('訂單已送出', '共 ${cart.totalCount} 件，合計 \$${cart.totalPrice}');
      return;
    }

    setState(() => _busy = true);
    try {
      final order = await members.placeOrder(
        items: cart.items,
        storeName: store?.name,
        coupon: coupon,
      );
      if (!mounted) return;
      await _showDone(
        '訂單已送出 #${order.id}',
        '合計 \$${order.total}'
            '${order.discount > 0 ? '（已折 \$${order.discount}）' : ''}\n'
            '獲得 ${order.pointsEarned} 點，目前共 ${members.member?.points ?? 0} 點',
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Success dialog → empty the cart and go back to the menu.
  Future<void> _showDone(String title, String message) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('好')),
        ],
      ),
    );
    if (!mounted) return;
    context.read<CartState>().clear();
    Navigator.pop(context);
  }
}

class _CouponPicker extends StatelessWidget {
  final Coupon? selected;
  final int subtotal;
  final List<Coupon> coupons;
  final ValueChanged<Coupon?> onChanged;

  const _CouponPicker({
    required this.selected,
    required this.subtotal,
    required this.coupons,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final usable = coupons.where((c) => c.appliesTo(subtotal)).length;
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: const Icon(Icons.confirmation_number_outlined, color: AppColors.accent),
        title: Text(selected?.title ?? '使用優惠券'),
        subtitle: Text(selected != null
            ? '折 \$${selected!.discount}'
            : (coupons.isEmpty ? '沒有可用的優惠券' : '$usable 張可用於這筆訂單')),
        trailing: const Icon(Icons.chevron_right),
        enabled: coupons.isNotEmpty,
        onTap: () => _pick(context),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final result = await showModalBottomSheet<_Pick>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: [
              const Text('選擇優惠券', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(sheetContext, const _Pick(null)),
                child: const Text('不使用優惠券'),
              ),
              const SizedBox(height: 12),
              for (final c in coupons) ...[
                GestureDetector(
                  onTap: c.appliesTo(subtotal) ? () => Navigator.pop(sheetContext, _Pick(c)) : null,
                  child: Opacity(
                    opacity: c.appliesTo(subtotal) ? 1 : 0.4,
                    child: CouponCard(coupon: c),
                  ),
                ),
                if (!c.appliesTo(subtotal))
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 8),
                    child: Text('還差 \$${c.minSpend - subtotal} 才能使用',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
    if (result != null) onChanged(result.coupon);
  }
}

/// Wrapper so "picked no coupon" (null) differs from "closed the sheet".
class _Pick {
  final Coupon? coupon;
  const _Pick(this.coupon);
}

class _Summary extends StatelessWidget {
  final int subtotal;
  final int discount;
  final int total;
  final int? points; // null = guest

  const _Summary({required this.subtotal, required this.discount, required this.total, this.points});

  @override
  Widget build(BuildContext context) {
    Widget line(String label, String value, {TextStyle? style}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [Text(label, style: style), const Spacer(), Text(value, style: style)]),
        );
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            line('小計', '\$$subtotal'),
            if (discount > 0)
              line('優惠券折抵', '-\$$discount', style: const TextStyle(color: AppColors.accent)),
            const Divider(),
            line('合計', '\$$total', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (points != null)
              line('可獲得點數', '+$points 點', style: const TextStyle(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}
