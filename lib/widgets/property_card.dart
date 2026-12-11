import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/real_estate_store.dart';
import '../dialogs/real_estate_dialogs.dart';

class PropertyCard extends StatelessWidget {
  const PropertyCard({
    super.key,
    required this.property,
    this.isFavorite = false,
    this.onFavorite,
    this.onTap,
  });

  final PropertyListing property;
  final bool isFavorite;
  final VoidCallback? onFavorite;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ?? () => showPropertyDetails(context, property),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.65,
                  child: Image.asset(
                    property.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFE7ECE5),
                      child: const Icon(
                        Icons.home_work_outlined,
                        color: AppColors.green,
                        size: 44,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: _PropertyTag(property.transactionType),
                ),
                if (onFavorite != null)
                  Positioned(
                    right: 9,
                    top: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: .93),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: isFavorite
                            ? 'Remove from favourites'
                            : 'Save property',
                        visualDensity: VisualDensity.compact,
                        onPressed: onFavorite,
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite
                              ? const Color(0xFFCE5B5B)
                              : AppColors.forest,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.formattedPrice,
                    style: const TextStyle(
                      color: AppColors.forest,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    property.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          property.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      if (property.furnished)
                        const _PropertyTag('Furnished', light: true),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    property.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (property.bedrooms > 0) ...[
                        _Feature(
                          Icons.bed_outlined,
                          '${property.bedrooms} bed',
                        ),
                        const SizedBox(width: 13),
                      ],
                      if (property.bathrooms > 0) ...[
                        _Feature(
                          Icons.bathtub_outlined,
                          '${property.bathrooms} bath',
                        ),
                        if (property.areaSqft > 0) const SizedBox(width: 13),
                      ],
                      if (property.areaSqft > 0)
                        _Feature(
                          Icons.square_foot_rounded,
                          '${property.areaSqft} sqft',
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyTag extends StatelessWidget {
  const _PropertyTag(this.text, {this.light = false});

  final String text;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: light ? const Color(0xFFF4EFE4) : AppColors.forest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: light ? AppColors.forest : Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.muted),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 9),
        ),
      ],
    );
  }
}
