
import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../widgets/recipe_card.dart';

class HomeScreen extends StatelessWidget {
  final List<Recipe> recipes;
  final Set<int> favourites;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<Recipe> onRecipeTap;
  final ValueChanged<int> onFavouriteTap;

  const HomeScreen({
    super.key,
    required this.recipes,
    required this.favourites,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onRecipeTap,
    required this.onFavouriteTap,
  });

  static const List<String> categories = [
    'All',
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snacks',
    'Dessert',
  ];

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final filteredRecipes = selectedCategory == 'All'
        ? recipes
        : recipes
            .where((recipe) => recipe.category == selectedCategory)
            .toList();

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                isLandscape ? 8 : 12,
                20,
                16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 58,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE9DC),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(
                              Icons.restaurant_menu,
                              color: Colors.deepOrange,
                              size: 27,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TASTY BITES',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                  color: Colors.deepOrange,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Recipe Book',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF292522),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: isLandscape ? 14 : 25),

                  if (isLandscape)
                    const Text(
                      'What would you like to cook today?',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292522),
                      ),
                    )
                  else ...[
                    const Text(
                      'What would you like',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292522),
                      ),
                    ),
                    const Text(
                      'to cook today?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ],

                  if (isLandscape)
                    const SizedBox(height: 9),

                  if (isLandscape)
                    const Text(
                      'Discover something delicious and easy to make.',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF888888),
                      ),
                    )
                  else ...[
                    const SizedBox(height: 9),
                    Text(
                      'Discover something delicious and easy to make.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],

                  SizedBox(height: isLandscape ? 18 : 25),

                  const Text(
                    'Explore Categories',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 13),

                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      primary: false,
                      scrollDirection: Axis.horizontal,
                      physics: const ClampingScrollPhysics(),
                      itemCount: categories.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: 9),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final selected = selectedCategory == category;

                        return ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (_) =>
                              onCategoryChanged(category),
                          selectedColor: Colors.deepOrange,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                          side: BorderSide(
                            color: selected
                                ? Colors.deepOrange
                                : Colors.grey.shade300,
                          ),
                          showCheckmark: false,
                        );
                      },
                    ),
                  ),

                  SizedBox(height: isLandscape ? 18 : 24),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Popular Recipes',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${filteredRecipes.length} recipes',
                        style: const TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),

          if (filteredRecipes.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text('No recipes found.'),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final recipe = filteredRecipes[index];

                    return RecipeCard(
                      recipe: recipe,
                      isFavourite: favourites.contains(recipe.id),
                      onTap: () => onRecipeTap(recipe),
                      onFavouriteTap: () {
                        onFavouriteTap(recipe.id);
                      },
                    );
                  },
                  childCount: filteredRecipes.length,
                ),
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isLandscape ? 3 : 2,
                  crossAxisSpacing: 13,
                  mainAxisSpacing: 15,
                  mainAxisExtent: 230,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
