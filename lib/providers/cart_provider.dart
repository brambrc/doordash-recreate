import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/food_item.dart';

class CartProvider extends ChangeNotifier {
  Cart _cart = Cart.empty();

  Cart get cart => _cart;
  
  bool get hasItems => _cart.isNotEmpty;
  int get itemCount => _cart.totalItems;
  double get total => _cart.total;
  String get totalText => _cart.totalText;
  String? get restaurantId => _cart.restaurantId;

  void addItem({
    required FoodItem foodItem,
    required String restaurantId,
    int quantity = 1,
    List<CartItemOption> selectedOptions = const [],
    List<CartItemAddon> selectedAddons = const [],
    String? specialInstructions,
  }) {
    try {
      final cartItem = CartItem.fromFoodItem(
        foodItem: foodItem,
        restaurantId: restaurantId,
        quantity: quantity,
        selectedOptions: selectedOptions,
        selectedAddons: selectedAddons,
        specialInstructions: specialInstructions,
      );

      _cart = _cart.addItem(cartItem);
      notifyListeners();
    } catch (e) {
      // Handle error - typically when trying to add items from different restaurants
      rethrow;
    }
  }

  void removeItem(String cartItemId) {
    _cart = _cart.removeItem(cartItemId);
    notifyListeners();
  }

  void updateItemQuantity(String cartItemId, int quantity) {
    _cart = _cart.updateItemQuantity(cartItemId, quantity);
    notifyListeners();
  }

  void clearCart() {
    _cart = _cart.clear();
    notifyListeners();
  }

  void applyPromoCode(String code, double discountAmount) {
    _cart = _cart.applyPromoCode(code, discountAmount);
    notifyListeners();
  }

  void removePromoCode() {
    _cart = _cart.removePromoCode();
    notifyListeners();
  }

  bool canAddFromRestaurant(String restaurantId) {
    return _cart.canAddItem(restaurantId);
  }

  CartItem? getItem(String cartItemId) {
    try {
      return _cart.items.firstWhere((item) => item.id == cartItemId);
    } catch (e) {
      return null;
    }
  }

  int getItemQuantity(String foodItemId, {
    List<CartItemOption> selectedOptions = const [],
    List<CartItemAddon> selectedAddons = const [],
    String? specialInstructions,
  }) {
    for (final item in _cart.items) {
      if (item.foodItemId == foodItemId) {
        // Create a temporary cart item to check configuration
        final tempItem = CartItem(
          id: 'temp',
          foodItemId: foodItemId,
          restaurantId: item.restaurantId,
          name: item.name,
          description: item.description,
          basePrice: item.basePrice,
          imageUrl: item.imageUrl,
          quantity: 1,
          selectedOptions: selectedOptions,
          selectedAddons: selectedAddons,
          specialInstructions: specialInstructions,
        );
        
        if (item.isSameConfiguration(tempItem)) {
          return item.quantity;
        }
      }
    }
    return 0;
  }

  double getSubtotal() => _cart.subtotal;
  double getDeliveryFee() => _cart.deliveryFee;
  double getServiceFee() => _cart.serviceFee;
  double getTax() => _cart.tax;
  double getDiscount() => _cart.discount ?? 0.0;

  String getSubtotalText() => _cart.subtotalText;
  String getDeliveryFeeText() => _cart.deliveryFeeText;
  String getServiceFeeText() => _cart.serviceFeeText;
  String getTaxText() => _cart.taxText;
  String getDiscountText() => _cart.discountText;

  // Calculate estimated delivery time based on restaurant and current time
  String getEstimatedDeliveryTime() {
    // This would typically be calculated based on restaurant data and current time
    final now = DateTime.now();
    final estimatedTime = now.add(Duration(minutes: 35)); // Default 35 minutes
    final hour = estimatedTime.hour;
    final minute = estimatedTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    
    return '$displayHour:$minute $period';
  }

  // Check if current cart meets minimum order requirement
  bool meetsMinimumOrder(double minimumOrder) {
    return _cart.subtotal >= minimumOrder;
  }

  // Get amount needed to meet minimum order
  double getAmountNeededForMinimum(double minimumOrder) {
    final needed = minimumOrder - _cart.subtotal;
    return needed > 0 ? needed : 0.0;
  }
}
