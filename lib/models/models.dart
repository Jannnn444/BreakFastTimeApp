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
