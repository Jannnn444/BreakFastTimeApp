import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/mock_data.dart';
import '../main.dart';
import '../state/app_state.dart';

Future<void> showStorePicker(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => const _StorePickerSheet(),
  );
}

class _StorePickerSheet extends StatelessWidget {
  const _StorePickerSheet();

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<StoreState>().selected;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (context, controller) => Column(
        children: [
          const Text('選擇門市', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              controller: controller,
              itemCount: MockData.stores.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final s = MockData.stores[i];
                final isSelected = selected?.id == s.id;
                return ListTile(
                  enabled: s.isOpen,
                  leading: Icon(
                    Icons.storefront,
                    color: isSelected ? AppColors.primary : Colors.grey,
                  ),
                  title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${s.address}\n${s.distanceKm} km${s.isOpen ? '' : '・休息中'}'),
                  isThreeLine: true,
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () {
                    context.read<StoreState>().select(s);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
