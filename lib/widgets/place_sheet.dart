import 'package:flutter/material.dart';
import '../core/app_image.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/map_places.dart';
import 'gradient_button.dart';

/// Bottom sheet shown when a pin is tapped.
/// Pops with `true` when the user taps "Go Here".
class PlaceSheet extends StatelessWidget {
  final MapPlace place;
  const PlaceSheet({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.textDim.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 150,
                child: AppImage(
                  asset: place.image,
                  icon: place.category.icon,
                  radius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(place.category.icon,
                      color: place.category.color, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      place.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                context.tr(place.tagline),
                style: TextStyle(color: p.textDim),
              ),
              Divider(height: 28, color: p.border),
              Text(
                context.tr("What's inside:"),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 8),
              for (final item in place.inside)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          color: AppColors.pink, size: 18),
                      const SizedBox(width: 8),
                      Text(context.tr(item)),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              GradientButton(
                label: context.tr('Go Here'),
                icon: Icons.near_me,
                onTap: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
