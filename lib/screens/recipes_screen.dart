import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'recipe_detail_screen.dart';
import 'recipe_form_screen.dart';

String _filterLabel(String choice) {
  switch (choice) {
    case 'energy':
      return 'Energy';
    case 'body':
      return 'Body-building';
    case 'protective':
      return 'Protective';
    default:
      return 'All';
  }
}

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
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
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final choice in const ['all', 'energy', 'body', 'protective'])
              ChoiceChip(
                label: Text(_filterLabel(choice)),
                selected: kitchen.recipeFilter == choice,
                onSelected: (_) => context.read<KitchenState>().setRecipeFilter(choice),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (kitchen.recipes.isEmpty)
          const Text('No recipes yet. Tap + to add one.')
        else if (kitchen.visibleRecipes.isEmpty)
          const Text('Nothing matches this filter.'),
        for (final recipe in kitchen.visibleRecipes)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFFFE3D2),
              backgroundImage: recipe.imageUrl == null ? null : NetworkImage(recipe.imageUrl!),
              child: recipe.imageUrl == null
                  ? const Icon(Icons.restaurant, color: AppColors.orange)
                  : null,
            ),
            title: Text(recipe.name, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text('${rwf(recipe.pricePerPerson)} / person'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => RecipeDetailScreen(name: recipe.name)),
              );
            },
          ),
      ],
    );
  }
}
