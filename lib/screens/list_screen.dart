import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'budget_screen.dart';
import 'item_screen.dart';
import 'leftovers_screen.dart';

class ListScreen extends StatelessWidget {
  const ListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    final items = kitchen.shopping.where((item) => item.toBuy > 0).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            const Expanded(child: SectionTitle('Shopping list')),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LeftoversScreen()),
                );
              },
              child: const Text('Leftovers'),
            ),
          ],
        ),
        Text('Weekly shopping  ·  ${items.length} to buy'),
        const SizedBox(height: 6),
        Text('Quantities scaled for ${kitchen.people} people.'),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const SoftCard(
            child: Text('Already covered by your leftovers.'),
          ),
        for (final item in items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('To buy'),
            trailing: Text('${item.toBuy.toStringAsFixed(1)} ${item.unit}'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ItemScreen(name: item.name)),
              );
            },
          ),
        const SizedBox(height: 16),
        SoftCard(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetScreen()));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Planned total', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(rwf(kitchen.plannedCost)),
              const SizedBox(height: 4),
              const Text(
                'See budget →',
                style: TextStyle(color: AppColors.orangeDark, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
