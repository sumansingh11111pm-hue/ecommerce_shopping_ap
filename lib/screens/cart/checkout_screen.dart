import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/address_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _pinController = TextEditingController();

  String _paymentMethod = 'Cash on Delivery';
  bool _isPlacingOrder = false;
  bool _isLoadingAddress = true;

  static const Color primaryColor = Color(0xFF635BFF);

  @override
  void initState() {
    super.initState();
    _loadDefaultAddress();
  }

  // Load saved default address into checkout fields.
  Future<void> _loadDefaultAddress() async {
    try {
      final addressProvider = context.read<AddressProvider>();

      await addressProvider.loadAddresses();

      if (!mounted) return;

      final address = addressProvider.defaultAddress;

      if (address != null) {
        _nameController.text = address.fullName;
        _phoneController.text = address.phone;
        _addressController.text = address.addressLine;
        _cityController.text = '${address.city}, ${address.state}';
        _pinController.text = address.postalCode;
      }
    } catch (e) {
      debugPrint('Error loading default address: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingAddress = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_isPlacingOrder) return;

    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();

    if (!cart.isLoaded || cart.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your cart is empty. Add products first.'),
        ),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final now = DateTime.now();
      final orderId = 'SE${now.millisecondsSinceEpoch}';

      final fullAddress = [
        _addressController.text.trim(),
        _cityController.text.trim(),
        _pinController.text.trim(),
      ].where((part) => part.isNotEmpty).join(', ');

      final order = OrderModel(
        id: orderId,
        items: cart.cartItems.map((item) {
          return OrderLineItem(
            productId: item.product.id,
            title: item.product.title,
            thumbnail: item.product.thumbnail,
            price: item.product.price,
            quantity: item.quantity,
          );
        }).toList(),
        customerName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: fullAddress,
        paymentMethod: _paymentMethod,
        total: cart.totalAmount,
        createdAt: now,
        status: 'Order Placed',
      );

      // Wait until the order save operation completes.
      await orderProvider.placeOrder(order);

      if (!mounted) return;

      // Clear the cart after saving the order.
      cart.clearCart();

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unable to place order: $e')));
    } finally {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (!cart.isLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (cart.cartItems.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('Your cart is empty.', style: TextStyle(fontSize: 16)),
                ],
              ),
            );
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _sectionTitle(Icons.location_on_outlined, 'Delivery Details'),
                const SizedBox(height: 8),

                if (_isLoadingAddress)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: LinearProgressIndicator(),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Saved default address is filled automatically. '
                      'You can edit the details below.',
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ),

                _textField(
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                _textField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    final phone = value?.trim() ?? '';
                    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
                      return 'Enter a valid 10-digit phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                _textField(
                  controller: _addressController,
                  label: 'House No., Street, Area',
                  icon: Icons.home_outlined,
                  maxLines: 2,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your delivery address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                _textField(
                  controller: _cityController,
                  label: 'City, State',
                  icon: Icons.location_city_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your city and state';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                _textField(
                  controller: _pinController,
                  label: 'PIN Code',
                  icon: Icons.markunread_mailbox_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (!RegExp(r'^[0-9]{6}$').hasMatch(value?.trim() ?? '')) {
                      return 'Enter a valid 6-digit PIN code';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                _sectionTitle(Icons.payment_outlined, 'Payment Method'),
                const SizedBox(height: 10),

                _paymentOption(
                  title: 'Cash on Delivery',
                  subtitle: 'Pay when your order arrives',
                  icon: Icons.payments_outlined,
                  value: 'Cash on Delivery',
                ),
                const SizedBox(height: 10),

                _paymentOption(
                  title: 'Demo Online Payment',
                  subtitle: 'Test option only; no real payment',
                  icon: Icons.credit_card_outlined,
                  value: 'Demo Online Payment',
                ),

                const SizedBox(height: 24),

                _sectionTitle(Icons.receipt_long_outlined, 'Order Summary'),
                const SizedBox(height: 12),

                ...cart.cartItems.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item.product.thumbnail,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return Container(
                                width: 52,
                                height: 52,
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.image),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${item.product.title}\nQty: ${item.quantity}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '₹${item.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }),

                const Divider(height: 28),

                _summaryRow(
                  'Subtotal',
                  '₹${cart.totalPrice.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 10),

                _summaryRow('Delivery', 'FREE', valueColor: Colors.green),
                const Divider(height: 26),

                _summaryRow(
                  'Total Amount',
                  '₹${cart.totalAmount.toStringAsFixed(2)}',
                  bold: true,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isPlacingOrder ? null : _placeOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isPlacingOrder
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Place Order',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: primaryColor),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _paymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _paymentMethod == value;

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? primaryColor : Colors.grey.shade300,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: RadioListTile<String>(
        value: value,
        groupValue: _paymentMethod,
        activeColor: primaryColor,
        onChanged: (newValue) {
          if (newValue == null) return;
          setState(() => _paymentMethod = newValue);
        },
        secondary: Icon(icon, color: primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
      ),
    );
  }

  Widget _summaryRow(
    String title,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class OrderSuccessScreen extends StatelessWidget {
  final OrderModel order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 120,
                  width: 120,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE2F8E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 80,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 26),

                const Text(
                  'Order Placed Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                Text(
                  'Thank you, ${order.customerName}!',
                  style: const TextStyle(fontSize: 17),
                ),
                const SizedBox(height: 8),

                const Text(
                  'Your order has been saved on this device.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),

                Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _successRow('Order ID', order.id),
                        const Divider(height: 24),
                        _successRow(
                          'Total',
                          '₹${order.total.toStringAsFixed(2)}',
                        ),
                        const Divider(height: 24),
                        _successRow('Payment', order.paymentMethod),
                        const Divider(height: 24),
                        _successRow('Status', order.status),
                        const Divider(height: 24),
                        _successRow('Phone', order.phone),
                        const Divider(height: 24),
                        _successRow('Delivery Address', order.address),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF635BFF),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Continue Shopping'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _successRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: Colors.black54)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
