import 'package:flutter_test/flutter_test.dart';
import 'package:nibblenest/models/recipe.dart';

void main() {
  test('food groups use the class names', () {
    expect(FoodGroup.energy.label, 'Energy');
    expect(FoodGroup.body.label, 'Body-building');
    expect(FoodGroup.protective.label, 'Protective');
  });
}
