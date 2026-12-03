import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/sample_data.dart';
import '../models/member.dart';
import '../models/recipe.dart';
import '../repositories/kitchen_repository.dart';
import '../repositories/photo_repository.dart';

enum KitchenKind { school, family }

class ShopItem {
  ShopItem({
    required this.name,
    required this.unit,
    required this.needed,
    required this.already,
    required this.usedBy,
  });

  final String name;
  final String unit;
  final double needed;
  final double already;
  final List<String> usedBy;

  double get toBuy => (needed - already).clamp(0, double.infinity);
}

// The brain. Screens read this and call its actions. They do not keep the week themselves.
class KitchenState extends ChangeNotifier {
  KitchenState(this._repo, this._photos) {
    _subscription = _repo.watch().listen(
      (live) {
        _loading = false;
        _error = null;
        if (live == null) {
          _needsSetup = true;
        } else {
          _needsSetup = false;
          _showJoin = false;
          _apply(live);
        }
        notifyListeners();
      },
      onError: (Object error) {
        _loading = false;
        _error = _loadError(error);
        notifyListeners();
      },
    );
  }

  final KitchenRepository _repo;
  final PhotoRepository _photos;
  StreamSubscription<KitchenLive?>? _subscription;

  bool _loading = true;
  bool _needsSetup = false;
  bool _showJoin = false;
  String? _error;
  int tab = 0;
  String _recipeFilter = 'all';

  bool get loading => _loading;
  bool get needsSetup => _needsSetup;
  bool get showJoin => _showJoin;
  String? get error => _error;

  String kitchenName = 'Riverside Primary';
  KitchenKind kind = KitchenKind.school;
  int people = 300;
  int weeklyBudget = 2700000;
  String code = 'RIV-300';

  List<Recipe> recipes = [];
  Map<String, Map<String, String?>> week = {};
  Map<String, double> leftovers = {'Rice': 8, 'Beans': 4, 'Milk': 6};
  int? actualSpend;
  List<Member> members = [
    Member(name: 'Thabo', role: MemberRole.cook),
    Member(name: 'Lerato', role: MemberRole.planner),
    Member(name: 'You', role: MemberRole.manager),
  ];

  Map<String, Map<String, String?>>? fillDraft;

  void openSetup() {
    _showJoin = false;
    notifyListeners();
  }

  void openJoin() {
    _showJoin = true;
    notifyListeners();
  }

  Future<String?> createKitchen({
    required KitchenKind kind,
    required String name,
    required int people,
    required int budget,
  }) async {
    try {
      await _repo.createKitchen(
        name: name.trim().isEmpty ? 'My kitchen' : name.trim(),
        school: kind == KitchenKind.school,
        people: people,
        budget: budget,
      );
      return null;
    } catch (error) {
      return 'Could not create the kitchen. $error';
    }
  }

  Future<String?> joinKitchen(String raw) async {
    try {
      await _repo.joinKitchen(raw);
      return null;
    } catch (error) {
      return 'Could not join that kitchen. $error';
    }
  }

  Future<void> signOut() => FirebaseAuth.instance.signOut();

  void setTab(int index) {
    tab = index;
    notifyListeners();
  }

  String get recipeFilter => _recipeFilter;

  void setRecipeFilter(String value) {
    _recipeFilter = value;
    notifyListeners();
  }

  // The full recipe list never changes when you filter. Only this view does.
  List<Recipe> get visibleRecipes {
    if (_recipeFilter == 'all') return recipes;
    final group = FoodGroup.values.byName(_recipeFilter);
    return recipes.where((recipe) => recipe.groups.contains(group)).toList();
  }

  Future<String> uploadPhoto(File photo) => _photos.upload(photo);

  void setPeople(int value) {
    people = value < 1 ? 1 : value;
    notifyListeners();
    _keep(_repo.setPeople(people));
  }

  Recipe? recipeNamed(String? name) {
    if (name == null) return null;
    for (final recipe in recipes) {
      if (recipe.name == name) return recipe;
    }
    return null;
  }

  void setMeal(String day, String slot, String recipeName) {
    week[day]![slot] = recipeName;
    notifyListeners();
    _keep(_repo.setWeek(week));
  }

  void saveRecipe(Recipe recipe, {String? previousName}) {
    if (previousName != null && previousName != recipe.name) {
      recipes.removeWhere((item) => item.name == previousName);
      for (final day in days) {
        for (final slot in slots) {
          if (week[day]![slot] == previousName) week[day]![slot] = recipe.name;
        }
      }
    }
    final index = recipes.indexWhere((item) => item.name == recipe.name);
    if (index == -1) {
      recipes.add(recipe);
    } else {
      recipes[index] = recipe;
    }
    notifyListeners();
    _keep(_repo.saveRecipe(recipe, previousName: previousName));
    if (previousName != null && previousName != recipe.name) {
      _keep(_repo.setWeek(week));
    }
  }

  void beginFill() {
    final draft = _copyWeek(week);
    for (final day in days) {
      for (final slot in slots) {
        if (draft[day]![slot] != null) continue;
        draft[day]![slot] = _recipeForGap(draft, day).name;
      }
    }
    fillDraft = draft;
    notifyListeners();
  }

  void cancelFill() {
    fillDraft = null;
    notifyListeners();
  }

