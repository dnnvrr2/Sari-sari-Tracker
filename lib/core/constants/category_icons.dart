import 'package:flutter/widgets.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../l10n/app_localizations.dart';

/// Definition of a built-in sari-sari store category.
class BuiltInCategoryDef {
  const BuiltInCategoryDef({
    required this.key,
    required this.defaultName,
    required this.iconKey,
    required this.sortOrder,
  });

  final String key;
  final String defaultName;
  final String iconKey;
  final int sortOrder;
}

/// Curated Phosphor icon registry for built-in and user-created categories.
class CategoryIcons {
  const CategoryIcons._();

  static const List<BuiltInCategoryDef> builtInCategories = [
    BuiltInCategoryDef(
      key: 'drinks',
      defaultName: 'Drinks',
      iconKey: 'drink',
      sortOrder: 10,
    ),
    BuiltInCategoryDef(
      key: 'snacks',
      defaultName: 'Snacks',
      iconKey: 'cookie',
      sortOrder: 20,
    ),
    BuiltInCategoryDef(
      key: 'canned_goods',
      defaultName: 'Canned Goods',
      iconKey: 'package',
      sortOrder: 30,
    ),
    BuiltInCategoryDef(
      key: 'noodles',
      defaultName: 'Noodles',
      iconKey: 'bowl_food',
      sortOrder: 40,
    ),
    BuiltInCategoryDef(
      key: 'coffee_milk',
      defaultName: 'Coffee & Milk',
      iconKey: 'coffee',
      sortOrder: 50,
    ),
    BuiltInCategoryDef(
      key: 'rice_grains',
      defaultName: 'Rice & Grains',
      iconKey: 'grains',
      sortOrder: 60,
    ),
    BuiltInCategoryDef(
      key: 'condiments',
      defaultName: 'Condiments & Cooking',
      iconKey: 'cooking_pot',
      sortOrder: 70,
    ),
    BuiltInCategoryDef(
      key: 'toiletries',
      defaultName: 'Toiletries',
      iconKey: 'drop',
      sortOrder: 80,
    ),
    BuiltInCategoryDef(
      key: 'household',
      defaultName: 'Household',
      iconKey: 'broom',
      sortOrder: 90,
    ),
    BuiltInCategoryDef(
      key: 'other',
      defaultName: 'Other',
      iconKey: 'tag',
      sortOrder: 100,
    ),
  ];

  /// All selectable icon keys for custom categories (and built-ins).
  static final Map<String, IconData> iconsByKey = <String, IconData>{
    'drink': PhosphorIconsRegular.brandy,
    'cookie': PhosphorIconsRegular.cookie,
    'package': PhosphorIconsRegular.package,
    'bowl_food': PhosphorIconsRegular.bowlFood,
    'coffee': PhosphorIconsRegular.coffee,
    'grains': PhosphorIconsRegular.grains,
    'cooking_pot': PhosphorIconsRegular.cookingPot,
    'drop': PhosphorIconsRegular.drop,
    'broom': PhosphorIconsRegular.broom,
    'tag': PhosphorIconsRegular.tag,
    'bread': PhosphorIconsRegular.bread,
    'egg': PhosphorIconsRegular.egg,
    'fish': PhosphorIconsRegular.fish,
    'carrot': PhosphorIconsRegular.carrot,
    'ice_cream': PhosphorIconsRegular.iceCream,
    'pill': PhosphorIconsRegular.pill,
    'pencil': PhosphorIconsRegular.pencilSimple,
    'battery': PhosphorIconsRegular.batteryHigh,
    'phone': PhosphorIconsRegular.deviceMobile,
    'shopping_bag': PhosphorIconsRegular.shoppingBag,
    'basket': PhosphorIconsRegular.basket,
    'storefront': PhosphorIconsRegular.storefront,
    'fork_knife': PhosphorIconsRegular.forkKnife,
    't_shirt': PhosphorIconsRegular.tShirt,
    'lightbulb': PhosphorIconsRegular.lightbulb,
    'star': PhosphorIconsRegular.star,
  };

  static List<String> get selectableKeys => iconsByKey.keys.toList();

  static IconData resolve(String iconKey) {
    return iconsByKey[iconKey] ?? PhosphorIconsRegular.tag;
  }

  /// Returns the localized name for a built-in category, or the user-entered
  /// name verbatim for custom categories.
  static String localizedName({
    required AppLocalizations l10n,
    required bool isBuiltIn,
    required String? builtInKey,
    required String fallbackName,
  }) {
    if (!isBuiltIn || builtInKey == null) return fallbackName;
    switch (builtInKey) {
      case 'drinks':
        return l10n.catDrinks;
      case 'snacks':
        return l10n.catSnacks;
      case 'canned_goods':
        return l10n.catCannedGoods;
      case 'noodles':
        return l10n.catNoodles;
      case 'coffee_milk':
        return l10n.catCoffeeMilk;
      case 'rice_grains':
        return l10n.catRiceGrains;
      case 'condiments':
        return l10n.catCondiments;
      case 'toiletries':
        return l10n.catToiletries;
      case 'household':
        return l10n.catHousehold;
      case 'other':
        return l10n.catOther;
      default:
        return fallbackName;
    }
  }
}
