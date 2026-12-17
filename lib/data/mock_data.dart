import 'package:flutter/material.dart';
import '../models/models.dart';

/// Replace this file with API calls later (e.g. a Repository using http/dio).
class MockData {
  static const categories = <Category>[
    Category(id: 'new', name: '人氣新品', icon: Icons.local_fire_department, color: Color(0xFFFF9800),
        description: '一口帶你直飛泰國！用最道地的風味，喚醒你的美好一天。'),
    Category(id: 'tea', name: '泰奶聯名系列', icon: Icons.emoji_food_beverage, color: Color(0xFFE57373),
        description: '濃郁泰奶香，每一口都是曼谷街頭的甜蜜滋味。'),
    Category(id: 'burger', name: '漢堡系列', icon: Icons.lunch_dining, color: Color(0xFF8D6E63),
        description: '現點現做，多汁肉排配上鬆軟麵包，飽足一整天。'),
    Category(id: 'donut', name: '甜甜圈系列', icon: Icons.donut_large, color: Color(0xFFBA68C8),
        description: '綿密生乳內餡，下午茶的療癒甜點時光。'),
    Category(id: 'drink', name: '飲品', icon: Icons.local_cafe, color: Color(0xFF4FC3F7),
        description: '從古早味紅茶到特調飲品，陪你解渴消暑。'),
  ];

  static const products = <Product>[
    Product(
      id: 'p1', categoryId: 'new',
      name: '泰奶炸雞酸種漢堡組',
      description: '含炸雞酸種漢堡+三角薯餅/3塊+中杯紅茶+聯名保溫袋｜飲料杯款式隨機，恕不挑選',
      price: 185, originalPrice: 205, tag: '濃厚泰奶香',
      icon: Icons.lunch_dining,
    ),
    Product(
      id: 'p2', categoryId: 'new',
      name: '泰奶乳酪貝果組',
      description: '含泰奶乳酪貝果+麥克雞塊/4塊+中杯紅茶+聯名保溫袋｜飲料杯款式隨機',
      price: 165, originalPrice: 180, tag: '濃厚泰奶香',
      icon: Icons.bakery_dining,
    ),
    Product(
      id: 'p3', categoryId: 'tea',
      name: '泰式奶茶 (大)', description: '道地泰式風味，濃郁香甜',
      price: 65, icon: Icons.emoji_food_beverage, bgColor: Color(0xFFFFE0CC),
    ),
    Product(
      id: 'p4', categoryId: 'tea',
      name: '泰奶鮮奶拿鐵', description: '泰奶與鮮奶的完美比例',
      price: 75, tag: '期間限定', icon: Icons.local_drink, bgColor: Color(0xFFFFE0CC),
    ),
    Product(
      id: 'p5', categoryId: 'burger',
      name: '經典牛肉起司堡', description: '厚切牛肉排、切達起司、生菜番茄',
      price: 95, icon: Icons.lunch_dining,
    ),
    Product(
      id: 'p6', categoryId: 'burger',
      name: '卡拉雞腿堡', description: '酥脆去骨雞腿排，搭配特製醬',
      price: 85, icon: Icons.lunch_dining,
    ),
    Product(
      id: 'p7', categoryId: 'donut',
      name: '生甜甜圈 – 莓果', description: '綿密生乳餡，酸甜莓果醬',
      price: 55, icon: Icons.donut_small, bgColor: Color(0xFFF3E5F5),
    ),
    Product(
      id: 'p8', categoryId: 'donut',
      name: '生甜甜圈 – 卡士達', description: '香草卡士達內餡',
      price: 50, icon: Icons.donut_small, bgColor: Color(0xFFF3E5F5),
    ),
    Product(
      id: 'p9', categoryId: 'drink',
      name: '紅茶 (中)', description: '古早味紅茶', price: 25,
      icon: Icons.local_cafe, bgColor: Color(0xFFE1F5FE),
    ),
  ];

  static const stores = <Store>[
    Store(id: 's1', name: '士林中正店', address: '台北市士林區中正路 100 號', distanceKm: 0.4),
    Store(id: 's2', name: '天母德行店', address: '台北市士林區德行東路 50 號', distanceKm: 1.8),
    Store(id: 's3', name: '劍潭捷運店', address: '台北市士林區中山北路五段 1 號', distanceKm: 2.3),
    Store(id: 's4', name: '北投光明店', address: '台北市北投區光明路 200 號', distanceKm: 4.1, isOpen: false),
  ];
}
