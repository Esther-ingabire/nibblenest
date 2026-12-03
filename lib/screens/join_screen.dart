import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  bool _joining = false;

  Future<void> _join() async {
    setState(() => _joining = true);
    final error = await context.read<KitchenState>().joinKitchen(_code.text);
    if (!mounted) return;
    if (error != null) {
      setState(() => _joining = false);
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
            colors: [Color(0xFFFFB82F), Color(0xFFF88C25), Color(0xFFED6325)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: kitchen.openSetup,
                  icon: const Icon(Icons.arrow_back, color: AppColors.brown),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SHARED PLANNING',
                        style: TextStyle(
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brown,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Join a kitchen.',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brown,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Use the code your manager shared with you.',
                        style: TextStyle(color: AppColors.brown),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kitchen code', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _code,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(hintText: 'e.g. RIV-300'),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Codes are six characters and include a dash.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const Spacer(),
                      PrimaryButton(
                        label: _joining ? 'Joining...' : 'Join',
                        onPressed: _joining ? null : _join,
                      ),
                      TextButton(
                        onPressed: kitchen.openSetup,
                        child: const Text(
                          'Create a kitchen instead',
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
}
