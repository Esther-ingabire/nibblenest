import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../state/kitchen_state.dart';
import '../theme.dart';

class ChooseRecipeScreen extends StatelessWidget {
  const ChooseRecipeScreen({super.key, required this.day, required this.slot});

  final String day;
  final String slot;

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        title: Text('Add to $day ${slot.toLowerCase()}'),
      ),
      body: ListView(
        children: [
          for (final recipe in kitchen.recipes)
            ListTile(
              title: Text(recipe.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(recipe.groups.map((group) => group.label).join(' · ')),
              trailing: const Icon(Icons.add),
              onTap: () {
                kitchen.setMeal(day, slot, recipe.name);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}
