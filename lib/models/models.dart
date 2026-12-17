import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final String description;
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.description = '',
  });
}

class Product {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final int price;
  final int? originalPrice;
  final String? tag;
  final IconData icon;
  final Color bgColor;

  const Product({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    this.tag,
    this.icon = Icons.lunch_dining,
    this.bgColor = const Color(0xFFFFF3D6),
  });
}

class Store {
  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final bool isOpen;
  const Store({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    this.isOpen = true,
  });
}

class CartItem {
  final Product product;
  int quantity;
  final String note;
  CartItem({required this.product, this.quantity = 1, this.note = ''});

  int get subtotal => product.price * quantity;
}

/// 活動公告, served by the backend at GET /api/announcements.
class Announcement {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

// ───────────── 會員 (from /api/me, /api/me/coupons, /api/me/orders) ─────────────

class Member {
  final int id;
  final String phone;
  final String name;
  final int points;

  const Member({required this.id, required this.phone, required this.name, required this.points});

  factory Member.fromJson(Map<String, dynamic> json) => Member(
        id: json['id'] as int,
        phone: json['phone'] as String,
        name: json['name'] as String,
        points: json['points'] as int,
      );
}

class Coupon {
  final int id;
  final String title;
  final int discount; // 元 off
  final int minSpend;
  final DateTime? expiresAt;
  final DateTime? usedAt;
  final bool usable; // server decides: not used and not expired

  const Coupon({
    required this.id,
    required this.title,
    required this.discount,
    required this.minSpend,
    this.expiresAt,
    this.usedAt,
    required this.usable,
  });

  /// Usable for a cart with this subtotal?
  bool appliesTo(int subtotal) => usable && subtotal >= minSpend;

  factory Coupon.fromJson(Map<String, dynamic> json) => Coupon(
        id: json['id'] as int,
        title: json['title'] as String,
        discount: json['discount'] as int,
        minSpend: json['minSpend'] as int,
        expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? ''),
        usedAt: DateTime.tryParse(json['usedAt'] as String? ?? ''),
        usable: json['usable'] as bool,
      );
}

class OrderLine {
  final String productId;
  final String name;
  final int price;
  final int quantity;

  const OrderLine({required this.productId, required this.name, required this.price, required this.quantity});

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
        productId: json['productId'] as String,
        name: json['name'] as String,
        price: json['price'] as int,
        quantity: json['quantity'] as int,
      );
}

/// A placed order (named MemberOrder to avoid clashing with other "Order" types).
class MemberOrder {
  final int id;
  final String? storeName;
  final int subtotal;
  final int discount;
  final int total;
  final int pointsEarned;
  final String? couponTitle;
  final DateTime createdAt;
  final List<OrderLine> items;

  const MemberOrder({
    required this.id,
    this.storeName,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.pointsEarned,
    this.couponTitle,
    required this.createdAt,
    required this.items,
  });

  factory MemberOrder.fromJson(Map<String, dynamic> json) => MemberOrder(
        id: json['id'] as int,
        storeName: json['storeName'] as String?,
        subtotal: json['subtotal'] as int,
        discount: json['discount'] as int,
        total: json['total'] as int,
        pointsEarned: json['pointsEarned'] as int,
        couponTitle: json['couponTitle'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        items: (json['items'] as List)
            .map((e) => OrderLine.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
