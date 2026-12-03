import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/sample_data.dart';
import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'day_screen.dart';
import 'fill_week_screen.dart';
import 'people_screen.dart';

class WeekScreen extends StatelessWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Eyebrow(weekLabel),
        const SectionTitle('Week plan'),
        const SizedBox(height: 8),
        Text('${kitchen.people} people'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PeopleScreen()),
                  );
                },
                child: const Text('How many people?'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.orange),
                onPressed: () {
                  kitchen.beginFill();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FillWeekScreen()),
                  );
                },
                child: const Text('Fill empty days'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final day in days)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.line),
            ),
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DayScreen(day: day)),
                );
              },
              title: Text(day, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(_summary(kitchen, day)),
              trailing: Text(
                kitchen.dayIsReady(day) ? 'Balanced' : 'Needs food',
                style: TextStyle(
                  color: kitchen.dayIsReady(day) ? const Color(0xFF2F6B4F) : AppColors.orangeDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _summary(KitchenState kitchen, String day) {
    final names = [
      for (final slot in slots)
        if (kitchen.week[day]![slot] != null) kitchen.week[day]![slot]!,
    ];
    if (names.isEmpty) return 'No meals yet';
    return names.join(' · ');
  }
}
