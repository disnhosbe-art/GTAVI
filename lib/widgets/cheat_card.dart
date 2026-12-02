import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/cheats_data.dart';
import 'game_key.dart';

class CheatCard extends StatelessWidget {
  final Cheat cheat;
  final ConsolePlatform platform;

  const CheatCard({super.key, required this.cheat, required this.platform});

  List<String> get _tokens =>
      cheat.keys ?? ['LB', 'RB', ...cheat.dpad.split('')];

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final discovered = cheat.keys != null || cheat.dpad.isNotEmpty;
    final tokens = discovered ? _tokens : List.filled(8, '?');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr(cheat.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _StatusBadge(confirmed: cheat.confirmed),
            ],
          ),
          const SizedBox(height: 12),
          // One long row of keys (always left-to-right, even in Arabic).
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Opacity(
                  opacity: discovered ? 1 : 0.35,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < tokens.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        GameKey(
                          token: tokens[i],
                          platform: platform,
                          unknown: !discovered,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: context.tr('Unlock: '),
                  style: TextStyle(color: p.textDim),
                ),
                TextSpan(
                  text: context.tr(cheat.unlock),
                  style: TextStyle(color: p.textSoft),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool confirmed;
  const _StatusBadge({required this.confirmed});

  @override
  Widget build(BuildContext context) {
    final color = confirmed ? AppColors.green : AppColors.amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        context.tr(confirmed ? 'Confirmed ✓' : 'Not found yet'),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
