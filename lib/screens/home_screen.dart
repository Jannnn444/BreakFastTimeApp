import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final news = context.watch<AnnouncementState>();

    return Scaffold(
      appBar: AppBar(title: const Text('首頁', style: TextStyle(fontWeight: FontWeight.bold))),
      body: RefreshIndicator(
        // Pull down to re-fetch announcements from the server.
        onRefresh: () => context.read<AnnouncementState>().load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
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
            ..._newsSection(context, news),
          ],
        ),
      ),
    );
  }

  List<Widget> _newsSection(BuildContext context, AnnouncementState news) {
    if (news.isLoading && news.items.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (news.error != null && news.items.isEmpty) {
      return [
        _InfoCard(
          icon: Icons.cloud_off,
          text: news.error!,
          action: TextButton(
            onPressed: () => context.read<AnnouncementState>().load(),
            child: const Text('重試'),
          ),
        ),
      ];
    }
    if (news.items.isEmpty) {
      return const [_InfoCard(icon: Icons.campaign_outlined, text: '目前沒有活動公告')];
    }
    return [for (final a in news.items) _AnnouncementCard(announcement: a)];
  }
}

class _AnnouncementCard extends StatelessWidget {
  final Announcement announcement;
  const _AnnouncementCard({required this.announcement});

  @override
  Widget build(BuildContext context) {
    final a = announcement;
    final d = a.createdAt.toLocal();
    final date = '${d.year}/${d.month}/${d.day}';
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: const Icon(Icons.campaign, color: AppColors.accent),
        title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(a.body, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Text(date, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
        onTap: () => showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(a.title),
            content: SingleChildScrollView(child: Text(a.body)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('關閉')),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;
  const _InfoCard({required this.icon, required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 36, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}
