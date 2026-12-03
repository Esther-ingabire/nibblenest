import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'recipe_form_screen.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    final recipe = kitchen.recipeNamed(name);
    if (recipe == null) {
      return const Scaffold(body: Center(child: Text('That recipe was removed.')));
    }
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        title: Text(recipe.name),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RecipeFormScreen(existingName: recipe.name),
                ),
              );
            },
            child: const Text('Edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: recipe.imageUrl == null
                ? Container(
                    height: 180,
                    color: const Color(0xFFFFE3D2),
                    child: const Icon(Icons.restaurant, size: 48, color: AppColors.orange),
                  )
                : Image.network(
                    recipe.imageUrl!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      height: 180,
                      color: const Color(0xFFFFE3D2),
                      child: const Icon(Icons.restaurant, color: AppColors.orange),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Text(rwf(recipe.pricePerPerson), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const Text('Per person'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [for (final group in recipe.groups) Chip(label: Text(group.label))],
          ),
          const SizedBox(height: 16),
          const Text('Ingredients', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final item in recipe.ingredients)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.name),
              subtitle: Text(item.group.label),
              trailing: Text('${item.amount.toStringAsFixed(item.amount == item.amount.roundToDouble() ? 0 : 1)} ${item.unit}'),
            ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Add to a day',
            onPressed: () {
              context.read<KitchenState>().setTab(1);
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }
}
