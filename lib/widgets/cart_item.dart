// lib/widgets/cart_item.dart
import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../core/constants/colors.dart';
import '../core/constants/styles.dart';

class CartItemWidget extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const CartItemWidget({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onRemove(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: AppStyles.cardDecoration,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.product.imageUrl,
                width: 80, height: 80, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 80, height: 80, color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.product.name,
                      style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('\$${item.product.price.toStringAsFixed(2)}', style: AppStyles.price),
                  if (item.selectedSize != null || item.selectedColor != null)
                    Text('${item.selectedSize ?? ''} ${item.selectedColor ?? ''}', style: AppStyles.caption),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(onPressed: onDecrement, icon: const Icon(Icons.remove_circle_outline), color: AppColors.textSecondary),
                Text(item.quantity.toString(), style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.bold)),
                IconButton(onPressed: onIncrement, icon: const Icon(Icons.add_circle_outline), color: AppColors.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
