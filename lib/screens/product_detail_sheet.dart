import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/product_tile.dart';
import '../widgets/store_picker_sheet.dart';

Future<void> showProductDetail(BuildContext context, Product product) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    showDragHandle: true,
    builder: (_) => _ProductDetail(product: product),
  );
}

class _ProductDetail extends StatefulWidget {
  final Product product;
  const _ProductDetail({required this.product});

  @override
  State<_ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<_ProductDetail> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: ProductImage(product: p, size: 200)),
            const SizedBox(height: 16),
            Text(p.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(p.description, style: TextStyle(color: Colors.grey.shade700, height: 1.4)),
            const SizedBox(height: 12),
            PriceText(price: p.price, originalPrice: p.originalPrice),
            const SizedBox(height: 20),
            Row(
              children: [
                _QtyButton(
                  icon: Icons.remove,
                  onTap: _qty > 1 ? () => setState(() => _qty--) : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('$_qty', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                _QtyButton(icon: Icons.add, onTap: () => setState(() => _qty++)),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => _addToCart(context),
                    child: Text(
                      '加入購物車・\$${p.price * _qty}',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addToCart(BuildContext context) async {
    // Like the real app: you need a store before ordering.
    if (context.read<StoreState>().selected == null) {
      await showStorePicker(context);
      if (!context.mounted || context.read<StoreState>().selected == null) return;
    }
    context.read<CartState>().add(widget.product, quantity: _qty);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(content: Text('已加入 ${widget.product.name} x$_qty')),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _QtyButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      onPressed: onTap,
      icon: Icon(icon),
      style: IconButton.styleFrom(side: const BorderSide(color: AppColors.primary)),
    );
  }
}
