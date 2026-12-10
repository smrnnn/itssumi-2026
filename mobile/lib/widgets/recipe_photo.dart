import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/demo_recipe.dart';

class RecipePhoto extends StatelessWidget {
  final DemoRecipe recipe;
  final double height;
  const RecipePhoto({super.key, required this.recipe, this.height = 145});

  Widget _placeholder() => Container(
    height: height,
    width: double.infinity,
    color: AppTheme.surfaceContainer,
    alignment: Alignment.center,
    child: const Icon(Icons.restaurant_menu_rounded,
        size: 48, color: AppTheme.primary),
  );

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: recipe.image == null
        ? _placeholder()
        : Image.asset(recipe.image!, height: height, width: double.infinity,
            fit: BoxFit.cover, semanticLabel: 'Ilustrasi ${recipe.name}',
            errorBuilder: (_, error, stackTrace) => _placeholder()),
  );
}
