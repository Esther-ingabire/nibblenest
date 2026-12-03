import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/member.dart';
import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class InviteScreen extends StatefulWidget {
  const InviteScreen({super.key});

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  final _email = TextEditingController();
  MemberRole _role = MemberRole.cook;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (!_email.text.contains('@')) {
      showNote(context, 'Enter an email address.');
      return;
    }
    context.read<KitchenState>().invite(_email.text.trim(), _role);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(backgroundColor: AppColors.paper, title: const Text('Invite someone')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Eyebrow('Grow your team'),
          const SectionTitle('Choose what they can help with.'),
          const SizedBox(height: 16),
          const Text('Email address', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'cook@example.com'),
          ),
          const SizedBox(height: 16),
          const Text('Choose a role', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          _RoleTile(
            letter: 'C',
            title: 'Cook',
            subtitle: 'Shop and cook',
            selected: _role == MemberRole.cook,
            onTap: () => setState(() => _role = MemberRole.cook),
          ),
          _RoleTile(
            letter: 'P',
            title: 'Planner',
            subtitle: 'Plan the week',
            selected: _role == MemberRole.planner,
            onTap: () => setState(() => _role = MemberRole.planner),
          ),
          _RoleTile(
            letter: 'M',
            title: 'Manager',
            subtitle: 'Full access',
            selected: _role == MemberRole.manager,
            onTap: () => setState(() => _role = MemberRole.manager),
          ),
          const SizedBox(height: 8),
          Text('Inviting as ${_label(_role)}'),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Send invite', onPressed: _send),
        ],
      ),
    );
  }
}

String _label(MemberRole role) {
  switch (role) {
    case MemberRole.cook:
      return 'Cook';
    case MemberRole.planner:
      return 'Planner';
    case MemberRole.manager:
      return 'Manager';
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.letter,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SoftCard(
        onTap: onTap,
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: selected ? AppColors.orange : const Color(0xFFFFE3D2),
              child: Text(letter, style: TextStyle(color: selected ? Colors.white : AppColors.brown)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(subtitle),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check, color: AppColors.orange),
          ],
        ),
      ),
    );
  }
}
