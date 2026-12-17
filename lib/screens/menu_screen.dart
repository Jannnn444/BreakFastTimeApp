import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/mock_data.dart';
import '../main.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/category_bar.dart';
import '../widgets/product_tile.dart';
import '../widgets/store_picker_sheet.dart';
import 'cart_screen.dart';
import 'product_detail_sheet.dart';
import 'search_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _categoryId = MockData.categories.first.id;

  /// One key per section title, so tapping a category can scroll to it.
  final _sectionKeys = {
    for (final c in MockData.categories) c.id: GlobalKey(),
  };

  List<Product> _productsOf(String categoryId) =>
      MockData.products.where((p) => p.categoryId == categoryId).toList();

  void _jumpTo(String categoryId) {
    setState(() => _categoryId = categoryId);
    final ctx = _sectionKeys[categoryId]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreState>().selected;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        leadingWidth: 96,
        leading: const _Logo(),
        centerTitle: true,
        title: TextButton.icon(
          onPressed: () => showStorePicker(context),
          icon: const Icon(Icons.location_on_outlined, color: AppColors.primary),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  store?.name ?? '請選擇門市',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: CategoryBar(
                  categories: MockData.categories,
                  selectedId: _categoryId,
                  onSelected: _jumpTo,
                ),
              ),
              const SliverToBoxAdapter(child: _PromoBanner()),
              // Every category as its own section: big title + tagline + its products.
              // Built as one Column (not lazily) so every section key always has a
              // context to scroll to — fine for a menu of this size.
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    for (final c in MockData.categories)
                      _CategorySection(
                        key: _sectionKeys[c.id],
                        category: c,
                        products: _productsOf(c.id),
                      ),
                  ],
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Center(child: _CartButton()),
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final Category category;
  final List<Product> products;

  const _CategorySection({
    super.key,
    required this.category,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.name,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              if (category.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  category.description,
                  style: TextStyle(fontSize: 15, color: Colors.grey.shade500),
                ),
              ],
            ],
          ),
        ),
        for (var i = 0; i < products.length; i++) ...[
          if (i > 0) const Divider(indent: 24, endIndent: 24),
          ProductTile(
            product: products[i],
            onTap: () => showProductDetail(context, products[i]),
          ),
        ],
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Demo', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accent)),
          Text(
            'NOW',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              color: AppColors.primary,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AspectRatio(
        aspectRatio: 3.3,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFD9583B), Color(0xFFC94A33), Color(0xFFF2C98A)],
              stops: [0, 0.7, 1],
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: const Row(
            children: [
              Expanded(
                child: Text(
                  '早安，\n泰奶時光',
                  style: TextStyle(
                    color: Color(0xFFFFE3B0),
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
              ),
              Icon(Icons.emoji_food_beverage, size: 56, color: Color(0xFFFFE3B0)),
              SizedBox(width: 8),
              Icon(Icons.bakery_dining, size: 56, color: Color(0xFFFFE3B0)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton();

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartState, int>((c) => c.totalCount);
    return Material(
      color: AppColors.primary,
      elevation: 6,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.shopping_cart_outlined, color: Colors.white),
              const SizedBox(width: 10),
              Text(
                '檢視購物車・$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
