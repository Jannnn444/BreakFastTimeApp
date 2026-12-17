import 'package:flutter/material.dart';
import '../main.dart';

class MemberScreen extends StatelessWidget {
  const MemberScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('會員', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.person, color: Colors.white, size: 36),
                ),
                SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('訪客', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('點數：0 點'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...[
            (Icons.receipt_long, '歷史訂單'),
            (Icons.confirmation_number_outlined, '我的優惠券'),
            (Icons.qr_code, '會員條碼'),
            (Icons.settings_outlined, '設定'),
          ].map(
            (e) => Card(
              color: Colors.white,
              child: ListTile(
                leading: Icon(e.$1, color: AppColors.primary),
                title: Text(e.$2),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}
