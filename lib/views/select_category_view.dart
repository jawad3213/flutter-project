import 'package:flutter/material.dart';

import '../controllers/category_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../core/utils/color_utils.dart';
import '../models/app_database.dart' as db;
import 'categories_view.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/async_error_view.dart';
import 'widgets/rounded_top_header.dart';

class SelectCategoryView extends StatelessWidget {
  const SelectCategoryView({
    super.key,
    required this.entryType,
    this.selectedCategoryId,
  });

  final String entryType;
  final String? selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final CategoryController controller = AppScope.of(
      context,
    ).categoryController;

    return Scaffold(
      backgroundColor: const Color(0xFF11140C),
      body: Column(
        children: <Widget>[
          RoundedTopHeader(
            title: 'Choisir une catégorie',
            leading: AppBackIconButton(
              onPressed: () => Navigator.of(context).pop(),
              color: Colors.white,
            ),
          ),
          Expanded(
            child: StreamBuilder<List<db.Category>>(
              stream: controller.watchCategories(entryType),
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<List<db.Category>> snapshot,
                  ) {
                    if (snapshot.hasError) {
                      return const AsyncErrorView(
                        message: 'Impossible de charger les catégories.',
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final List<db.Category> categories = snapshot.data!;
                    return GridView.builder(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisExtent: 102,
                            mainAxisSpacing: 18,
                            crossAxisSpacing: 8,
                          ),
                      itemCount: categories.length + 1,
                      itemBuilder: (BuildContext context, int index) {
                        if (index == categories.length) {
                          return _CreateCategoryButton(
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => CategoriesView(
                                  initialEntryType: entryType,
                                  popAfterCreate: true,
                                ),
                              ),
                            ),
                          );
                        }
                        final db.Category category = categories[index];
                        return _CategoryItem(
                          category: category,
                          isSelected: category.id == selectedCategoryId,
                          onTap: () => Navigator.of(context).pop(category),
                        );
                      },
                    );
                  },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final db.Category category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = AppColorUtils.fromHex(category.colorHex);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: <Widget>[
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.white : Colors.white12,
                width: isSelected ? 2.5 : 1,
              ),
            ),
            child: Icon(
              _categoryIcon(category.iconName),
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            category.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white,
              fontSize: 11,
              height: 1.15,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateCategoryButton extends StatelessWidget {
  const _CreateCategoryButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: <Widget>[
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFF344139),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.secondary, width: 1.5),
            ),
            child: const Icon(
              Icons.add_rounded,
              color: AppColors.secondary,
              size: 32,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Créer',
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _categoryIcon(String? iconName) {
  return switch (iconName?.toLowerCase()) {
    'restaurant' || 'local_cafe' => Icons.restaurant_rounded,
    'directions_car' => Icons.directions_car_rounded,
    'home' => Icons.home_rounded,
    'sports_esports' => Icons.sports_esports_rounded,
    'favorite' => Icons.favorite_rounded,
    'shopping_bag' || 'shopping_cart' => Icons.shopping_bag_rounded,
    'school' => Icons.school_rounded,
    'receipt_long' => Icons.receipt_long_rounded,
    'account_balance' => Icons.account_balance_rounded,
    'computer' => Icons.computer_rounded,
    'card_giftcard' => Icons.card_giftcard_rounded,
    'trending_up' => Icons.trending_up_rounded,
    _ => Icons.category_rounded,
  };
}
