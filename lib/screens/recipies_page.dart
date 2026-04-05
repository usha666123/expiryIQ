import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../services/firestore_service.dart';

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedIngredients = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_RecipeSuggestion> _buildRecipes(List<String> ingredients) {
    final library = <_RecipeSuggestion>[
      _RecipeSuggestion(
        title: 'Veggie Omelette',
        description: 'A quick breakfast that uses eggs and leftover vegetables.',
        time: '10 min',
        ingredients: ['egg', 'tomato', 'onion', 'capsicum', 'cheese', 'milk'],
        steps: const [
          'Whisk eggs with a splash of milk, salt, and pepper.',
          'Cook chopped vegetables in a pan for 2 minutes.',
          'Pour in the eggs and cook until set.',
        ],
      ),
      _RecipeSuggestion(
        title: 'Chicken Fried Rice',
        description: 'A fast dinner for cooked rice, chicken, and pantry vegetables.',
        time: '20 min',
        ingredients: ['rice', 'chicken', 'egg', 'carrot', 'peas', 'onion'],
        steps: const [
          'Saute onion and vegetables in a hot pan.',
          'Add chicken and rice, then stir-fry well.',
          'Push to one side, scramble an egg, and mix everything together.',
        ],
      ),
      _RecipeSuggestion(
        title: 'Tomato Pasta',
        description: 'An easy comfort meal with tomato, onion, and pasta.',
        time: '25 min',
        ingredients: ['tomato', 'onion', 'garlic', 'pasta', 'cheese'],
        steps: const [
          'Boil pasta until tender.',
          'Cook onion, garlic, and tomato into a quick sauce.',
          'Toss the pasta in the sauce and top with cheese.',
        ],
      ),
      _RecipeSuggestion(
        title: 'French Toast',
        description: 'Perfect for bread that needs to be used soon.',
        time: '12 min',
        ingredients: ['bread', 'egg', 'milk', 'banana'],
        steps: const [
          'Whisk egg and milk together.',
          'Dip bread slices and cook on a pan until golden.',
          'Serve with banana or a little sugar.',
        ],
      ),
      _RecipeSuggestion(
        title: 'Creamy Potato Soup',
        description: 'A warm recipe for potatoes, milk, and onion.',
        time: '30 min',
        ingredients: ['potato', 'milk', 'onion', 'garlic', 'cheese'],
        steps: const [
          'Cook onion and garlic until soft.',
          'Add potato and water, then simmer until tender.',
          'Blend, add milk, and finish with cheese if available.',
        ],
      ),
      _RecipeSuggestion(
        title: 'Paneer Wrap',
        description: 'A filling wrap using paneer and fresh vegetables.',
        time: '15 min',
        ingredients: ['paneer', 'onion', 'tomato', 'capsicum', 'bread'],
        steps: const [
          'Cook paneer and vegetables with spices.',
          'Warm bread or roti.',
          'Fill, roll, and serve hot.',
        ],
      ),
      _RecipeSuggestion(
        title: 'Fruit Yogurt Bowl',
        description: 'A no-cook snack for yogurt and fruit that needs using.',
        time: '5 min',
        ingredients: ['yogurt', 'banana', 'apple', 'milk'],
        steps: const [
          'Spoon yogurt into a bowl.',
          'Top with chopped fruit.',
          'Add nuts or honey if you have them.',
        ],
      ),
      _RecipeSuggestion(
        title: 'Tomato Egg Bhurji',
        description: 'A spicy scrambled egg dish for bread or rice.',
        time: '12 min',
        ingredients: ['egg', 'tomato', 'onion', 'bread'],
        steps: const [
          'Cook onion and tomato until soft.',
          'Add beaten eggs and stir until just cooked.',
          'Serve with bread or leftover rice.',
        ],
      ),
    ];

    final normalized = ingredients.map((item) => item.toLowerCase().trim()).toSet();
    final matched = library
        .map((recipe) {
          final overlap = recipe.ingredients.where(normalized.contains).length;
          return recipe.copyWith(matchCount: overlap);
        })
        .where((recipe) => recipe.matchCount > 0)
        .toList()
      ..sort((a, b) => b.matchCount.compareTo(a.matchCount));

    return matched.take(6).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0B1118) : const Color(0xFFF5F7FB);
    final cardBg = isDark ? const Color(0xFF121A24) : Colors.white;
    final bodyColor = isDark ? Colors.white60 : const Color(0xFF607081);
    final titleColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('Recipe Helper'),
        backgroundColor: Colors.transparent,
      ),
      body: StreamBuilder<List<FoodItem>>(
        stream: FirestoreService.getItems(),
        builder: (context, snapshot) {
          final pantryItems = snapshot.data ?? [];
          final pantryNames = pantryItems
              .map((item) => item.name.trim())
              .where((e) => e.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
          final query = _searchController.text.trim().toLowerCase();

          final selected = {
            ..._selectedIngredients,
            if (query.isNotEmpty) query,
          }.toList();

          final suggestions = _buildRecipes(selected.isEmpty ? pantryNames : selected);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF14324B),
                      Color(0xFF1A546D),
                      Color(0xFF1D7A64),
                    ],
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cook with what you already have',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Search by ingredient or tap your pantry items to get recipe ideas that feel useful right away.',
                      style: TextStyle(color: Colors.white70, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search ingredient like chicken, tomato, bread...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                  filled: true,
                  fillColor: cardBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Your Pantry Ingredients',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              if (pantryNames.isEmpty)
                Text(
                  'No pantry items yet. Add or scan food first, then recipe suggestions will become much better.',
                  style: TextStyle(color: bodyColor, height: 1.35),
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: pantryNames.map((name) {
                    final selectedChip = _selectedIngredients.contains(name.toLowerCase());
                    return FilterChip(
                      label: Text(name),
                      selected: selectedChip,
                      onSelected: (selectedValue) {
                        setState(() {
                          final normalized = name.toLowerCase();
                          if (selectedValue) {
                            _selectedIngredients.add(normalized);
                          } else {
                            _selectedIngredients.remove(normalized);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Suggested Recipes',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                  ),
                  if (_selectedIngredients.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedIngredients.clear();
                        });
                      },
                      child: const Text('Clear'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (suggestions.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    'No recipe matches yet. Try adding another ingredient like egg, bread, tomato, rice, chicken, or milk.',
                    style: TextStyle(color: bodyColor, height: 1.35),
                  ),
                )
              else
                ...suggestions.map(
                  (recipe) => Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                recipe.title,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: titleColor,
                                ),
                              ),
                            ),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF4FF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${recipe.matchCount} matches',
                                style: const TextStyle(
                                  color: Color(0xFF123255),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          recipe.description,
                          style: TextStyle(color: bodyColor, height: 1.35),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Time: ${recipe.time}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Works well with: ${recipe.ingredients.join(', ')}',
                          style: TextStyle(color: bodyColor),
                        ),
                        const SizedBox(height: 12),
                        ...recipe.steps.asMap().entries.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  '${entry.key + 1}. ${entry.value}',
                                  style: TextStyle(
                                    height: 1.35,
                                    color: titleColor,
                                  ),
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RecipeSuggestion {
  final String title;
  final String description;
  final String time;
  final List<String> ingredients;
  final List<String> steps;
  final int matchCount;

  const _RecipeSuggestion({
    required this.title,
    required this.description,
    required this.time,
    required this.ingredients,
    required this.steps,
    this.matchCount = 0,
  });

  _RecipeSuggestion copyWith({int? matchCount}) {
    return _RecipeSuggestion(
      title: title,
      description: description,
      time: time,
      ingredients: ingredients,
      steps: steps,
      matchCount: matchCount ?? this.matchCount,
    );
  }
}
