import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SpendScreen extends StatefulWidget {
  const SpendScreen({super.key});

  @override
  State<SpendScreen> createState() => _SpendScreenState();
}

class _SpendScreenState extends State<SpendScreen> {
  late final TextEditingController _paid;

  @override
  void initState() {
    super.initState();
    final current = context.read<KitchenState>().actualSpend;
    _paid = TextEditingController(text: current == null ? '' : '$current');
  }

  @override
  void dispose() {
    _paid.dispose();
    super.dispose();
  }

  void _save() {
    final amount = int.tryParse(_paid.text.trim());
    if (amount == null || amount < 0) {
      showNote(context, 'Enter the amount you paid, in RWF.');
      return;
    }
    context.read<KitchenState>().setActualSpend(amount);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    final paid = int.tryParse(_paid.text.trim());
    final difference = paid == null ? null : paid - kitchen.plannedCost;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(backgroundColor: AppColors.paper, title: const Text('Actual spend')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Eyebrow('After shopping'),
          const SectionTitle('Compare what you planned with what you paid.'),
          const SizedBox(height: 16),
          const Text('Total paid', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _paid,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(prefixText: 'RWF '),
          ),
          const SizedBox(height: 16),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Planned  ${rwf(kitchen.plannedCost)}'),
                const SizedBox(height: 6),
                Text('Actual  ${paid == null ? '—' : rwf(paid)}'),
                const SizedBox(height: 6),
                Text(
                  difference == null
                      ? 'Compared with plan'
                      : difference > 0
                          ? 'Over plan by ${rwf(difference)}'
                          : 'Under plan by ${rwf(difference.abs())}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Save', onPressed: _save),
        ],
      ),
    );
  }
}
