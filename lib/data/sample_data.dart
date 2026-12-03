import '../models/recipe.dart';

const days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const slots = ['Breakfast', 'Lunch', 'Dinner'];

const weekLabel = '11–17 March';

List<Recipe> sampleRecipes() {
  return [
    Recipe(
      name: 'Samp and beans',
      pricePerPerson: 420,
      imageAlt: 'A warm bowl of rice and beans',
      imageUrl:
          'https://images.unsplash.com/photo-1762631383815-784c04533802?crop=entropy&cs=tinysrgb&fit=crop&fm=jpg&q=80&w=900',
      ingredients: [
        Ingredient(name: 'Samp', amount: 100, unit: 'g', group: FoodGroup.energy),
        Ingredient(name: 'Beans', amount: 60, unit: 'g', group: FoodGroup.body),
        Ingredient(name: 'Tomato', amount: 30, unit: 'g', group: FoodGroup.protective),
      ],
    ),
    Recipe(
      name: 'Chicken stew',
      pricePerPerson: 640,
      imageAlt: 'A balanced bowl with rice, vegetables, and chicken',
      imageUrl:
          'https://images.unsplash.com/photo-1771074168439-0083aaac48e7?crop=entropy&cs=tinysrgb&fit=crop&fm=jpg&q=80&w=900',
      ingredients: [
        Ingredient(name: 'Rice', amount: 80, unit: 'g', group: FoodGroup.energy),
        Ingredient(name: 'Chicken', amount: 150, unit: 'g', group: FoodGroup.body),
        Ingredient(name: 'Spinach', amount: 50, unit: 'g', group: FoodGroup.protective),
        Ingredient(name: 'Tomato', amount: 40, unit: 'g', group: FoodGroup.protective),
      ],
    ),
    Recipe(
      name: 'Lentil soup',
      pricePerPerson: 380,
      imageAlt: 'A bowl of hearty lentil soup',
      imageUrl:
          'https://images.unsplash.com/photo-1703335124227-e96a978c5b20?crop=entropy&cs=tinysrgb&fit=crop&fm=jpg&q=80&w=900',
      ingredients: [
        Ingredient(name: 'Lentils', amount: 80, unit: 'g', group: FoodGroup.body),
        Ingredient(name: 'Potato', amount: 100, unit: 'g', group: FoodGroup.energy),
        Ingredient(name: 'Carrot', amount: 50, unit: 'g', group: FoodGroup.protective),
      ],
    ),
    Recipe(
      name: 'Fruit and yoghurt',
      pricePerPerson: 290,
      imageAlt: 'Bowls of yoghurt, oats, and fresh fruit',
      imageUrl:
          'https://images.unsplash.com/photo-1497888329096-51c27beff665?crop=entropy&cs=tinysrgb&fit=crop&fm=jpg&q=80&w=900',
      ingredients: [
        Ingredient(name: 'Oats', amount: 40, unit: 'g', group: FoodGroup.energy),
        Ingredient(name: 'Yoghurt', amount: 100, unit: 'ml', group: FoodGroup.body),
        Ingredient(name: 'Banana', amount: 80, unit: 'g', group: FoodGroup.protective),
      ],
    ),
  ];
}

Map<String, Map<String, String?>> sampleWeek() {
  return {
    'Monday': {
      'Breakfast': 'Fruit and yoghurt',
      'Lunch': 'Chicken stew',
      'Dinner': 'Lentil soup',
    },
    'Tuesday': {
      'Breakfast': 'Lentil soup',
      'Lunch': 'Samp and beans',
      'Dinner': null,
    },
    'Wednesday': {
      'Breakfast': 'Fruit and yoghurt',
      'Lunch': 'Lentil soup',
      'Dinner': 'Chicken stew',
    },
    'Thursday': {
      'Breakfast': 'Lentil soup',
      'Lunch': 'Samp and beans',
      'Dinner': null,
    },
    'Friday': {
      'Breakfast': 'Fruit and yoghurt',
      'Lunch': 'Samp and beans',
      'Dinner': 'Lentil soup',
    },
    'Saturday': {
      'Breakfast': 'Fruit and yoghurt',
      'Lunch': 'Lentil soup',
      'Dinner': 'Chicken stew',
    },
    'Sunday': {
      'Breakfast': 'Fruit and yoghurt',
      'Lunch': 'Chicken stew',
      'Dinner': 'Samp and beans',
    },
  };
}
