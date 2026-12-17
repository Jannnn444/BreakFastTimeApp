import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/models.dart';
import '../state/member_state.dart';

String formatDate(DateTime d) {
  final l = d.toLocal();
  return '${l.year}/${l.month}/${l.day}';
}

class CouponsScreen extends StatelessWidget {
  const CouponsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final members = context.watch<MemberState>();
    final coupons = members.coupons;

    return Scaffold(
      appBar: AppBar(title: const Text('我的優惠券', style: TextStyle(fontWeight: FontWeight.bold))),
      body: RefreshIndicator(
        onRefresh: members.refresh,
        child: coupons.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  _Empty(icon: Icons.confirmation_number_outlined, text: '目前沒有優惠券'),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: coupons.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => CouponCard(coupon: coupons[i]),
              ),
      ),
    );
  }
}

/// Ticket-style coupon card; greyed out when used or expired.
class CouponCard extends StatelessWidget {
  final Coupon coupon;
  const CouponCard({super.key, required this.coupon});

  @override
  Widget build(BuildContext context) {
    final c = coupon;
    final color = c.usable ? AppColors.accent : Colors.grey;
    final status = c.usedAt != null ? '已使用' : (c.usable ? null : '已過期');

    return Opacity(
      opacity: c.usable ? 1 : 0.55,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 96,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(15)),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('折', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                    Text('\$${c.discount}',
                        style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(c.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(c.minSpend > 0 ? '滿 \$${c.minSpend} 可使用' : '無最低消費',
                          style: TextStyle(color: Colors.grey.shade600)),
                      Text(c.expiresAt != null ? '有效期限至 ${formatDate(c.expiresAt!)}' : '無使用期限',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                    ],
                  ),
                ),
              ),
              if (status != null)
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Center(
                    child: Text(status,
                        style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Empty({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 72, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        Text(text, style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
      ],
    );
  }
}
