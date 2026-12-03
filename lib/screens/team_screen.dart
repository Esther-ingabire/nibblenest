import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'invite_screen.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(backgroundColor: AppColors.paper, title: const Text('Your team')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Eyebrow(kitchen.kitchenName),
          const SectionTitle('Shared kitchen'),
          const SizedBox(height: 8),
          Text('${kitchen.members.length} members'),
          const SizedBox(height: 16),
          SoftCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kitchen code', style: TextStyle(fontWeight: FontWeight.w800)),
                      Text(kitchen.code, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => copyText(context, kitchen.code),
                  child: const Text('Copy'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('People in this kitchen', style: TextStyle(fontWeight: FontWeight.w800)),
          const Text('Everyone has a clear role.'),
          const SizedBox(height: 8),
          for (final member in kitchen.members)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFFFE3D2),
                child: Text(member.initial, style: const TextStyle(color: AppColors.brown)),
              ),
              title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(member.roleLabel),
            ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Invite',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const InviteScreen()));
            },
          ),
          TextButton(
            onPressed: () => context.read<KitchenState>().signOut(),
            child: const Text('Sign out', style: TextStyle(color: AppColors.orangeDark)),
          ),
        ],
      ),
    );
  }
}
