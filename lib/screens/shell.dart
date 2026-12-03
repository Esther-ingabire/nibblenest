import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'list_screen.dart';
import 'recipes_screen.dart';
import 'week_screen.dart';

class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<KitchenState>().tab;
    final pages = const [HomeScreen(), WeekScreen(), RecipesScreen(), ListScreen()];
    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: const NibbleBar(),
    );
  }
}
