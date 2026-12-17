import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../widgets/product_tile.dart';
import 'product_detail_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final List<Product> results = _query.isEmpty
        ? const <Product>[]
        : MockData.products.where((p) => p.name.contains(_query)).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: '搜尋餐點', border: InputBorder.none),
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
      ),
      body: ListView.builder(
        itemCount: results.length,
        itemBuilder: (context, i) => ProductTile(
          product: results[i],
          onTap: () => showProductDetail(context, results[i]),
        ),
      ),
    );
  }
}