  void saveFill() {
    if (fillDraft != null) week = fillDraft!;
    fillDraft = null;
    notifyListeners();
    _keep(_repo.setWeek(week));
  }

  void setLeftover(String name, double amount) {
    leftovers[name] = amount < 0 ? 0 : amount;
    notifyListeners();
    _keep(_repo.setLeftovers(leftovers));
  }

  void setActualSpend(int amount) {
    actualSpend = amount;
    notifyListeners();
    _keep(_repo.setActualSpend(amount));
  }

  void invite(String email, MemberRole role) {
    final name = email.split('@').first;
    final clean = name.isEmpty ? 'New member' : name[0].toUpperCase() + name.substring(1);
    members.add(Member(name: clean, role: role));
    notifyListeners();
    _keep(_repo.setMembers(members));
  }

  int get mealsFilled {
    var count = 0;
    for (final day in days) {
      for (final slot in slots) {
        if (week[day]![slot] != null) count++;
      }
    }
    return count;
  }

  int get readyDays => _readyCount(week);

  int get plannedCost => _costOf(week);

  int readyDaysOf(Map<String, Map<String, String?>> plan) => _readyCount(plan);

  int costOf(Map<String, Map<String, String?>> plan) => _costOf(plan);

  bool dayIsReady(String day) => _dayReady(week, day);

  String? get dayMissingProtective {
    for (final day in days) {
      final groups = _groupsOn(week, day);
      final hasMeal = slots.any((slot) => week[day]![slot] != null);
      if (hasMeal && !groups.contains(FoodGroup.protective)) return day;
    }
    return null;
  }

  List<ShopItem> get shopping {
    final totals = <String, _Need>{};
    for (final day in days) {
      for (final slot in slots) {
        final recipe = recipeNamed(week[day]![slot]);
        if (recipe == null) continue;
        for (final item in recipe.ingredients) {
          final need = totals.putIfAbsent(
            item.name,
            () => _Need(item.baseUnit),
          );
          need.amount += item.perPersonBase * people;
          final label = '$day $slot'.toLowerCase();
          if (!need.usedBy.contains(label)) need.usedBy.add(label);
        }
      }
    }
    return [
      for (final entry in totals.entries)
        ShopItem(
          name: entry.key,
          unit: entry.value.unit,
          needed: entry.value.amount,
          already: leftovers[entry.key] ?? 0,
          usedBy: entry.value.usedBy,
        ),
    ];
  }

  void _apply(KitchenLive live) {
    kitchenName = live.kitchenName;
    kind = live.school ? KitchenKind.school : KitchenKind.family;
    people = live.people;
    weeklyBudget = live.weeklyBudget;
    code = live.code;
    recipes = live.recipes;
    week = live.week;
    leftovers = Map<String, double>.from(live.leftovers);
    members = live.members;
    actualSpend = live.actualSpend;
  }

  void _keep(Future<void> write) {
    write.catchError((Object error) {
      _error = _loadError(error);
      notifyListeners();
    });
  }

  String _loadError(Object error) {
    final text = error.toString();
    if (text.contains('permission-denied')) {
      return 'Firestore blocked this account. Open Firestore, then Rules, and publish the rules in firestore.rules.';
    }
    if (text.contains('unavailable') || text.contains('network')) {
      return 'The phone has no internet. Turn Wi-Fi on, then Stop and Run.';
    }
    return 'Could not load your kitchen.\n$error';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Recipe _recipeForGap(Map<String, Map<String, String?>> plan, String day) {
    final missing = FoodGroup.values.where((group) {
      return !_groupsOn(plan, day).contains(group);
    }).toList();
    for (final recipe in recipes) {
      if (recipe.groups.any(missing.contains)) return recipe;
    }
    return recipes.first;
  }

  Set<FoodGroup> _groupsOn(Map<String, Map<String, String?>> plan, String day) {
    final groups = <FoodGroup>{};
    for (final slot in slots) {
      final recipe = recipeNamed(plan[day]![slot]);
      if (recipe != null) groups.addAll(recipe.groups);
    }
    return groups;
  }

  bool _dayReady(Map<String, Map<String, String?>> plan, String day) {
    for (final slot in slots) {
      if (plan[day]![slot] == null) return false;
    }
    final groups = _groupsOn(plan, day);
    return groups.contains(FoodGroup.energy) &&
        groups.contains(FoodGroup.body) &&
        groups.contains(FoodGroup.protective);
  }

  int _readyCount(Map<String, Map<String, String?>> plan) {
    var count = 0;
    for (final day in days) {
      if (_dayReady(plan, day)) count++;
    }
    return count;
  }

  int _costOf(Map<String, Map<String, String?>> plan) {
    var total = 0;
    for (final day in days) {
      for (final slot in slots) {
        final recipe = recipeNamed(plan[day]![slot]);
        if (recipe != null) total += recipe.pricePerPerson * people;
      }
    }
    return total;
  }

  Map<String, Map<String, String?>> _copyWeek(Map<String, Map<String, String?>> source) {
    return {
      for (final day in days)
        day: {for (final slot in slots) slot: source[day]![slot]},
    };
  }

}

class _Need {
  _Need(this.unit);

  final String unit;
  double amount = 0;
  final List<String> usedBy = [];
}
