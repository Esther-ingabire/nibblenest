enum FoodGroup { energy, body, protective }

extension FoodGroupLabel on FoodGroup {
  String get label {
    switch (this) {
      case FoodGroup.energy:
        return 'Energy';
      case FoodGroup.body:
        return 'Body-building';
      case FoodGroup.protective:
        return 'Protective';
    }
  }
}

class Ingredient {
  Ingredient({
    required this.name,
    required this.amount,
    required this.unit,
    required this.group,
  });

  final String name;
  final double amount;
  final String unit;
  final FoodGroup group;

  // Shopping is shown in kg or L, so grams and millilitres are scaled down.
  double get perPersonBase {
    if (unit == 'g' || unit == 'ml') return amount / 1000;
    return amount;
  }

  String get baseUnit {
    if (unit == 'g' || unit == 'kg') return 'kg';
    return 'L';
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'amount': amount,
        'unit': unit,
        'group': group.name,
      };

  factory Ingredient.fromMap(Map<String, dynamic> data) {
    return Ingredient(
      name: data['name']?.toString() ?? '',
      amount: data['amount'] is num ? (data['amount'] as num).toDouble() : 0,
      unit: data['unit']?.toString() ?? 'g',
      group: FoodGroup.values.asNameMap()[data['group']] ?? FoodGroup.energy,
    );
  }
}

class Recipe {
  Recipe({
    required this.name,
    required this.pricePerPerson,
    required this.ingredients,
    this.imageUrl,
    this.imageAlt = '',
  });

  final String name;
  final int pricePerPerson;
  final List<Ingredient> ingredients;
  final String? imageUrl;
  final String imageAlt;

  Map<String, dynamic> toMap() => {
        'name': name,
        'pricePerPerson': pricePerPerson,
        'imageUrl': imageUrl,
        'ingredients': [
          for (final item in ingredients) item.toMap(),
        ],
      };

  factory Recipe.fromMap(Map<String, dynamic> data) {
    final raw = data['ingredients'];
    return Recipe(
      name: data['name']?.toString() ?? '',
      pricePerPerson: data['pricePerPerson'] is num
          ? (data['pricePerPerson'] as num).toInt()
          : 0,
      imageUrl: data['imageUrl'] is String ? data['imageUrl'] as String : null,
      ingredients: [
        if (raw is List)
          for (final item in raw)
            if (item is Map) Ingredient.fromMap(Map<String, dynamic>.from(item)),
      ],
    );
  }

  List<FoodGroup> get groups {
    final found = <FoodGroup>[];
    for (final item in ingredients) {
      if (!found.contains(item.group)) found.add(item.group);
    }
    return found;
  }
}
