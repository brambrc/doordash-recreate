class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final List<String> tags;
  final bool isVegetarian;
  final bool isVegan;
  final bool isGlutenFree;
  final bool isSpicy;
  final bool isPopular;
  final bool isAvailable;
  final int preparationTime; // in minutes
  final double? rating;
  final int? reviewCount;
  final List<FoodItemOption> options;
  final List<FoodItemAddon> addons;
  final NutritionalInfo? nutritionalInfo;

  const FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.tags,
    this.isVegetarian = false,
    this.isVegan = false,
    this.isGlutenFree = false,
    this.isSpicy = false,
    this.isPopular = false,
    this.isAvailable = true,
    required this.preparationTime,
    this.rating,
    this.reviewCount,
    required this.options,
    required this.addons,
    this.nutritionalInfo,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      imageUrl: json['imageUrl'],
      category: json['category'],
      tags: List<String>.from(json['tags']),
      isVegetarian: json['isVegetarian'] ?? false,
      isVegan: json['isVegan'] ?? false,
      isGlutenFree: json['isGlutenFree'] ?? false,
      isSpicy: json['isSpicy'] ?? false,
      isPopular: json['isPopular'] ?? false,
      isAvailable: json['isAvailable'] ?? true,
      preparationTime: json['preparationTime'],
      rating: json['rating']?.toDouble(),
      reviewCount: json['reviewCount'],
      options: (json['options'] as List)
          .map((option) => FoodItemOption.fromJson(option))
          .toList(),
      addons: (json['addons'] as List)
          .map((addon) => FoodItemAddon.fromJson(addon))
          .toList(),
      nutritionalInfo: json['nutritionalInfo'] != null
          ? NutritionalInfo.fromJson(json['nutritionalInfo'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'tags': tags,
      'isVegetarian': isVegetarian,
      'isVegan': isVegan,
      'isGlutenFree': isGlutenFree,
      'isSpicy': isSpicy,
      'isPopular': isPopular,
      'isAvailable': isAvailable,
      'preparationTime': preparationTime,
      'rating': rating,
      'reviewCount': reviewCount,
      'options': options.map((option) => option.toJson()).toList(),
      'addons': addons.map((addon) => addon.toJson()).toList(),
      'nutritionalInfo': nutritionalInfo?.toJson(),
    };
  }

  String get priceText => '\$${price.toStringAsFixed(2)}';

  List<String> get dietaryTags {
    final tags = <String>[];
    if (isVegetarian) tags.add('Vegetarian');
    if (isVegan) tags.add('Vegan');
    if (isGlutenFree) tags.add('Gluten-Free');
    if (isSpicy) tags.add('Spicy');
    return tags;
  }
}

class FoodItemOption {
  final String id;
  final String name;
  final String type; // 'single', 'multiple'
  final bool isRequired;
  final int? minSelections;
  final int? maxSelections;
  final List<OptionChoice> choices;

  const FoodItemOption({
    required this.id,
    required this.name,
    required this.type,
    this.isRequired = false,
    this.minSelections,
    this.maxSelections,
    required this.choices,
  });

  factory FoodItemOption.fromJson(Map<String, dynamic> json) {
    return FoodItemOption(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      isRequired: json['isRequired'] ?? false,
      minSelections: json['minSelections'],
      maxSelections: json['maxSelections'],
      choices: (json['choices'] as List)
          .map((choice) => OptionChoice.fromJson(choice))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'isRequired': isRequired,
      'minSelections': minSelections,
      'maxSelections': maxSelections,
      'choices': choices.map((choice) => choice.toJson()).toList(),
    };
  }
}

class OptionChoice {
  final String id;
  final String name;
  final double price;
  final bool isDefault;

  const OptionChoice({
    required this.id,
    required this.name,
    required this.price,
    this.isDefault = false,
  });

  factory OptionChoice.fromJson(Map<String, dynamic> json) {
    return OptionChoice(
      id: json['id'],
      name: json['name'],
      price: json['price'].toDouble(),
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'isDefault': isDefault,
    };
  }

  String get priceText {
    return price == 0.0 ? '' : '+\$${price.toStringAsFixed(2)}';
  }
}

class FoodItemAddon {
  final String id;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final bool isAvailable;

  const FoodItemAddon({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    this.isAvailable = true,
  });

  factory FoodItemAddon.fromJson(Map<String, dynamic> json) {
    return FoodItemAddon(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      imageUrl: json['imageUrl'],
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
    };
  }

  String get priceText => '+\$${price.toStringAsFixed(2)}';
}

class NutritionalInfo {
  final int calories;
  final double protein; // in grams
  final double carbs; // in grams
  final double fat; // in grams
  final double fiber; // in grams
  final double sugar; // in grams
  final int sodium; // in mg

  const NutritionalInfo({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.sugar,
    required this.sodium,
  });

  factory NutritionalInfo.fromJson(Map<String, dynamic> json) {
    return NutritionalInfo(
      calories: json['calories'],
      protein: json['protein'].toDouble(),
      carbs: json['carbs'].toDouble(),
      fat: json['fat'].toDouble(),
      fiber: json['fiber'].toDouble(),
      sugar: json['sugar'].toDouble(),
      sodium: json['sodium'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
    };
  }
}
