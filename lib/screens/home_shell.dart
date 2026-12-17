import 'package:flutter/material.dart';
import '../main.dart';
import 'home_screen.dart';
import 'menu_screen.dart';
import 'member_screen.dart';

/// Bottom navigation: 首頁 / 點餐 (raised center button) / 會員
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 1; // open on 點餐 like the reference

  final _pages = const [HomeScreen(), MenuScreen(), MemberScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: 72,
        height: 72,
        child: FloatingActionButton(
          heroTag: 'order-fab',
          shape: const CircleBorder(),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 6,
          onPressed: () => setState(() => _index = 1),
          child: const Icon(Icons.add, size: 40),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        surfaceTintColor: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        height: 72,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home,
              label: '首頁',
              selected: _index == 0,
              onTap: () => setState(() => _index = 0),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _index = 1),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      '點餐',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _index == 1 ? AppColors.primary : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _NavItem(
              icon: Icons.person,
              label: '會員',
              selected: _index == 2,
              onTap: () => setState(() => _index = 2),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : Colors.black87;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: color)),
          ],
        ),
      ),
    );
  }
}
