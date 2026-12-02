import 'package:flutter/material.dart';
import '../core/theme.dart';

class PillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  const PillChip({
    super.key,
    required this.label,
    this.selected = false,
    this.enabled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.pink : p.card,
          borderRadius: BorderRadius.circular(22),
          border: selected ? null : Border.all(color: p.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: !enabled
                ? p.textDim.withOpacity(0.6)
                : (selected ? Colors.white : p.textSoft),
          ),
        ),
      ),
    );
  }
}
