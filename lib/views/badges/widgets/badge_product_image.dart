import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/responsive/size_tokens.dart';

/// Tek ürün rozetinde ürünün küçük görseli; görsel yoksa ikon.
class BadgeProductImage extends StatelessWidget {
  final String? url;
  final double size;
  const BadgeProductImage({super.key, required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.inventory_2_outlined,
      color: AppColors.gray,
      size: size * 0.55,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(SizeTokens.r12),
      child: Container(
        width: size,
        height: size,
        color: AppColors.background,
        child: url == null
            ? placeholder
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
