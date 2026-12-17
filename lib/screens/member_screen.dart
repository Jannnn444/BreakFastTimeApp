import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../state/member_state.dart';
import 'coupons_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';

class MemberScreen extends StatelessWidget {
  const MemberScreen({super.key});

  /// Opens a member-only page, asking to log in first if needed.
  static Future<void> openMemberPage(BuildContext context, Widget page) async {
    final members = context.read<MemberState>();
    if (!members.isLoggedIn) {
      final ok = await Navigator.push<bool>(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      if (ok != true || !context.mounted) return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final members = context.watch<MemberState>();

    return Scaffold(
      appBar: AppBar(title: const Text('會員', style: TextStyle(fontWeight: FontWeight.bold))),
      body: RefreshIndicator(
        onRefresh: members.refresh,
        child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const _MemberHeader(),
          if (members.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(members.error!,
                  textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 16),
          _MenuRow(
            icon: Icons.receipt_long,
            title: '歷史訂單',
            badge: members.isLoggedIn ? '${members.orders.length} 筆' : null,
            onTap: () => openMemberPage(context, const OrdersScreen()),
          ),
          _MenuRow(
            icon: Icons.confirmation_number_outlined,
            title: '我的優惠券',
            badge: members.isLoggedIn ? '${members.usableCoupons.length} 張可用' : null,
            onTap: () => openMemberPage(context, const CouponsScreen()),
          ),
          _MenuRow(
            icon: Icons.qr_code,
            title: '會員條碼',
            onTap: () => openMemberPage(context, const _MemberCodeScreen()),
          ),
          if (members.isLoggedIn)
            _MenuRow(
              icon: Icons.logout,
              title: '登出',
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('確定要登出嗎？'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('取消')),
                      TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('登出')),
                    ],
                  ),
                );
                if (ok == true && context.mounted) context.read<MemberState>().logout();
              },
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
      ),
    );
  }

  /// (question, answer) — edit freely; could also come from the backend later.
  static const _faqs = <(String, String)>[
    ('如何選擇取餐門市？', '在點餐頁上方點選「請選擇門市」，即可從清單中挑選離你最近的門市。'),
    ('可以修改或取消已送出的訂單嗎？', '訂單送出後門市即開始製作，如需取消請盡快聯繫門市，製作中的餐點恕無法取消。'),
    ('會員點數怎麼累積？', '登入會員後結帳，每消費 50 元（折扣後金額）累積 1 點，可在會員頁查看目前點數。'),
    ('有哪些付款方式？', '目前支援信用卡、Apple Pay 與門市現場付款。'),
    ('優惠券可以和其他活動一起使用嗎？', '每筆訂單限用一張優惠券，且不得與其他優惠活動合併使用，詳情以優惠券說明為準。'),
    ('餐點過敏原資訊在哪裡查看？', '點選商品進入詳細頁即可查看主要過敏原，如有疑問請洽門市人員。'),
  ];
}

/// Top card: guest → 登入/註冊 buttons; member → name, phone, points.
class _MemberHeader extends StatelessWidget {
  const _MemberHeader();

  @override
  Widget build(BuildContext context) {
    final members = context.watch<MemberState>();
    final m = members.member;

    Widget body;
    if (members.isRestoring) {
      body = const SizedBox(height: 72, child: Center(child: CircularProgressIndicator()));
    } else if (m == null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.grey,
                child: Icon(Icons.person, color: Colors.white, size: 36),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('訪客', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('消費累積點數、領取優惠券'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                  child: const Text('登入'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen(startWithRegister: true))),
                  child: const Text('註冊會員'),
                ),
              ),
            ],
          ),
        ],
      );
    } else {
      body = Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.primary,
            child: Text(m.name.characters.first,
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(_maskPhone(m.phone), style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          ),
          Column(
            children: [
              Text('${m.points}',
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w900, color: AppColors.accent)),
              Text('點數', style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: body,
    );
  }

  /// 0912345678 → 0912-***-678
  static String _maskPhone(String p) =>
      p.length == 10 ? '${p.substring(0, 4)}-***-${p.substring(7)}' : p;
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? badge;
  final VoidCallback onTap;
  const _MenuRow({required this.icon, required this.title, this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge != null) Text(badge!, style: TextStyle(color: Colors.grey.shade600)),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

/// Shows the member's phone number large, for the cashier to look up.
/// (A real barcode would need a barcode package — left simple on purpose.)
class _MemberCodeScreen extends StatelessWidget {
  const _MemberCodeScreen();

  @override
  Widget build(BuildContext context) {
    final m = context.watch<MemberState>().member;
    return Scaffold(
      appBar: AppBar(title: const Text('會員條碼', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Center(
        child: m == null
            ? const Text('請先登入')
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.qr_code_2, size: 180, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(m.phone,
                      style: const TextStyle(
                          fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 4)),
                  const SizedBox(height: 8),
                  Text('結帳時出示給店員，即可累積點數', style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
      ),
    );
  }
}
