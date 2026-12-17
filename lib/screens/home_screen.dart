import 'package:flutter/material.dart';
import '../main.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('首頁', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF7FB6F5)]),
            ),
            padding: const EdgeInsets.all(20),
            alignment: Alignment.bottomLeft,
            child: const Text(
              '早安！今天想吃什麼？',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          const Text('最新消息', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...List.generate(
            3,
            (i) => Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.campaign, color: AppColors.accent),
                title: Text('活動公告 ${i + 1}'),
                subtitle: const Text('限時優惠，詳情請見點餐頁'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
