import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/sample_data.dart';
import '../models/recipe.dart';
import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'choose_recipe_screen.dart';

class DayScreen extends StatelessWidget {
  const DayScreen({super.key, required this.day});

  final String day;

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    final chosen = slots.where((slot) => kitchen.week[day]![slot] != null).length;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        title: Text(day),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            kitchen.dayIsReady(day) ? 'This day is balanced' : 'Add a fruit or vegetable',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text('Today’s meals  ·  $chosen of 3 meals chosen'),
          const SizedBox(height: 16),
          for (final slot in slots) _MealCard(day: day, slot: slot),
        ],
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.day, required this.slot});

  final String day;
  final String slot;

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    final name = kitchen.week[day]![slot];
    final recipe = kitchen.recipeNamed(name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(slot, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              recipe?.name ?? 'Empty',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            if (recipe != null) ...[
              const SizedBox(height: 4),
              Text(rwf(recipe.pricePerPerson)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: [
                  for (final group in recipe.groups) Chip(label: Text(group.label)),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChooseRecipeScreen(day: day, slot: slot),
                    ),
                  );
                },
                child: Text(recipe == null ? 'Add here' : 'Change →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
