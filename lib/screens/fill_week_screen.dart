import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/sample_data.dart';
import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class FillWeekScreen extends StatelessWidget {
  const FillWeekScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    final draft = kitchen.fillDraft;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        title: const Text('Fill the week'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            kitchen.cancelFill();
            Navigator.pop(context);
          },
        ),
      ),
      body: draft == null
          ? const Center(child: Text('Nothing to suggest.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                const Text('Uses only your recipes.'),
                const SizedBox(height: 8),
                Text(
                  '${kitchen.readyDaysOf(draft)} of 7 days balanced',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  kitchen.costOf(draft) <= kitchen.weeklyBudget
                      ? 'Within budget  ·  ${rwf(kitchen.costOf(draft))}'
                      : 'Over budget  ·  ${rwf(kitchen.costOf(draft))}',
                ),
                const SizedBox(height: 16),
                for (final day in days)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      '$day  ·  ${slots.map((slot) => draft[day]![slot] ?? 'Empty').join(', ')}',
                    ),
                  ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Save week',
                  onPressed: () {
                    kitchen.saveFill();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
    );
  }
}
