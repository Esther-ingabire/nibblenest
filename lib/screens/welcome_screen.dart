import 'package:flutter/material.dart';

import '../theme.dart';
import 'create_account_screen.dart';
import 'sign_in_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFB22E), Color(0xFFF78324), Color(0xFFEB5B25)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    _BowlMark(),
                    SizedBox(width: 10),
                    Text(
                      'NibbleNest',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brown,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Row(
                  children: [
                    _Bubble(icon: Icons.menu, label: 'Plan'),
                    SizedBox(width: 12),
                    _Bubble(label: '300', caption: 'Scale'),
                    SizedBox(width: 12),
                    _Bubble(icon: Icons.shopping_basket_outlined, label: 'Shop'),
                  ],
                ),
                const Spacer(),
                const Text(
                  'MEET NESTIE',
                  style: TextStyle(
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brown,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Big meals.\nLess guesswork.',
                  style: TextStyle(
                    fontSize: 42,
                    height: 1.02,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    color: AppColors.brown,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Plan balanced weeks for 5 or 300.',
                  style: TextStyle(fontSize: 16, color: AppColors.brown),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.cream,
                      foregroundColor: AppColors.brown,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CreateAccountScreen()),
                      );
                    },
                    child: const Text(
                      'Get started',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brown,
                      side: const BorderSide(color: Color(0x66FFFFFF)),
                      backgroundColor: const Color(0x33FFFFFF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignInScreen()),
                      );
                    },
                    child: const Text(
                      'Sign in',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BowlMark extends StatelessWidget {
  const _BowlMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.ramen_dining, color: AppColors.orange),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({this.icon, this.label, this.caption});

  final IconData? icon;
  final String? label;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0x33FFFFFF),
        border: Border.all(color: const Color(0x66FFFFFF)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) Icon(icon, color: AppColors.brown),
          if (label != null)
            Text(
              label!,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.brown,
              ),
            ),
          if (caption != null)
            Text(caption!, style: const TextStyle(color: AppColors.brown)),
        ],
      ),
    );
  }
}
