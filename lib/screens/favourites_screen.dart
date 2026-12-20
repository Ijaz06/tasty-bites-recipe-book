
import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../widgets/recipe_card.dart';

class FavouritesScreen extends StatelessWidget {
  final List<Recipe> recipes;
  final Set<int> favourites;
  final ValueChanged<Recipe> onRecipeTap;
  final ValueChanged<int> onFavouriteTap;

  const FavouritesScreen({
    super.key,
    required this.recipes,
    required this.favourites,
    required this.onRecipeTap,
    required this.onFavouriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final favouriteRecipes = recipes
        .where((recipe) => favourites.contains(recipe.id))
        .toList();

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                isLandscape ? 14 : 28,
                20,
                20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Your Favourites',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF292522),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your saved recipes, all in one place.',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: isLandscape ? 16 : 22),
                  Text(
                    '${favouriteRecipes.length} saved recipes',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.deepOrange,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (favouriteRecipes.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 65,
                      color: Colors.orange.shade200,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'No favourites yet!',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Tap the heart on a recipe to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final recipe = favouriteRecipes[index];

                    return RecipeCard(
                      recipe: recipe,
                      isFavourite: true,
                      onTap: () => onRecipeTap(recipe),
                      onFavouriteTap: () {
                        onFavouriteTap(recipe.id);
                      },
                    );
                  },
                  childCount: favouriteRecipes.length,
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
