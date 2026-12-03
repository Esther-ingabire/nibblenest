import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class LeftoversScreen extends StatelessWidget {
  const LeftoversScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    const names = ['Rice', 'Beans', 'Milk'];
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(backgroundColor: AppColors.paper, title: const Text('Leftovers')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Eyebrow('Smart shopping'),
          const SectionTitle('Use what you have'),
          const SizedBox(height: 8),
          const Text('These amounts reduce your next list.'),
          const SizedBox(height: 8),
          const Text('Still in the kitchen. Update what is already available.'),
          const SizedBox(height: 16),
          for (final name in names)
            _LeftoverRow(
              name: name,
              unit: name == 'Milk' ? 'L' : 'kg',
              amount: kitchen.leftovers[name] ?? 0,
            ),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Save', onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

class _LeftoverRow extends StatelessWidget {
  const _LeftoverRow({required this.name, required this.unit, required this.amount});

  final String name;
  final String unit;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final kitchen = context.read<KitchenState>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SoftCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text('${amount.toStringAsFixed(1)} $unit available now'),
                ],
              ),
            ),
            IconButton(
              onPressed: () => kitchen.setLeftover(name, amount - 1),
              icon: const Icon(Icons.remove),
            ),
            IconButton(
              onPressed: () => kitchen.setLeftover(name, amount + 1),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}
