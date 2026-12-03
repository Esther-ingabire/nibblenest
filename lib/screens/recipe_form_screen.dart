import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../state/kitchen_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class _Row {
  _Row({
    String name = '',
    String amount = '',
    this.unit = 'g',
    this.group = FoodGroup.energy,
  })  : name = TextEditingController(text: name),
        amount = TextEditingController(text: amount);

  final TextEditingController name;
  final TextEditingController amount;
  String unit;
  FoodGroup group;

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

class RecipeFormScreen extends StatefulWidget {
  const RecipeFormScreen({super.key, this.existingName});

  final String? existingName;

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final List<_Row> _rows;
  String? _savedUrl;
  File? _photo;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingName == null
        ? null
        : context.read<KitchenState>().recipeNamed(widget.existingName);
    _name = TextEditingController(text: existing?.name ?? '');
    _price = TextEditingController(text: '${existing?.pricePerPerson ?? 400}');
    _savedUrl = existing?.imageUrl;
    _rows = existing == null
        ? [_Row()]
        : [
            for (final item in existing.ingredients)
              _Row(
                name: item.name,
                amount: item.amount.toString(),
                unit: item.unit,
                group: item.group,
              ),
          ];
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: 70,
    );
    if (picked == null) return;
    setState(() => _photo = File(picked.path));
  }

  Future<void> _save() async {
    final price = int.tryParse(_price.text.trim());
    final ingredients = <Ingredient>[];
    for (final row in _rows) {
      final amount = double.tryParse(row.amount.text.trim());
      if (row.name.text.trim().isEmpty || amount == null || amount <= 0) continue;
      ingredients.add(
        Ingredient(
          name: row.name.text.trim(),
          amount: amount,
          unit: row.unit,
          group: row.group,
        ),
      );
    }
    if (_name.text.trim().isEmpty || price == null || price < 1 || ingredients.isEmpty) {
      showNote(context, 'Add a name, a price, and at least one ingredient.');
      return;
    }
    final kitchen = context.read<KitchenState>();
    setState(() => _saving = true);
    try {
      var imageUrl = _savedUrl;
      if (_photo != null) {
        imageUrl = await kitchen.uploadPhoto(_photo!);
      }
      kitchen.saveRecipe(
        Recipe(
          name: _name.text.trim(),
          pricePerPerson: price,
          ingredients: ingredients,
          imageUrl: imageUrl,
        ),
        previousName: widget.existingName,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showNote(context, 'Could not save the photo. $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existingName != null;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        title: Text(editing ? 'Edit recipe' : 'New recipe'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(editing ? 'Update your meal' : 'Create your own'),
          const SizedBox(height: 4),
          const Text('Amounts are saved per person.'),
          const SizedBox(height: 16),
          _photoPreview(),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Recipe name', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(controller: _name, decoration: const InputDecoration(hintText: 'e.g. Vegetable soup')),
          const SizedBox(height: 12),
          const Text('Price per person', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(prefixText: 'RWF '),
          ),
          const SizedBox(height: 16),
          const Text('Ingredients', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const Text('Quantity for one person'),
          const SizedBox(height: 8),
          for (var i = 0; i < _rows.length; i++) _ingredientCard(i),
          TextButton.icon(
            onPressed: () => setState(() => _rows.add(_Row())),
            icon: const Icon(Icons.add),
            label: const Text('Add ingredient'),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: _saving ? 'Saving...' : (editing ? 'Save changes' : 'Save'),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }

  Widget _photoPreview() {
    if (_photo != null) {
      return Image.file(_photo!, height: 180, width: double.infinity, fit: BoxFit.cover);
    }
    if (_savedUrl != null) {
      return Image.network(
        _savedUrl!,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => const SizedBox(
          height: 180,
          child: Center(child: Icon(Icons.broken_image)),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _ingredientCard(int index) {
    final row = _rows[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SoftCard(
        child: Column(
          children: [
            TextField(
              controller: row.name,
              decoration: InputDecoration(hintText: 'Ingredient ${index + 1} name'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: row.amount,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Qty'),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: row.unit,
                  items: const [
                    DropdownMenuItem(value: 'g', child: Text('g')),
                    DropdownMenuItem(value: 'kg', child: Text('kg')),
                    DropdownMenuItem(value: 'ml', child: Text('ml')),
                    DropdownMenuItem(value: 'L', child: Text('L')),
                  ],
                  onChanged: (value) => setState(() => row.unit = value ?? 'g'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final group in FoodGroup.values)
                  ChoiceChip(
                    label: Text(group.label),
                    selected: row.group == group,
                    onSelected: (_) => setState(() => row.group = group),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
