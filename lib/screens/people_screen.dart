import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(backgroundColor: AppColors.paper, title: const Text('People')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('How many people?'),
            const SizedBox(height: 8),
            const Text('Rice and every other ingredient scale from this number.'),
            const SizedBox(height: 28),
            Row(
              children: [
                IconButton.filled(
                  onPressed: () => kitchen.setPeople(kitchen.people - 1),
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Text(
                    '${kitchen.people}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton.filled(
                  onPressed: () => kitchen.setPeople(kitchen.people + 1),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const Spacer(),
            PrimaryButton(
              label: 'Update',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
