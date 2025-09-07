import 'food_item.dart';
import 'restaurant.dart';

class Cart {
  final List<CartItem> items;
  final String? restaurantId;
  final String? promoCode;
  final double? discount;

  const Cart({
    required this.items,
    this.restaurantId,
    this.promoCode,
    this.discount,
  });

  factory Cart.empty() {
    return const Cart(items: []);
  }

  Cart copyWith({
    List<CartItem>? items,
    String? restaurantId,
    String? promoCode,
    double? discount,
  }) {
    return Cart(
      items: items ?? this.items,
      restaurantId: restaurantId ?? this.restaurantId,
      promoCode: promoCode ?? this.promoCode,
      discount: discount ?? this.discount,
    );
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
  
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get deliveryFee {
    // This would typically come from the restaurant data
    return subtotal >= 15.0 ? 0.0 : 2.99;
  }

  double get serviceFee {
    return subtotal * 0.15; // 15% service fee
  }

  double get tax {
    return subtotal * 0.08; // 8% tax
  }

  double get total {
    double total = subtotal + deliveryFee + serviceFee + tax;
    if (discount != null) {
      total -= discount!;
    }
    return total;
  }

  String get subtotalText => '\$${subtotal.toStringAsFixed(2)}';
  String get deliveryFeeText => deliveryFee == 0.0 ? 'Free' : '\$${deliveryFee.toStringAsFixed(2)}';
  String get serviceFeeText => '\$${serviceFee.toStringAsFixed(2)}';
  String get taxText => '\$${tax.toStringAsFixed(2)}';
  String get totalText => '\$${total.toStringAsFixed(2)}';
  String get discountText => discount != null ? '-\$${discount!.toStringAsFixed(2)}' : '';

  bool canAddItem(String itemRestaurantId) {
    if (restaurantId == null) return true;
    return restaurantId == itemRestaurantId;
  }

  Cart addItem(CartItem item) {
    if (!canAddItem(item.restaurantId)) {
      throw Exception('Cannot add items from different restaurants');
    }

    final existingItemIndex = items.indexWhere((cartItem) => 
      cartItem.foodItemId == item.foodItemId && 
      cartItem.isSameConfiguration(item)
    );

    List<CartItem> newItems;
    if (existingItemIndex != -1) {
      newItems = List.from(items);
      newItems[existingItemIndex] = newItems[existingItemIndex].copyWith(
        quantity: newItems[existingItemIndex].quantity + item.quantity,
      );
    } else {
      newItems = [...items, item];
    }

    return copyWith(
      items: newItems,
      restaurantId: restaurantId ?? item.restaurantId,
    );
  }

  Cart removeItem(String cartItemId) {
    final newItems = items.where((item) => item.id != cartItemId).toList();
    return copyWith(
      items: newItems,
      restaurantId: newItems.isEmpty ? null : restaurantId,
    );
  }

  Cart updateItemQuantity(String cartItemId, int quantity) {
    if (quantity <= 0) {
      return removeItem(cartItemId);
    }

    final newItems = items.map((item) {
      if (item.id == cartItemId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();

    return copyWith(items: newItems);
  }

  Cart clear() {
    return Cart.empty();
  }

  Cart applyPromoCode(String code, double discountAmount) {
    return copyWith(
      promoCode: code,
      discount: discountAmount,
    );
  }

  Cart removePromoCode() {
    return copyWith(
      promoCode: null,
      discount: null,
    );
  }
}

class CartItem {
  final String id;
  final String foodItemId;
  final String restaurantId;
  final String name;
  final String description;
  final double basePrice;
  final String imageUrl;
  final int quantity;
  final List<CartItemOption> selectedOptions;
  final List<CartItemAddon> selectedAddons;
  final String? specialInstructions;

  const CartItem({
    required this.id,
    required this.foodItemId,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.imageUrl,
    required this.quantity,
    required this.selectedOptions,
    required this.selectedAddons,
    this.specialInstructions,
  });

  factory CartItem.fromFoodItem({
    required FoodItem foodItem,
    required String restaurantId,
    required int quantity,
    required List<CartItemOption> selectedOptions,
    required List<CartItemAddon> selectedAddons,
    String? specialInstructions,
  }) {
    return CartItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      foodItemId: foodItem.id,
      restaurantId: restaurantId,
      name: foodItem.name,
      description: foodItem.description,
      basePrice: foodItem.price,
      imageUrl: foodItem.imageUrl,
      quantity: quantity,
      selectedOptions: selectedOptions,
      selectedAddons: selectedAddons,
      specialInstructions: specialInstructions,
    );
  }

  CartItem copyWith({
    String? id,
    String? foodItemId,
    String? restaurantId,
    String? name,
    String? description,
    double? basePrice,
    String? imageUrl,
    int? quantity,
    List<CartItemOption>? selectedOptions,
    List<CartItemAddon>? selectedAddons,
    String? specialInstructions,
  }) {
    return CartItem(
      id: id ?? this.id,
      foodItemId: foodItemId ?? this.foodItemId,
      restaurantId: restaurantId ?? this.restaurantId,
      name: name ?? this.name,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      imageUrl: imageUrl ?? this.imageUrl,
      quantity: quantity ?? this.quantity,
      selectedOptions: selectedOptions ?? this.selectedOptions,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }

  double get optionsPrice {
    return selectedOptions.fold(0.0, (sum, option) => 
      sum + option.choices.fold(0.0, (choiceSum, choice) => choiceSum + choice.price)
    );
  }

  double get addonsPrice {
    return selectedAddons.fold(0.0, (sum, addon) => sum + (addon.price * addon.quantity));
  }

  double get itemPrice {
    return basePrice + optionsPrice + addonsPrice;
  }

  double get totalPrice {
    return itemPrice * quantity;
  }

  String get itemPriceText => '\$${itemPrice.toStringAsFixed(2)}';
  String get totalPriceText => '\$${totalPrice.toStringAsFixed(2)}';

  bool isSameConfiguration(CartItem other) {
    if (selectedOptions.length != other.selectedOptions.length ||
        selectedAddons.length != other.selectedAddons.length) {
      return false;
    }

    // Compare selected options
    for (int i = 0; i < selectedOptions.length; i++) {
      if (!selectedOptions[i].isEqual(other.selectedOptions[i])) {
        return false;
      }
    }

    // Compare selected addons
    for (int i = 0; i < selectedAddons.length; i++) {
      if (!selectedAddons[i].isEqual(other.selectedAddons[i])) {
        return false;
      }
    }

    return specialInstructions == other.specialInstructions;
  }

  String get customizationText {
    final customizations = <String>[];
    
    for (final option in selectedOptions) {
      for (final choice in option.choices) {
        customizations.add(choice.name);
      }
    }
    
    for (final addon in selectedAddons) {
      if (addon.quantity > 1) {
        customizations.add('${addon.quantity}x ${addon.name}');
      } else {
        customizations.add(addon.name);
      }
    }
    
    return customizations.join(', ');
  }
}

class CartItemOption {
  final String optionId;
  final String optionName;
  final List<CartItemChoice> choices;

  const CartItemOption({
    required this.optionId,
    required this.optionName,
    required this.choices,
  });

  bool isEqual(CartItemOption other) {
    if (optionId != other.optionId || choices.length != other.choices.length) {
      return false;
    }
    
    for (int i = 0; i < choices.length; i++) {
      if (!choices[i].isEqual(other.choices[i])) {
        return false;
      }
    }
    
    return true;
  }
}

class CartItemChoice {
  final String choiceId;
  final String name;
  final double price;

  const CartItemChoice({
    required this.choiceId,
    required this.name,
    required this.price,
  });

  bool isEqual(CartItemChoice other) {
    return choiceId == other.choiceId && price == other.price;
  }

  String get priceText {
    return price == 0.0 ? '' : '+\$${price.toStringAsFixed(2)}';
  }
}

class CartItemAddon {
  final String addonId;
  final String name;
  final double price;
  final int quantity;

  const CartItemAddon({
    required this.addonId,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  bool isEqual(CartItemAddon other) {
    return addonId == other.addonId && 
           price == other.price && 
           quantity == other.quantity;
  }

  double get totalPrice => price * quantity;
  String get totalPriceText => '+\$${totalPrice.toStringAsFixed(2)}';
}
