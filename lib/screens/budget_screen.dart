import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'spend_screen.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    final planned = kitchen.plannedCost;
    final limit = kitchen.weeklyBudget;
    final ratio = limit == 0 ? 0.0 : planned / limit;
    final over = planned > limit;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        title: const Text('Budget'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text('Money check'),
          const SectionTitle('Keep the whole week within reach.'),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 140,
              height: 140,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: ratio.clamp(0, 1).toDouble(),
                    strokeWidth: 10,
                    backgroundColor: const Color(0xFFF4DFD2),
                    color: over ? const Color(0xFFA73E16) : AppColors.orange,
                  ),
                  Text(
                    '${(ratio * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              over ? 'Over budget' : 'Still available',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 18),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Planned  ${rwf(planned)}'),
                const SizedBox(height: 6),
                Text('Weekly limit  ${rwf(limit)}'),
                const SizedBox(height: 6),
                Text('Plan used  ${(ratio * 100).round()}%'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Record actual spend',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SpendScreen()));
            },
          ),
        ],
      ),
    );
  }
}
