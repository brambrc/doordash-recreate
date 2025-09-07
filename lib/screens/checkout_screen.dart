import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/cart_provider.dart';
import '../providers/restaurant_provider.dart';
import '../models/user.dart';
import '../services/mock_data_service.dart';
import 'payment_screen.dart';
import 'order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final user = MockDataService.getMockUser();
  Address? selectedAddress;
  PaymentMethod? selectedPaymentMethod;
  String? selectedDeliveryTime;
  String specialInstructions = '';
  double tipAmount = 0.0;
  
  final List<String> deliveryTimes = [
    'ASAP (25-35 min)',
    'Schedule for later',
  ];

  final List<double> tipSuggestions = [0.0, 2.0, 3.0, 5.0];

  @override
  void initState() {
    super.initState();
    selectedAddress = user.addresses.firstWhere((addr) => addr.isDefault);
    selectedPaymentMethod = user.paymentMethods.firstWhere((pm) => pm.isDefault);
    selectedDeliveryTime = deliveryTimes.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppColors.background,
      ),
      body: Consumer2<CartProvider, RestaurantProvider>(
        builder: (context, cartProvider, restaurantProvider, child) {
          final cart = cartProvider.cart;
          final restaurant = restaurantProvider.getRestaurantById(cart.restaurantId ?? '');
          
          if (restaurant == null) {
            return const Center(child: Text('Restaurant not found'));
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildDeliverySection(),
                      _buildPaymentSection(),
                      _buildDeliveryTimeSection(),
                      _buildTipSection(cartProvider),
                      _buildSpecialInstructionsSection(),
                      _buildOrderSummary(cartProvider, restaurant),
                    ],
                  ),
                ),
              ),
              _buildCheckoutButton(cartProvider, restaurant),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDeliverySection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Delivery Address',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () {
                  _showAddressSelector();
                },
                child: const Text('Change'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.location_on, color: AppColors.primary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedAddress?.title ?? 'No address selected',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${selectedAddress?.address}, ${selectedAddress?.city}, ${selectedAddress?.state} ${selectedAddress?.zipCode}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Payment Method',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () {
                  _navigateToPaymentMethods();
                },
                child: const Text('Change'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _getPaymentIcon(selectedPaymentMethod?.type ?? 'card'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedPaymentMethod?.displayName ?? 'No payment method',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (selectedPaymentMethod?.type == 'card')
                      Text(
                        'Expires ${selectedPaymentMethod?.expiryDate}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryTimeSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delivery Time',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...deliveryTimes.map((time) {
            return RadioListTile<String>(
              value: time,
              groupValue: selectedDeliveryTime,
              onChanged: (value) {
                setState(() {
                  selectedDeliveryTime = value;
                });
              },
              title: Text(time),
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTipSection(CartProvider cartProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add Tip',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Your courier is making this delivery possible',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: tipSuggestions.map((suggestion) {
              final isSelected = tipAmount == suggestion;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      tipAmount = suggestion;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surfaceGrey,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      suggestion == 0.0 ? 'No tip' : '\$${suggestion.toStringAsFixed(0)}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isSelected ? AppColors.textWhite : AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Custom tip amount',
              prefixText: '\$ ',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final amount = double.tryParse(value);
              if (amount != null) {
                setState(() {
                  tipAmount = amount;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialInstructionsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delivery Instructions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Add delivery instructions (optional)',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            onChanged: (value) {
              specialInstructions = value;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(CartProvider cartProvider, restaurant) {
    final cart = cartProvider.cart;
    final finalTotal = cart.total + tipAmount;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Subtotal', cart.subtotalText),
          const SizedBox(height: 8),
          _buildSummaryRow('Delivery Fee', cart.deliveryFeeText),
          const SizedBox(height: 8),
          _buildSummaryRow('Service Fee', cart.serviceFeeText),
          const SizedBox(height: 8),
          _buildSummaryRow('Tax', cart.taxText),
          if (tipAmount > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow('Tip', '\$${tipAmount.toStringAsFixed(2)}'),
          ],
          if (cart.discount != null) ...[
            const SizedBox(height: 8),
            _buildSummaryRow('Discount', cart.discountText, isDiscount: true),
          ],
          const Divider(height: 24),
          _buildSummaryRow('Total', '\$${finalTotal.toStringAsFixed(2)}', isTotal: true),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false, bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isDiscount ? AppColors.success : AppColors.textPrimary,
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckoutButton(CartProvider cartProvider, restaurant) {
    final cart = cartProvider.cart;
    final finalTotal = cart.total + tipAmount;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [AppShadows.elevated.first],
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            _processPayment(cartProvider, restaurant, finalTotal);
          },
          child: Text('Place Order • \$${finalTotal.toStringAsFixed(2)}'),
        ),
      ),
    );
  }

  Widget _getPaymentIcon(String type) {
    IconData iconData;
    Color color;
    
    switch (type) {
      case 'card':
        iconData = Icons.credit_card;
        color = AppColors.primary;
        break;
      case 'paypal':
        iconData = Icons.account_balance_wallet;
        color = Colors.blue;
        break;
      case 'venmo':
        iconData = Icons.payment;
        color = Colors.blue[700]!;
        break;
      case 'apple_pay':
        iconData = Icons.apple;
        color = Colors.black;
        break;
      case 'google_pay':
        iconData = Icons.account_balance_wallet;
        color = Colors.green;
        break;
      default:
        iconData = Icons.payment;
        color = AppColors.textSecondary;
    }
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(iconData, color: color, size: 24),
    );
  }

  void _showAddressSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Address',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ...user.addresses.map((address) {
              return ListTile(
                leading: Icon(Icons.location_on, color: AppColors.primary),
                title: Text(address.title),
                subtitle: Text('${address.address}, ${address.city}'),
                trailing: selectedAddress?.id == address.id 
                  ? Icon(Icons.check, color: AppColors.primary)
                  : null,
                onTap: () {
                  setState(() {
                    selectedAddress = address;
                  });
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  void _navigateToPaymentMethods() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          onPaymentMethodSelected: (paymentMethod) {
            setState(() {
              selectedPaymentMethod = paymentMethod;
            });
          },
        ),
      ),
    );
  }

  void _processPayment(CartProvider cartProvider, restaurant, double finalTotal) {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    // Simulate payment processing
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context); // Remove loading dialog
      
      // Navigate to order confirmation
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => OrderConfirmationScreen(
            restaurant: restaurant,
            cart: cartProvider.cart,
            tipAmount: tipAmount,
            finalTotal: finalTotal,
            deliveryAddress: selectedAddress!,
            paymentMethod: selectedPaymentMethod!,
            estimatedDeliveryTime: selectedDeliveryTime!,
          ),
        ),
      );
      
      // Clear cart
      cartProvider.clearCart();
    });
  }
}
