
import 'dart:convert';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'models/recipe.dart';
import 'screens/home_screen.dart';
import 'screens/favourites_screen.dart';
import 'screens/detail_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
  );

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const RecipeBookApp());
}

class RecipeBookApp extends StatelessWidget {
  const RecipeBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tasty Bites',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFFAF6),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          surface: const Color(0xFFFFFAF6),
        ),
      ),
      home: const RecipeBookHome(),
    );
  }
}

class RecipeBookHome extends StatefulWidget {
  const RecipeBookHome({super.key});

  @override
  State<RecipeBookHome> createState() => _RecipeBookHomeState();
}

class _RecipeBookHomeState extends State<RecipeBookHome> {
  List<Recipe> _recipes = [];
  final Set<int> _favourites = {};

  bool _isLoading = true;
  bool _showBottomBar = true;
  bool _isExitDialogOpen = false;

  String? _errorMessage;

  int _selectedIndex = 0;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    try {
      final jsonString =
          await rootBundle.loadString('assets/recipes.json');

      final decodedData = jsonDecode(jsonString);
      final recipeList = decodedData['recipes'] as List;

      final loadedRecipes = recipeList.map((item) {
        return Recipe.fromJson(
          item as Map<String, dynamic>,
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _recipes = loadedRecipes;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  void _toggleFavourite(int recipeId) {
    setState(() {
      if (_favourites.contains(recipeId)) {
        _favourites.remove(recipeId);
      } else {
        _favourites.add(recipeId);
      }
    });
  }

  
void _openRecipe(Recipe recipe) {
  bool isFavourite = _favourites.contains(recipe.id);

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDetailState) {
            return DetailScreen(
              recipe: recipe,
              isFavourite: isFavourite,
              onFavouriteTap: () {
                setDetailState(() {
                  isFavourite = !isFavourite;
                });

                _toggleFavourite(recipe.id);
              },
            );
          },
        );
      },
    ),
  );
}


  Future<void> _handleBack() async {
    if (_isExitDialogOpen) return;

    if (_selectedIndex != 0) {
      setState(() {
        _selectedIndex = 0;
        _showBottomBar = true;
      });
      return;
    }

    _isExitDialogOpen = true;

    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFFAF6),
          title: const Text('Exit Recipe Book?'),
          content: const Text(
            'Are you sure you want to leave Tasty Bites?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Exit',
                style: TextStyle(
                  color: Colors.deepOrange,
                ),
              ),
            ),
          ],
        );
      },
    );

    _isExitDialogOpen = false;

    if (shouldExit == true && mounted) {
      SystemNavigator.pop();
    }
  }

  bool _handleScroll(ScrollNotification notification) {
    if (notification is! UserScrollNotification) {
      return false;
    }

    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    if (notification.direction == ScrollDirection.reverse &&
        _showBottomBar) {
      setState(() {
        _showBottomBar = false;
      });
    } else if (notification.direction == ScrollDirection.forward &&
        !_showBottomBar) {
      setState(() {
        _showBottomBar = true;
      });
    }

    return false;
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        if (_selectedIndex != index || !_showBottomBar) {
          setState(() {
            _selectedIndex = index;
            _showBottomBar = true;
          });
        }
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFFD2C4).withValues(alpha: 0.75)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOutCubic,
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: Icon(
                  isSelected ? selectedIcon : icon,
                  key: ValueKey(isSelected),
                  size: 21,
                  color: const Color(0xFF593A32),
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 7),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF593A32),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        extendBody: true,
        body: Stack(
          children: [
            Positioned.fill(
              child: NotificationListener<ScrollNotification>(
                onNotification: _handleScroll,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.deepOrange,
                        ),
                      )
                    : _errorMessage != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'Unable to load recipes.\n$_errorMessage',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : _selectedIndex == 0
                            ? HomeScreen(
                                recipes: _recipes,
                                favourites: _favourites,
                                selectedCategory: _selectedCategory,
                                onCategoryChanged: (category) {
                                  setState(() {
                                    _selectedCategory = category;
                                  });
                                },
                                onRecipeTap: _openRecipe,
                                onFavouriteTap: _toggleFavourite,
                              )
                            : FavouritesScreen(
                                recipes: _recipes,
                                favourites: _favourites,
                                onRecipeTap: _openRecipe,
                                onFavouriteTap: _toggleFavourite,
                              ),
              ),
            ),

            if (!_isLoading && _errorMessage == null)
              Positioned(
                left: 0,
                right: 0,
                bottom: bottomInset + 14,
                child: IgnorePointer(
                  ignoring: !_showBottomBar,
                  child: AnimatedSlide(
                    offset: _showBottomBar
                        ? Offset.zero
                        : const Offset(0, 1.4),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    child: AnimatedOpacity(
                      opacity: _showBottomBar ? 1 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(35),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF593A32)
                                    .withValues(alpha: 0.13),
                                blurRadius: 18,
                                spreadRadius: 1,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(35),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                sigmaX: 10,
                                sigmaY: 10,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEAE4)
                                      .withValues(alpha: 0.82),
                                  borderRadius: BorderRadius.circular(35),
                                  border: Border.all(
                                    color: Colors.white
                                        .withValues(alpha: 0.65),
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildNavItem(
                                      icon: Icons.home_outlined,
                                      selectedIcon: Icons.home_rounded,
                                      label: 'Home',
                                      index: 0,
                                    ),
                                    _buildNavItem(
                                      icon: Icons.favorite_border_rounded,
                                      selectedIcon: Icons.favorite_rounded,
                                      label: 'Favourites',
                                      index: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
