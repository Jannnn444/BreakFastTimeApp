import 'package:flutter/material.dart';
import '../main.dart';
import '../models/models.dart';

class ProductImage extends StatelessWidget {
  final Product product;
  final double size;
  const ProductImage({super.key, required this.product, this.size = 130});

  @override
  Widget build(BuildContext context) {
    // Swap the Icon for Image.network(product.imageUrl) once you have real images.
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: product.bgColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Center(child: Icon(product.icon, size: size * 0.5, color: Colors.brown.shade400)),
          if (product.tag != null)
            Positioned(
              left: 6,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.tagGreen,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  product.tag!,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PriceText extends StatelessWidget {
  final int price;
  final int? originalPrice;
  const PriceText({super.key, required this.price, this.originalPrice});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('$price', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        if (originalPrice != null) ...[
          const SizedBox(width: 10),
          Text(
            '$originalPrice',
            style: const TextStyle(
              fontSize: 18,
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.red,
              decorationThickness: 2,
            ),
          ),
        ],
      ],
    );
  }
}

class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  const ProductTile({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductImage(product: product),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  PriceText(price: product.price, originalPrice: product.originalPrice),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
