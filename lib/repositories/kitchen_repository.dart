import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/sample_data.dart';
import '../models/member.dart';
import '../models/recipe.dart';

// Everything Firestore knows about one kitchen. Null means the account has no kitchen yet.
class KitchenLive {
  KitchenLive({
    required this.kitchenName,
    required this.school,
    required this.people,
    required this.weeklyBudget,
    required this.code,
    required this.recipes,
    required this.week,
    required this.leftovers,
    required this.members,
    this.actualSpend,
  });

  final String kitchenName;
  final bool school;
  final int people;
  final int weeklyBudget;
  final String code;
  final List<Recipe> recipes;
  final Map<String, Map<String, String?>> week;
  final Map<String, double> leftovers;
  final List<Member> members;
  final int? actualSpend;
}

// The only class that talks to Firestore.
class KitchenRepository {
  KitchenRepository(this.uid);

  final String uid;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _user =>
      _db.collection('users').doc(uid);

  // The profile says which kitchen, then that kitchen and its recipes stay live.
  Stream<KitchenLive?> watch() {
    return _user.snapshots().asyncExpand((userDoc) {
      final kitchenId = userDoc.data()?['kitchenId'] as String?;
      if (kitchenId == null || kitchenId.isEmpty) {
        return Stream<KitchenLive?>.value(null);
      }
      final kitchen = _db.collection('kitchens').doc(kitchenId);
      return kitchen.snapshots().asyncExpand((kitchenDoc) {
        return kitchen.collection('recipes').snapshots().map((recipeSnap) {
          return _read(kitchenDoc, recipeSnap);
        });
      });
    });
  }

  Future<void> createKitchen({
    required String name,
    required bool school,
    required int people,
    required int budget,
  }) async {
    final code = _codeFor(name, people);
    final kitchen = _db.collection('kitchens').doc(code);
    final existing = await kitchen.get();
    if (existing.exists) {
      throw Exception('That kitchen code already exists. Change the name a little.');
    }

    await kitchen.set({
      'kitchenName': name,
      'school': school,
      'people': people,
      'weeklyBudget': budget,
      'code': code,
      'ownerId': uid,
      'memberIds': [uid],
      'week': sampleWeek(),
      'leftovers': {'Rice': 8, 'Beans': 4, 'Milk': 6},
      'members': [Member(name: 'You', role: MemberRole.manager).toMap()],
      'actualSpend': null,
    });
    await _user.set({'kitchenId': code});
    final batch = _db.batch();
    for (final recipe in sampleRecipes()) {
      batch.set(kitchen.collection('recipes').doc(recipe.name), recipe.toMap());
    }
    await batch.commit();
  }

  Future<void> joinKitchen(String code) async {
    final kitchen = _db.collection('kitchens').doc(code.trim().toUpperCase());
    final snap = await kitchen.get();
    if (!snap.exists) {
      throw Exception('That code was not found.');
    }
    await kitchen.update({
      'memberIds': FieldValue.arrayUnion([uid]),
    });
    await _user.set({'kitchenId': kitchen.id});
  }

  Future<void> setPeople(int people) async {
    await (await _kitchen()).update({'people': people});
  }

  Future<void> setWeek(Map<String, Map<String, String?>> week) async {
    await (await _kitchen()).update({'week': week});
  }

  Future<void> setLeftovers(Map<String, double> leftovers) async {
    await (await _kitchen()).update({'leftovers': leftovers});
  }

  Future<void> setActualSpend(int amount) async {
    await (await _kitchen()).update({'actualSpend': amount});
  }

  Future<void> setMembers(List<Member> members) async {
    await (await _kitchen()).update({
      'members': [for (final member in members) member.toMap()],
    });
  }

  Future<void> saveRecipe(Recipe recipe, {String? previousName}) async {
    final kitchen = await _kitchen();
    final recipes = kitchen.collection('recipes');
    final batch = _db.batch();
    if (previousName != null && previousName != recipe.name) {
      batch.delete(recipes.doc(previousName));
    }
    batch.set(recipes.doc(recipe.name), recipe.toMap());
    await batch.commit();
  }

  Future<DocumentReference<Map<String, dynamic>>> _kitchen() async {
    final user = await _user.get();
    final kitchenId = user.data()?['kitchenId'] as String?;
    if (kitchenId == null || kitchenId.isEmpty) {
      throw Exception('Create a kitchen first.');
    }
    return _db.collection('kitchens').doc(kitchenId);
  }

  KitchenLive _read(
    DocumentSnapshot<Map<String, dynamic>> kitchenDoc,
    QuerySnapshot<Map<String, dynamic>> recipeSnap,
  ) {
    final data = kitchenDoc.data() ?? {};
    return KitchenLive(
      kitchenName: data['kitchenName']?.toString() ?? 'My kitchen',
      school: data['school'] == true,
      people: data['people'] is num ? (data['people'] as num).toInt() : 1,
      weeklyBudget: data['weeklyBudget'] is num ? (data['weeklyBudget'] as num).toInt() : 0,
      code: data['code']?.toString() ?? kitchenDoc.id,
      recipes: [
        for (final doc in recipeSnap.docs) Recipe.fromMap(doc.data()),
      ],
      week: _readWeek(data['week']),
      leftovers: _readLeftovers(data['leftovers']),
      members: _readMembers(data['members']),
      actualSpend: data['actualSpend'] is num ? (data['actualSpend'] as num).toInt() : null,
    );
  }

  Map<String, Map<String, String?>> _readWeek(dynamic raw) {
    return {
      for (final day in days)
        day: {
          for (final slot in slots)
            slot: raw is Map && raw[day] is Map && raw[day][slot] is String
                ? raw[day][slot] as String
                : null,
        },
    };
  }

  Map<String, double> _readLeftovers(dynamic raw) {
    final leftovers = {'Rice': 0.0, 'Beans': 0.0, 'Milk': 0.0};
    if (raw is Map) {
      for (final entry in raw.entries) {
        if (entry.value is num) leftovers[entry.key.toString()] = (entry.value as num).toDouble();
      }
    }
    return leftovers;
  }

  List<Member> _readMembers(dynamic raw) {
    if (raw is! List) return [Member(name: 'You', role: MemberRole.manager)];
    final members = [
      for (final item in raw)
        if (item is Map) Member.fromMap(Map<String, dynamic>.from(item)),
    ];
    return members.isEmpty ? [Member(name: 'You', role: MemberRole.manager)] : members;
  }

  String _codeFor(String name, int people) {
    final letters = name.replaceAll(RegExp(r'[^A-Za-z]'), '');
    final prefix = (letters.isEmpty ? 'KIT' : letters).toUpperCase();
    final short = prefix.length <= 3 ? prefix : prefix.substring(0, 3);
    return '$short-$people';
  }
}
