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
          const SizedBox(height: 24),
          const Text('常見問題 Q&A', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          for (final f in _faqs)
            Card(
              color: Colors.white,
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                leading: const Icon(Icons.help_outline, color: AppColors.primary),
                title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                shape: const Border(),
                collapsedShape: const Border(),
                childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                expandedAlignment: Alignment.centerLeft,
                children: [
                  Text(f.$2, style: TextStyle(fontSize: 15, color: Colors.grey.shade700, height: 1.5)),
                ],
              ),
            ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  /// (question, answer) — edit freely; could also come from the backend later.
  static const _faqs = <(String, String)>[
    ('如何選擇取餐門市？', '在點餐頁上方點選「請選擇門市」，即可從清單中挑選離你最近的門市。'),
    ('可以修改或取消已送出的訂單嗎？', '訂單送出後門市即開始製作，如需取消請盡快聯繫門市，製作中的餐點恕無法取消。'),
    ('會員點數怎麼累積？', '每消費 50 元累積 1 點，點數可於下次消費時折抵，有效期限為一年。'),
    ('有哪些付款方式？', '目前支援信用卡、Apple Pay 與門市現場付款。'),
    ('優惠券可以和其他活動一起使用嗎？', '每筆訂單限用一張優惠券，且不得與其他優惠活動合併使用，詳情以優惠券說明為準。'),
    ('餐點過敏原資訊在哪裡查看？', '點選商品進入詳細頁即可查看主要過敏原，如有疑問請洽門市人員。'),
  ];
}
