import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../state/app_state.dart';
import '../widgets/product_tile.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartState>();
    final store = context.watch<StoreState>().selected;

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
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('訂單已送出'),
                        content: Text('共 ${cart.totalCount} 件，合計 \$${cart.totalPrice}'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              cart.clear();
                              Navigator.of(context)
                                ..pop()
                                ..pop();
                            },
                            child: const Text('好'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(
                    '結帳・\$${cart.totalPrice}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
    );
  }
}
