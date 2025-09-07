import 'food_item.dart';
import 'restaurant.dart';
import 'user.dart';

class Order {
  final String id;
  final String userId;
  final String restaurantId;
  final List<OrderItem> items;
  final OrderStatus status;
  final Address deliveryAddress;
  final PaymentMethod paymentMethod;
  final double subtotal;
  final double deliveryFee;
  final double serviceFee;
  final double tax;
  final double tip;
  final double total;
  final DateTime orderTime;
  final DateTime? estimatedDeliveryTime;
  final DateTime? actualDeliveryTime;
  final String? specialInstructions;
  final String? promoCode;
  final double? discount;
  final OrderTracking tracking;

  const Order({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.items,
    required this.status,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.tax,
    required this.tip,
    required this.total,
    required this.orderTime,
    this.estimatedDeliveryTime,
    this.actualDeliveryTime,
    this.specialInstructions,
    this.promoCode,
    this.discount,
    required this.tracking,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      userId: json['userId'],
      restaurantId: json['restaurantId'],
      items: (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList(),
      status: OrderStatus.values.firstWhere(
        (status) => status.name == json['status'],
      ),
      deliveryAddress: Address.fromJson(json['deliveryAddress']),
      paymentMethod: PaymentMethod.fromJson(json['paymentMethod']),
      subtotal: json['subtotal'].toDouble(),
      deliveryFee: json['deliveryFee'].toDouble(),
      serviceFee: json['serviceFee'].toDouble(),
      tax: json['tax'].toDouble(),
      tip: json['tip'].toDouble(),
      total: json['total'].toDouble(),
      orderTime: DateTime.parse(json['orderTime']),
      estimatedDeliveryTime: json['estimatedDeliveryTime'] != null
          ? DateTime.parse(json['estimatedDeliveryTime'])
          : null,
      actualDeliveryTime: json['actualDeliveryTime'] != null
          ? DateTime.parse(json['actualDeliveryTime'])
          : null,
      specialInstructions: json['specialInstructions'],
      promoCode: json['promoCode'],
      discount: json['discount']?.toDouble(),
      tracking: OrderTracking.fromJson(json['tracking']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'restaurantId': restaurantId,
      'items': items.map((item) => item.toJson()).toList(),
      'status': status.name,
      'deliveryAddress': deliveryAddress.toJson(),
      'paymentMethod': paymentMethod.toJson(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'serviceFee': serviceFee,
      'tax': tax,
      'tip': tip,
      'total': total,
      'orderTime': orderTime.toIso8601String(),
      'estimatedDeliveryTime': estimatedDeliveryTime?.toIso8601String(),
      'actualDeliveryTime': actualDeliveryTime?.toIso8601String(),
      'specialInstructions': specialInstructions,
      'promoCode': promoCode,
      'discount': discount,
      'tracking': tracking.toJson(),
    };
  }

  String get statusText {
    switch (status) {
      case OrderStatus.placed:
        return 'Order Placed';
      case OrderStatus.confirmed:
        return 'Order Confirmed';
      case OrderStatus.preparing:
        return 'Preparing Your Order';
      case OrderStatus.ready:
        return 'Ready for Pickup';
      case OrderStatus.pickedUp:
        return 'On the Way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get totalText => '\$${total.toStringAsFixed(2)}';
  String get subtotalText => '\$${subtotal.toStringAsFixed(2)}';
  String get deliveryFeeText => '\$${deliveryFee.toStringAsFixed(2)}';
  String get serviceFeeText => '\$${serviceFee.toStringAsFixed(2)}';
  String get taxText => '\$${tax.toStringAsFixed(2)}';
  String get tipText => '\$${tip.toStringAsFixed(2)}';
  String get discountText => discount != null ? '-\$${discount!.toStringAsFixed(2)}' : '';

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
}

enum OrderStatus {
  placed,
  confirmed,
  preparing,
  ready,
  pickedUp,
  delivered,
  cancelled,
}

class OrderItem {
  final String id;
  final String foodItemId;
  final String name;
  final String description;
  final double basePrice;
  final String imageUrl;
  final int quantity;
  final List<SelectedOption> selectedOptions;
  final List<SelectedAddon> selectedAddons;
  final String? specialInstructions;
  final double totalPrice;

  const OrderItem({
    required this.id,
    required this.foodItemId,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.imageUrl,
    required this.quantity,
    required this.selectedOptions,
    required this.selectedAddons,
    this.specialInstructions,
    required this.totalPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      foodItemId: json['foodItemId'],
      name: json['name'],
      description: json['description'],
      basePrice: json['basePrice'].toDouble(),
      imageUrl: json['imageUrl'],
      quantity: json['quantity'],
      selectedOptions: (json['selectedOptions'] as List)
          .map((option) => SelectedOption.fromJson(option))
          .toList(),
      selectedAddons: (json['selectedAddons'] as List)
          .map((addon) => SelectedAddon.fromJson(addon))
          .toList(),
      specialInstructions: json['specialInstructions'],
      totalPrice: json['totalPrice'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'foodItemId': foodItemId,
      'name': name,
      'description': description,
      'basePrice': basePrice,
      'imageUrl': imageUrl,
      'quantity': quantity,
      'selectedOptions': selectedOptions.map((option) => option.toJson()).toList(),
      'selectedAddons': selectedAddons.map((addon) => addon.toJson()).toList(),
      'specialInstructions': specialInstructions,
      'totalPrice': totalPrice,
    };
  }

  String get totalPriceText => '\$${totalPrice.toStringAsFixed(2)}';
  String get basePriceText => '\$${basePrice.toStringAsFixed(2)}';
}

class SelectedOption {
  final String optionId;
  final String optionName;
  final List<SelectedChoice> choices;

  const SelectedOption({
    required this.optionId,
    required this.optionName,
    required this.choices,
  });

  factory SelectedOption.fromJson(Map<String, dynamic> json) {
    return SelectedOption(
      optionId: json['optionId'],
      optionName: json['optionName'],
      choices: (json['choices'] as List)
          .map((choice) => SelectedChoice.fromJson(choice))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'optionId': optionId,
      'optionName': optionName,
      'choices': choices.map((choice) => choice.toJson()).toList(),
    };
  }
}

class SelectedChoice {
  final String choiceId;
  final String choiceName;
  final double price;

  const SelectedChoice({
    required this.choiceId,
    required this.choiceName,
    required this.price,
  });

  factory SelectedChoice.fromJson(Map<String, dynamic> json) {
    return SelectedChoice(
      choiceId: json['choiceId'],
      choiceName: json['choiceName'],
      price: json['price'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'choiceId': choiceId,
      'choiceName': choiceName,
      'price': price,
    };
  }

  String get priceText {
    return price == 0.0 ? '' : '+\$${price.toStringAsFixed(2)}';
  }
}

class SelectedAddon {
  final String addonId;
  final String addonName;
  final double price;
  final int quantity;

  const SelectedAddon({
    required this.addonId,
    required this.addonName,
    required this.price,
    this.quantity = 1,
  });

  factory SelectedAddon.fromJson(Map<String, dynamic> json) {
    return SelectedAddon(
      addonId: json['addonId'],
      addonName: json['addonName'],
      price: json['price'].toDouble(),
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addonId': addonId,
      'addonName': addonName,
      'price': price,
      'quantity': quantity,
    };
  }

  double get totalPrice => price * quantity;
  String get totalPriceText => '+\$${totalPrice.toStringAsFixed(2)}';
}

class OrderTracking {
  final List<TrackingStep> steps;
  final int currentStep;
  final String? driverName;
  final String? driverPhone;
  final String? driverImage;
  final double? driverLatitude;
  final double? driverLongitude;

  const OrderTracking({
    required this.steps,
    required this.currentStep,
    this.driverName,
    this.driverPhone,
    this.driverImage,
    this.driverLatitude,
    this.driverLongitude,
  });

  factory OrderTracking.fromJson(Map<String, dynamic> json) {
    return OrderTracking(
      steps: (json['steps'] as List)
          .map((step) => TrackingStep.fromJson(step))
          .toList(),
      currentStep: json['currentStep'],
      driverName: json['driverName'],
      driverPhone: json['driverPhone'],
      driverImage: json['driverImage'],
      driverLatitude: json['driverLatitude']?.toDouble(),
      driverLongitude: json['driverLongitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'steps': steps.map((step) => step.toJson()).toList(),
      'currentStep': currentStep,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'driverImage': driverImage,
      'driverLatitude': driverLatitude,
      'driverLongitude': driverLongitude,
    };
  }
}

class TrackingStep {
  final String title;
  final String description;
  final DateTime? completedAt;
  final bool isCompleted;

  const TrackingStep({
    required this.title,
    required this.description,
    this.completedAt,
    required this.isCompleted,
  });

  factory TrackingStep.fromJson(Map<String, dynamic> json) {
    return TrackingStep(
      title: json['title'],
      description: json['description'],
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      isCompleted: json['isCompleted'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'completedAt': completedAt?.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }
}
