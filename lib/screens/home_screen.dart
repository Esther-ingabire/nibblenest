import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/sample_data.dart';
import '../models/recipe.dart';
import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'budget_screen.dart';
import 'day_screen.dart';
import 'recipe_form_screen.dart';
import 'team_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    final missing = kitchen.dayMissingProtective;
    final used = kitchen.weeklyBudget == 0
        ? 0.0
        : (kitchen.plannedCost / kitchen.weeklyBudget).clamp(0, 1).toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            Expanded(child: Eyebrow(kitchen.kitchenName)),
            IconButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const TeamScreen()));
              },
              icon: const Icon(Icons.person_outline),
            ),
          ],
        ),
        const SectionTitle('This week'),
        const SizedBox(height: 6),
        Text('${kitchen.people} people  ·  ${kitchen.mealsFilled} meals'),
        const SizedBox(height: 18),
        SoftCard(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetScreen()));
          },
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: used.toDouble(),
                      strokeWidth: 7,
                      backgroundColor: const Color(0xFFF4DFD2),
                      color: AppColors.orange,
                    ),
                    Text('${(used * 100).round()}%', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Weekly budget', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${rwf(kitchen.plannedCost)} of ${rwf(kitchen.weeklyBudget)}'),
                    const SizedBox(height: 4),
                    const Text(
                      'View budget →',
                      style: TextStyle(color: AppColors.orangeDark, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SoftCard(
          onTap: () => kitchen.setTab(1),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Balance check', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${kitchen.readyDays} of 7 days ready'),
                  ],
                ),
              ),
              const Text(
                'Open week',
                style: TextStyle(color: AppColors.orangeDark, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        if (missing != null) ...[
          const SizedBox(height: 12),
          SoftCard(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DayScreen(day: missing)),
              );
            },
            child: Text(
              'Add a protective food on $missing →',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(child: SectionTitle('Recipes')),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RecipeFormScreen()),
                );
              },
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        for (final recipe in kitchen.recipes)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(recipe.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(recipe.groups.map((group) => group.label).join(' · ')),
            trailing: Text(rwf(recipe.pricePerPerson)),
          ),
        const SizedBox(height: 8),
        Text(weekLabel, style: const TextStyle(color: AppColors.muted)),
      ],
    );
  }
}
