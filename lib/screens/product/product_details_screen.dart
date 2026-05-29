// lib/screens/product/product_details_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/colors.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../services/database_service.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;
  const ProductDetailsScreen({super.key, required this.productId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final DatabaseService _db = DatabaseService();
  final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  int _selectedImage = 0;
  int _quantity = 1;
  String? _selectedSize;
  String? _selectedColor;
  bool _isFavorite = false;

  void _addToCart(ProductModel product, {bool checkout = false}) {
    final cartProvider = context.read<CartProvider>();
    final size = _selectedSize ??
        (product.sizes.isNotEmpty ? product.sizes.first : null);
    final color = _selectedColor ??
        (product.colors.isNotEmpty ? product.colors.first : null);

    for (var i = 0; i < _quantity; i++) {
      cartProvider.addItem(product, size: size, color: color);
    }

    if (checkout) {
      context.push('/checkout');
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} added to cart'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        actions: [
          IconButton(
            tooltip: 'Cart',
            icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black),
            onPressed: () => context.push('/cart'),
          ),
        ],
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: _db.getProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.red));
          }

          final products = snapshot.data ?? [];
          final matches =
              products.where((p) => p.id == widget.productId).toList();

          if (snapshot.hasError) {
            return _MessageState(
              icon: Icons.error_outline,
              title: 'Could not load product',
              message: snapshot.error.toString(),
            );
          }

          if (matches.isEmpty) {
            return const _MessageState(
              icon: Icons.inventory_2_outlined,
              title: 'Product not found',
              message: 'Please go back and choose another item.',
            );
          }

          final product = matches.first;
          final selectedSize = _selectedSize ??
              (product.sizes.isNotEmpty ? product.sizes.first : null);
          final selectedColor = _selectedColor ??
              (product.colors.isNotEmpty ? product.colors.first : null);
          final relatedImages = _buildGalleryImages(product, products);
          final activeImage =
              relatedImages[_selectedImage.clamp(0, relatedImages.length - 1)];

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 760;
              final content = isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            flex: 6,
                            child: _ProductGallery(
                              images: relatedImages,
                              activeImage: activeImage,
                              selectedImage: _selectedImage,
                              onImageSelected: (index) =>
                                  setState(() => _selectedImage = index),
                            )),
                        const SizedBox(width: 52),
                        Expanded(
                            flex: 4,
                            child: _buildDetails(
                                product, selectedSize, selectedColor)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProductGallery(
                          images: relatedImages,
                          activeImage: activeImage,
                          selectedImage: _selectedImage,
                          onImageSelected: (index) =>
                              setState(() => _selectedImage = index),
                        ),
                        const SizedBox(height: 28),
                        _buildDetails(product, selectedSize, selectedColor),
                      ],
                    );

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                    isWide ? 56 : 18, 8, isWide ? 56 : 18, 36),
                child: content,
              );
            },
          );
        },
      ),
    );
  }

  List<String> _buildGalleryImages(
      ProductModel product, List<ProductModel> products) {
    final images = <String>[product.imageUrl];
    images.addAll(
      products
          .where((item) =>
              item.id != product.id &&
              item.category == product.category &&
              item.imageUrl.isNotEmpty)
          .map((item) => item.imageUrl)
          .take(3),
    );

    while (images.length < 4) {
      images.add(product.imageUrl);
    }

    return images;
  }

  Widget _buildDetails(
      ProductModel product, String? selectedSize, String? selectedColor) {
    final subtotal = product.price * _quantity;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name.toUpperCase(),
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 0.3),
          ),
          const SizedBox(height: 10),
          Text(
            'SKU: ${product.id.toUpperCase()}',
            style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                letterSpacing: 0.5),
          ),
          const SizedBox(height: 22),
          Text(
            _currency.format(product.price),
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black),
          ),
          const SizedBox(height: 6),
          Text(
            'or 3 x ${_currency.format(product.price / 3)} with bank transfer',
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          if (product.colors.isNotEmpty) ...[
            Text(
              'Color: ${selectedColor ?? product.colors.first}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: product.colors.map((color) {
                final selected = selectedColor == color;
                return _ColorSwatch(
                  colorName: color,
                  selected: selected,
                  onTap: () => setState(() => _selectedColor = color),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
          ],
          if (product.sizes.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Size',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                TextButton.icon(
                  onPressed: _showSizeGuide,
                  icon: const Icon(Icons.straighten, size: 15),
                  label: const Text('Size Guide'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.black,
                    textStyle: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: product.sizes.map((size) {
                final selected = selectedSize == size;
                return ChoiceChip(
                  label: Text(size),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: Colors.black,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                      color: selected ? Colors.black : AppColors.border),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _selectedSize = size),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
          ],
          const Text('Quantity:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Row(
            children: [
              _QuantityStepper(
                quantity: _quantity,
                onDecrease: () =>
                    setState(() => _quantity = (_quantity - 1).clamp(1, 99)),
                onIncrease: () =>
                    setState(() => _quantity = (_quantity + 1).clamp(1, 99)),
              ),
              const SizedBox(width: 18),
              Text(
                'Subtotal: ${_currency.format(subtotal)}',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Please hurry! Only 3 left in stock',
            style: TextStyle(
                fontSize: 12, color: Colors.red, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: 0.28,
              minHeight: 4,
              backgroundColor: Colors.grey.shade100,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: 'ADD TO CART',
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  onPressed: () => _addToCart(product),
                ),
              ),
              const SizedBox(width: 10),
              _IconCircleButton(
                icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
                selected: _isFavorite,
                onPressed: () => setState(() => _isFavorite = !_isFavorite),
              ),
              const SizedBox(width: 8),
              _IconCircleButton(
                icon: Icons.share_outlined,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Share option is ready for this product')),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ActionButton(
            label: 'BUY IT NOW',
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            borderColor: Colors.black,
            onPressed: () => _addToCart(product, checkout: true),
          ),
          const SizedBox(height: 22),
          const _BenefitTile(
            icon: Icons.verified_user_outlined,
            title: 'Exchange From Physical Outlets',
            subtitle: 'Learn more.',
          ),
          const SizedBox(height: 16),
          const _BenefitTile(
            icon: Icons.info_outline,
            title: 'For International Customers',
            subtitle: 'Your total bill value will be shown in USD at checkout.',
          ),
          if (product.description.trim().isNotEmpty) ...[
            const SizedBox(height: 24),
            const Divider(height: 1),
            const SizedBox(height: 18),
            const Text('Description',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: const TextStyle(
                  fontSize: 13, height: 1.6, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  void _showSizeGuide() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return const Padding(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Size Guide',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 14),
              Text('XS: Bust 32-33 in | Waist 24-25 in'),
              Text('S: Bust 34-35 in | Waist 26-27 in'),
              Text('M: Bust 36-37 in | Waist 28-29 in'),
              Text('L: Bust 38-40 in | Waist 30-32 in'),
              Text('XL: Bust 41-43 in | Waist 33-35 in'),
            ],
          ),
        );
      },
    );
  }
}

class _ProductGallery extends StatelessWidget {
  final List<String> images;
  final String activeImage;
  final int selectedImage;
  final ValueChanged<int> onImageSelected;

  const _ProductGallery({
    required this.images,
    required this.activeImage,
    required this.selectedImage,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 0.82,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Container(
                  color: const Color(0xFFF4F4F4),
                  child: CachedNetworkImage(
                    imageUrl: activeImage,
                    fit: BoxFit.contain,
                    placeholder: (_, __) => const Center(
                        child: CircularProgressIndicator(color: Colors.red)),
                    errorWidget: (_, __, ___) => const Icon(
                        Icons.image_not_supported_outlined,
                        size: 52),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                child: _GalleryArrow(
                  icon: Icons.chevron_left,
                  onPressed: () => onImageSelected(selectedImage == 0
                      ? images.length - 1
                      : selectedImage - 1),
                ),
              ),
              Positioned(
                right: 8,
                child: _GalleryArrow(
                  icon: Icons.chevron_right,
                  onPressed: () => onImageSelected(
                      selectedImage == images.length - 1
                          ? 0
                          : selectedImage + 1),
                ),
              ),
              const Positioned(
                left: 10,
                top: 10,
                child: Text('New',
                    style:
                        TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final selected = selectedImage == index;
              return GestureDetector(
                onTap: () => onImageSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 74,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F4),
                    border: Border.all(
                        color: selected ? Colors.black : Colors.transparent,
                        width: 1.2),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: images[index],
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) =>
                        const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _QuantityStepper({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      decoration: BoxDecoration(border: Border.all(color: AppColors.border)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 15),
            onPressed: onDecrease,
            constraints: const BoxConstraints.tightFor(width: 42, height: 42),
          ),
          SizedBox(
            width: 34,
            child: Text(
              quantity.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 15),
            onPressed: onIncrease,
            constraints: const BoxConstraints.tightFor(width: 42, height: 42),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          side: BorderSide(color: borderColor ?? backgroundColor),
          shape: const RoundedRectangleBorder(),
          textStyle: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.3),
        ),
        child: Text(label),
      ),
    );
  }
}

class _IconCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool selected;

  const _IconCircleButton({
    required this.icon,
    required this.onPressed,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          foregroundColor: selected ? Colors.red : Colors.black,
          side: const BorderSide(color: AppColors.border),
          shape: const CircleBorder(),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  final String colorName;
  final bool selected;
  final VoidCallback onTap;

  const _ColorSwatch({
    required this.colorName,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: colorName,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
                color: selected ? Colors.black : AppColors.border,
                width: selected ? 1.5 : 1),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _resolveColor(colorName),
              border: Border.all(color: Colors.black12),
            ),
          ),
        ),
      ),
    );
  }

  Color _resolveColor(String value) {
    final normalized = value.toLowerCase().trim();
    if (normalized.contains('black')) return Colors.black87;
    if (normalized.contains('white')) return Colors.white;
    if (normalized.contains('blue')) return Colors.blueGrey;
    if (normalized.contains('red')) return Colors.red;
    if (normalized.contains('green')) return Colors.green;
    if (normalized.contains('pink')) return Colors.pink.shade100;
    if (normalized.contains('brown')) return Colors.brown;
    if (normalized.contains('grey') || normalized.contains('gray')) {
      return Colors.grey;
    }
    if (normalized.contains('gold') || normalized.contains('yellow')) {
      return Colors.amber;
    }
    if (normalized.contains('purple')) return Colors.deepPurple;
    return const Color(0xFFC8B39A);
  }
}

class _GalleryArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _GalleryArrow({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.88),
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icon, size: 18),
        onPressed: onPressed,
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      ),
    );
  }
}

class _BenefitTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _BenefitTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 11,
                      height: 1.45,
                      color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(title,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
