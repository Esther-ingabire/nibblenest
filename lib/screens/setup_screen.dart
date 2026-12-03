import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  KitchenKind _kind = KitchenKind.school;
  bool _creating = false;
  final _name = TextEditingController(text: 'Riverside Primary');
  final _people = TextEditingController(text: '300');
  final _budget = TextEditingController(text: '2700000');

  @override
  void dispose() {
    _name.dispose();
    _people.dispose();
    _budget.dispose();
    super.dispose();
  }

  void _choose(KitchenKind kind) {
    setState(() {
      _kind = kind;
      if (kind == KitchenKind.school) {
        _people.text = '300';
        _budget.text = '2700000';
        if (_name.text.trim().isEmpty || _name.text == 'Home kitchen') {
          _name.text = 'Riverside Primary';
        }
      } else {
        _people.text = '5';
        _budget.text = '50000';
        if (_name.text == 'Riverside Primary') _name.text = 'Home kitchen';
      }
    });
  }

  Future<void> _create() async {
    final people = int.tryParse(_people.text.trim());
    final budget = int.tryParse(_budget.text.trim());
    if (_name.text.trim().isEmpty || people == null || people < 1 || budget == null || budget < 1) {
      showNote(context, 'Add a kitchen name, the number of people, and a budget.');
      return;
    }
    setState(() => _creating = true);
    final error = await context.read<KitchenState>().createKitchen(
          kind: _kind,
          name: _name.text,
          people: people,
          budget: budget,
        );
    if (!mounted) return;
    if (error != null) {
      setState(() => _creating = false);
      showNote(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kitchen = context.read<KitchenState>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFB82F), Color(0xFFF88C25), Color(0xFFED6325)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => FirebaseAuth.instance.signOut(),
                      icon: const Icon(Icons.arrow_back, color: AppColors.brown),
                    ),
                    const Spacer(),
                    const Text(
                      'NibbleNest',
                      style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.brown),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YOUR PLANNING SPACE',
                        style: TextStyle(
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: AppColors.brown,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Start with the table.',
                        style: TextStyle(
                          fontSize: 32,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brown,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Choose who you cook for. We’ll scale the rest.',
                        style: TextStyle(color: AppColors.brown),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  decoration: const BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: ListView(
                    children: [
                      const Row(
                        children: [
                          Text(
                            'Kitchen details',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                          Spacer(),
                          Text('Step 1 of 2', style: TextStyle(color: AppColors.muted)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Planning for', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _KindCard(
                              title: 'School',
                              subtitle: 'Large kitchen',
                              icon: Icons.apartment,
                              selected: _kind == KitchenKind.school,
                              onTap: () => _choose(KitchenKind.school),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _KindCard(
                              title: 'Family',
                              subtitle: 'Home meals',
                              icon: Icons.home_outlined,
                              selected: _kind == KitchenKind.family,
                              onTap: () => _choose(KitchenKind.family),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Kitchen name', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      TextField(controller: _name),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _numberField('People', _people)),
                          const SizedBox(width: 10),
                          Expanded(child: _numberField('Weekly budget', _budget, prefix: 'RWF')),
                        ],
                      ),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: _creating ? 'Creating...' : 'Create',
                        onPressed: _creating ? null : _create,
                      ),
                      TextButton(
                        onPressed: kitchen.openJoin,
                        child: const Text(
                          'Join with a code',
                          style: TextStyle(color: AppColors.orangeDark, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numberField(String label, TextEditingController controller, {String? prefix}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(prefixText: prefix == null ? null : '$prefix '),
        ),
      ],
    );
  }
}

class _KindCard extends StatelessWidget {
  const _KindCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF1E8) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.orange : AppColors.line,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.orange),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
