import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ItemScreen extends StatelessWidget {
  const ItemScreen({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    ShopItem? item;
    for (final candidate in kitchen.shopping) {
      if (candidate.name == name) item = candidate;
    }
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(backgroundColor: AppColors.paper, title: Text(name)),
      body: item == null
          ? const Center(child: Text('This item is no longer on the list.'))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Eyebrow('To buy'),
                Text(
                  '${item.toBuy.toStringAsFixed(1)} ${item.unit}',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Week needs  ${item.needed.toStringAsFixed(1)} ${item.unit}'),
                      const SizedBox(height: 6),
                      Text('Already in kitchen  ${item.already.toStringAsFixed(1)} ${item.unit}'),
                      const SizedBox(height: 6),
                      Text('To buy  ${item.toBuy.toStringAsFixed(1)} ${item.unit}'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Used by planned meals', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                for (final use in item.usedBy)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(use),
                  ),
              ],
            ),
    );
  }
}
