// lib/screens/cart/checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/database_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _countryController = TextEditingController(text: 'India');
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pinCodeController = TextEditingController();
  final _phoneController = TextEditingController();

  final DatabaseService _db = DatabaseService();

  String _paymentMethod = 'webxpay';
  bool _saveInformation = false;
  bool _sameBillingAddress = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _emailController.text = user?.email ?? '';
    _phoneController.text = user?.phone ?? '';
    _addressController.text = user?.address ?? '';

    final nameParts = (user?.name ?? '').trim().split(RegExp(r'\s+'));
    if (nameParts.isNotEmpty && nameParts.first.isNotEmpty) {
      _firstNameController.text = nameParts.first;
      if (nameParts.length > 1) {
        _lastNameController.text = nameParts.sublist(1).join(' ');
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _countryController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _addressController.dispose();
    _apartmentController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinCodeController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final cartProvider = context.read<CartProvider>();

    if (cartProvider.items.isEmpty) {
      context.go('/cart');
      return;
    }

    final user = authProvider.user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in before checkout.')),
      );
      context.go('/login');
      return;
    }

    setState(() => _isLoading = true);

    final deliveryAddress = [
      '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
          .trim(),
      _addressController.text.trim(),
      _apartmentController.text.trim(),
      '${_cityController.text.trim()}, ${_stateController.text.trim()} ${_pinCodeController.text.trim()}'
          .trim(),
      _countryController.text.trim(),
      'Phone: ${_phoneController.text.trim()}',
      'Email: ${_emailController.text.trim()}',
      'Payment: $_paymentMethod',
      'Billing: ${_sameBillingAddress ? 'same as shipping' : 'different billing address'}',
    ].where((line) => line.isNotEmpty).join('\n');

    try {
      await _db.placeOrder(
        userId: user.id,
        items: cartProvider.items,
        totalPrice: cartProvider.totalPrice,
        deliveryAddress: deliveryAddress,
      );

      cartProvider.clearCart();

      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('Order Placed!'),
          content: const Text('Your order has been placed successfully.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.go('/home');
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/cart'),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: cartProvider.items.isEmpty
          ? _EmptyCheckout(onViewCart: () => context.go('/cart'))
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                  children: [
                    _SectionHeader(
                      title: 'Contact',
                      trailing: TextButton(
                        onPressed: () => context.go('/login'),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: Colors.red,
                          textStyle: const TextStyle(
                            fontSize: 11,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        child: const Text('Sign in'),
                      ),
                    ),
                    _CheckoutField(
                      controller: _emailController,
                      hintText: 'Email or mobile phone number',
                      keyboardType: TextInputType.emailAddress,
                      validator:
                          _requiredValidator('Enter email or mobile number'),
                    ),
                    _CheckRow(
                      value: _saveInformation,
                      onChanged: (value) =>
                          setState(() => _saveInformation = value ?? false),
                      label: 'Email me with news and offers',
                    ),
                    const SizedBox(height: 18),
                    const _SectionHeader(title: 'Delivery'),
                    _CheckoutField(
                      controller: _countryController,
                      hintText: 'Country/Region',
                      suffixIcon: Icons.keyboard_arrow_down,
                      validator: _requiredValidator('Enter country or region'),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: _CheckoutField(
                            controller: _firstNameController,
                            hintText: 'First name (optional)',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CheckoutField(
                            controller: _lastNameController,
                            hintText: 'Last name',
                            validator: _requiredValidator('Enter last name'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    _CheckoutField(
                      controller: _addressController,
                      hintText: 'Address',
                      suffixIcon: Icons.search,
                      validator: _requiredValidator('Enter address'),
                    ),
                    const SizedBox(height: 9),
                    _CheckoutField(
                      controller: _apartmentController,
                      hintText: 'Apartment, suite, etc. (optional)',
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: _CheckoutField(
                            controller: _cityController,
                            hintText: 'City',
                            validator: _requiredValidator('Enter city'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CheckoutField(
                            controller: _stateController,
                            hintText: 'State',
                            suffixIcon: Icons.keyboard_arrow_down,
                            validator: _requiredValidator('Enter state'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CheckoutField(
                            controller: _pinCodeController,
                            hintText: 'PIN code',
                            keyboardType: TextInputType.number,
                            validator: _requiredValidator('Enter PIN code'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    _CheckoutField(
                      controller: _phoneController,
                      hintText: 'Phone',
                      suffixIcon: Icons.help_outline,
                      keyboardType: TextInputType.phone,
                      validator: _requiredValidator('Enter phone number'),
                    ),
                    _CheckRow(
                      value: _saveInformation,
                      onChanged: (value) =>
                          setState(() => _saveInformation = value ?? false),
                      label: 'Save this information for next time',
                    ),
                    const SizedBox(height: 18),
                    const _SectionHeader(title: 'Shipping method'),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Enter your shipping address to view available shipping methods.',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _SectionHeader(title: 'Payment'),
                    const Text(
                      'All transactions are secure and encrypted.',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    _PaymentGroup(
                      value: _paymentMethod,
                      onChanged: (value) =>
                          setState(() => _paymentMethod = value),
                    ),
                    const SizedBox(height: 18),
                    const _SectionHeader(title: 'Billing address'),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFD8D8D8)),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Column(
                        children: [
                          _BillingOption(
                            value: true,
                            label: 'Same as shipping address',
                            onChanged: (value) => setState(
                                () => _sameBillingAddress = value ?? true),
                            selected: _sameBillingAddress,
                          ),
                          const Divider(height: 1),
                          _BillingOption(
                            value: false,
                            label: 'Use a different billing address',
                            onChanged: (value) => setState(
                                () => _sameBillingAddress = value ?? false),
                            selected: !_sameBillingAddress,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: _isLoading ? null : _placeOrder,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red,
                          disabledBackgroundColor: Colors.red.shade200,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Pay now - ${_money(cartProvider.totalPrice)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  FormFieldValidator<String> _requiredValidator(String message) {
    return (value) {
      if ((value ?? '').trim().isEmpty) return message;
      return null;
    };
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionHeader({
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _CheckoutField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? suffixIcon;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;

  const _CheckoutField({
    required this.controller,
    required this.hintText,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 12, color: Colors.black),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle:
            const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        suffixIcon: suffixIcon == null
            ? null
            : Icon(suffixIcon, size: 16, color: AppColors.textSecondary),
        suffixIconConstraints:
            const BoxConstraints(minWidth: 34, minHeight: 34),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        enabledBorder: _border(const Color(0xFFD4D4D4)),
        focusedBorder: _border(Colors.black),
        errorBorder: _border(Colors.red),
        focusedErrorBorder: _border(Colors.red),
        errorStyle: const TextStyle(fontSize: 10, height: 0.9),
      ),
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: color),
    );
  }
}

class _CheckRow extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;
  final String label;

  const _CheckRow({
    required this.value,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.red,
              side: const BorderSide(color: Color(0xFFBDBDBD)),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentGroup extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _PaymentGroup({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD8D8D8)),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        children: [
          _PaymentOption(
            value: 'webxpay',
            label: 'WEBXPAY',
            logos: const ['VISA', 'MC', 'AMEX'],
            selected: value == 'webxpay',
            onChanged: onChanged,
            detail:
                'You will be redirected to WEBXPAY to complete your purchase securely.',
          ),
          const Divider(height: 1),
          _PaymentOption(
            value: 'mintpay',
            label: 'Mintpay | Shop now Pay later.',
            logos: const ['VISA', 'MC'],
            selected: value == 'mintpay',
            onChanged: onChanged,
          ),
          const Divider(height: 1),
          _PaymentOption(
            value: 'koko',
            label: 'Koko Buy Now Pay Later',
            logos: const ['VISA', 'MC'],
            selected: value == 'koko',
            onChanged: onChanged,
          ),
          const Divider(height: 1),
          _PaymentOption(
            value: 'cod',
            label: 'Cash on Delivery (COD)',
            selected: value == 'cod',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String value;
  final String label;
  final List<String> logos;
  final String? detail;
  final bool selected;
  final ValueChanged<String> onChanged;

  const _PaymentOption({
    required this.value,
    required this.label,
    required this.selected,
    required this.onChanged,
    this.logos = const [],
    this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF5F5) : Colors.white,
          border: selected
              ? Border.all(color: Colors.red, width: 1.4)
              : const Border.fromBorderSide(BorderSide.none),
          borderRadius: BorderRadius.circular(selected ? 5 : 0),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
              child: Row(
                children: [
                  _RadioDot(selected: selected),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ...logos.map((logo) => _PaymentBadge(label: logo)),
                ],
              ),
            ),
            if (selected && detail != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(42, 12, 12, 14),
                color: const Color(0xFFF7F7F7),
                child: Text(
                  detail!,
                  style: const TextStyle(fontSize: 11, color: Colors.black87),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentBadge extends StatelessWidget {
  final String label;

  const _PaymentBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 4),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD1D1D1)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: label == 'MC' ? Colors.orange.shade800 : Colors.blue.shade800,
          fontSize: 8,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  final bool selected;

  const _RadioDot({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? Colors.red : const Color(0xFFBDBDBD),
          width: selected ? 5 : 1.2,
        ),
      ),
    );
  }
}

class _BillingOption extends StatelessWidget {
  final bool value;
  final String label;
  final bool selected;
  final ValueChanged<bool?> onChanged;

  const _BillingOption({
    required this.value,
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF5F5) : Colors.white,
          border: selected
              ? Border.all(color: Colors.red, width: 1.4)
              : const Border.fromBorderSide(BorderSide.none),
          borderRadius: BorderRadius.circular(selected ? 5 : 0),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          children: [
            _RadioDot(selected: selected),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCheckout extends StatelessWidget {
  final VoidCallback onViewCart;

  const _EmptyCheckout({required this.onViewCart});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 72,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Your cart is empty',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onViewCart,
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('VIEW CART'),
            ),
          ],
        ),
      ),
    );
  }
}
