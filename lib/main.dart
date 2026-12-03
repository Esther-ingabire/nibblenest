import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Session 7 names, translated for NibbleNest:
// Txn              -> Recipe
// transactions     -> kitchens/{code}/recipes
// TxnRepository    -> KitchenRepository
// WalletState      -> KitchenState
// balance          -> plannedCost, readyDays
// WalletScreen     -> HomeScreen, WeekScreen, RecipesScreen, ListScreen
// TxnForm          -> RecipeFormScreen

import 'repositories/kitchen_repository.dart';
import 'repositories/photo_repository.dart';
import 'screens/join_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/shell.dart';
import 'screens/welcome_screen.dart';
import 'state/kitchen_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const NibbleApp());
}

class NibbleApp extends StatelessWidget {
  const NibbleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthGate();
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return MaterialApp(
            title: 'NibbleNest',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            home: const WelcomeScreen(),
          );
        }
        // The provider sits above MaterialApp so a pushed screen can still read the kitchen.
        return ChangeNotifierProvider(
          create: (_) => KitchenState(KitchenRepository(user.uid), PhotoRepository()),
          child: MaterialApp(
            title: 'NibbleNest',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            home: const SignedInRoot(),
          ),
        );
      },
    );
  }
}

class SignedInRoot extends StatelessWidget {
  const SignedInRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenState>();
    if (kitchen.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (kitchen.error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(kitchen.error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => FirebaseAuth.instance.signOut(),
                  child: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (kitchen.needsSetup) {
      return kitchen.showJoin ? const JoinScreen() : const SetupScreen();
    }
    return const Shell();
  }
}
