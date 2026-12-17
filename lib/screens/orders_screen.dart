import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/models.dart';
import '../state/member_state.dart';
import 'coupons_screen.dart' show formatDate;

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final members = context.watch<MemberState>();
    final orders = members.orders;

    return Scaffold(
      appBar: AppBar(title: const Text('歷史訂單', style: TextStyle(fontWeight: FontWeight.bold))),
      body: RefreshIndicator(
        onRefresh: members.refresh,
        child: orders.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 120),
                  Icon(Icons.receipt_long, size: 72, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text('還沒有訂單', textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _OrderCard(order: orders[i]),
              ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final MemberOrder order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final o = order;
    final t = o.createdAt.toLocal();
    final time = '${formatDate(t)} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final grey = TextStyle(color: Colors.grey.shade600);

    return Card(
      color: Colors.white,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('訂單 #${o.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Spacer(),
                Text(time, style: grey),
              ],
            ),
            const SizedBox(height: 4),
            Text(o.storeName ?? '未選擇門市', style: grey),
            const Divider(height: 20),
            for (final i in o.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text('${i.name} × ${i.quantity}')),
                    Text('\$${i.price * i.quantity}'),
                  ],
                ),
              ),
            if (o.discount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  children: [
                    Expanded(child: Text(o.couponTitle ?? '優惠券', style: const TextStyle(color: AppColors.accent))),
                    Text('-\$${o.discount}', style: const TextStyle(color: AppColors.accent)),
                  ],
                ),
              ),
            const Divider(height: 20),
            Row(
              children: [
                Text('+${o.pointsEarned} 點', style: const TextStyle(color: AppColors.primary)),
                const Spacer(),
                Text('合計 \$${o.total}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
