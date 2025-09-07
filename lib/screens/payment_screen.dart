import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../models/user.dart';
import '../services/mock_data_service.dart';

class PaymentScreen extends StatefulWidget {
  final Function(PaymentMethod) onPaymentMethodSelected;

  const PaymentScreen({
    super.key,
    required this.onPaymentMethodSelected,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final user = MockDataService.getMockUser();
  
  // Credit Card Form
  final _cardFormKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _nameController = TextEditingController();
  
  // Venmo Form
  final _venmoFormKey = GlobalKey<FormState>();
  final _venmoUsernameController = TextEditingController();
  final _venmoPhoneController = TextEditingController();
  
  // PayPal Form
  final _paypalFormKey = GlobalKey<FormState>();
  final _paypalEmailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _nameController.dispose();
    _venmoUsernameController.dispose();
    _venmoPhoneController.dispose();
    _paypalEmailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Methods'),
        backgroundColor: AppColors.background,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Credit Card'),
            Tab(text: 'Venmo'),
            Tab(text: 'PayPal'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Existing Payment Methods
          if (user.paymentMethods.isNotEmpty) _buildExistingMethods(),
          
          // Add New Payment Method
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCreditCardForm(),
                _buildVenmoForm(),
                _buildPayPalForm(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExistingMethods() {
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
          Text(
            'Saved Payment Methods',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ...user.paymentMethods.map((method) {
            return _PaymentMethodTile(
              paymentMethod: method,
              onTap: () {
                widget.onPaymentMethodSelected(method);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildCreditCardForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _cardFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Credit Card',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            
            // Card Number
            TextFormField(
              controller: _cardNumberController,
              decoration: const InputDecoration(
                labelText: 'Card Number',
                hintText: '1234 5678 9012 3456',
                prefixIcon: Icon(Icons.credit_card),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _CardNumberFormatter(),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter card number';
                }
                if (value.replaceAll(' ', '').length != 16) {
                  return 'Card number must be 16 digits';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Cardholder Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Cardholder Name',
                hintText: 'John Doe',
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter cardholder name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                // Expiry Date
                Expanded(
                  child: TextFormField(
                    controller: _expiryController,
                    decoration: const InputDecoration(
                      labelText: 'Expiry Date',
                      hintText: 'MM/YY',
                      prefixIcon: Icon(Icons.calendar_month),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      _ExpiryDateFormatter(),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter expiry date';
                      }
                      if (value.length != 5) {
                        return 'Enter valid expiry date';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                
                // CVV
                Expanded(
                  child: TextFormField(
                    controller: _cvvController,
                    decoration: const InputDecoration(
                      labelText: 'CVV',
                      hintText: '123',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter CVV';
                      }
                      if (value.length != 3) {
                        return 'CVV must be 3 digits';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveCreditCard,
                child: const Text('Add Credit Card'),
              ),
            ),
            
            const SizedBox(height: 16),
            
            _buildSecurityInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildVenmoForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _venmoFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connect Venmo Account',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF3D95CE).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF3D95CE)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3D95CE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.payment,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Venmo',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF3D95CE),
                          ),
                        ),
                        Text(
                          'Fast, safe, social payments',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Venmo Username
            TextFormField(
              controller: _venmoUsernameController,
              decoration: const InputDecoration(
                labelText: 'Venmo Username',
                hintText: '@username',
                prefixIcon: Icon(Icons.alternate_email),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter Venmo username';
                }
                if (!value.startsWith('@')) {
                  return 'Username must start with @';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Phone Number
            TextFormField(
              controller: _venmoPhoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: '(555) 123-4567',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _PhoneNumberFormatter(),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _connectVenmo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3D95CE),
                ),
                child: const Text('Connect Venmo Account'),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'By connecting your Venmo account, you agree to Venmo\'s Terms of Service and Privacy Policy.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPayPalForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _paypalFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connect PayPal Account',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0070BA).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF0070BA)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0070BA),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PayPal',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0070BA),
                          ),
                        ),
                        Text(
                          'The safer, easier way to pay',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // PayPal Email
            TextFormField(
              controller: _paypalEmailController,
              decoration: const InputDecoration(
                labelText: 'PayPal Email',
                hintText: 'your.email@example.com',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter PayPal email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _connectPayPal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0070BA),
                ),
                child: const Text('Connect PayPal Account'),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'By connecting your PayPal account, you agree to PayPal\'s User Agreement and Privacy Policy.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.successLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.security, color: AppColors.success),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your payment information is encrypted and secure',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _saveCreditCard() {
    if (_cardFormKey.currentState!.validate()) {
      // Create mock payment method
      final newPaymentMethod = PaymentMethod(
        id: 'card_${DateTime.now().millisecondsSinceEpoch}',
        type: 'card',
        cardNumber: _cardNumberController.text.replaceAll(' ', ''),
        cardHolderName: _nameController.text,
        expiryDate: _expiryController.text,
        cvv: _cvvController.text,
      );
      
      widget.onPaymentMethodSelected(newPaymentMethod);
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Credit card added successfully!')),
      );
    }
  }

  void _connectVenmo() {
    if (_venmoFormKey.currentState!.validate()) {
      // Simulate Venmo connection
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context); // Remove loading
        
        final newPaymentMethod = PaymentMethod(
          id: 'venmo_${DateTime.now().millisecondsSinceEpoch}',
          type: 'venmo',
        );
        
        widget.onPaymentMethodSelected(newPaymentMethod);
        Navigator.pop(context);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Venmo account connected successfully!')),
        );
      });
    }
  }

  void _connectPayPal() {
    if (_paypalFormKey.currentState!.validate()) {
      // Simulate PayPal connection
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context); // Remove loading
        
        final newPaymentMethod = PaymentMethod(
          id: 'paypal_${DateTime.now().millisecondsSinceEpoch}',
          type: 'paypal',
        );
        
        widget.onPaymentMethodSelected(newPaymentMethod);
        Navigator.pop(context);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PayPal account connected successfully!')),
        );
      });
    }
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final PaymentMethod paymentMethod;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.paymentMethod,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: _getPaymentIcon(),
        title: Text(paymentMethod.displayName),
        subtitle: _getSubtitle(),
        trailing: paymentMethod.isDefault
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'DEFAULT',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : const Icon(Icons.chevron_right),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  Widget _getPaymentIcon() {
    IconData iconData;
    Color color;
    
    switch (paymentMethod.type) {
      case 'card':
        iconData = Icons.credit_card;
        color = AppColors.primary;
        break;
      case 'paypal':
        iconData = Icons.account_balance_wallet;
        color = const Color(0xFF0070BA);
        break;
      case 'venmo':
        iconData = Icons.payment;
        color = const Color(0xFF3D95CE);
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
      child: Icon(iconData, color: color),
    );
  }

  Widget? _getSubtitle() {
    if (paymentMethod.type == 'card' && paymentMethod.expiryDate != null) {
      return Text('Expires ${paymentMethod.expiryDate}');
    }
    return null;
  }
}

// Input Formatters
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }
    
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll('/', '');
    final buffer = StringBuffer();
    
    for (int i = 0; i < text.length && i < 4; i++) {
      if (i == 2) {
        buffer.write('/');
      }
      buffer.write(text[i]);
    }
    
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    final buffer = StringBuffer();
    
    for (int i = 0; i < text.length && i < 10; i++) {
      if (i == 0) {
        buffer.write('(');
      } else if (i == 3) {
        buffer.write(') ');
      } else if (i == 6) {
        buffer.write('-');
      }
      buffer.write(text[i]);
    }
    
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}
