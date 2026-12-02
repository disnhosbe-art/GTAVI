import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/cheats_data.dart';
import '../data/gta_games.dart';
import 'game_key.dart';
import 'practice_sheet.dart';

/// The two big GTA buttons shown above the platform selector.
class GameSelector extends StatelessWidget {
  final GtaGame selected;
  final ValueChanged<GtaGame> onChanged;

  const GameSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _GameTile(
            image: 'assets/images/gta6.png',
            title: 'GTA VI',
            selected: selected == GtaGame.vi,
            onTap: () => onChanged(GtaGame.vi),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _GameTile(
            image: 'assets/images/gta5.png',
            title: 'GTA V',
            selected: selected == GtaGame.v,
            onTap: () => onChanged(GtaGame.v),
          ),
        ),
      ],
    );
  }
}

class _GameTile extends StatelessWidget {
  final String image;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _GameTile({
    required this.image,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedScale(
          scale: selected ? 1 : 0.95,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 84,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              gradient: selected ? AppColors.gradient : null,
              color: selected ? null : p.textDim.withOpacity(0.25),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.pink.withOpacity(selected ? 0.40 : 0),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Container(
                color: p.nav,
                alignment: Alignment.center,
                child: AnimatedOpacity(
                  opacity: selected ? 1 : 0.5,
                  duration: const Duration(milliseconds: 250),
                  child: Image.asset(
                    image,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    // Shows the name if the image file is missing
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: p.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Card for one GTA V code.
class Gta5CheatCard extends StatelessWidget {
  final Gta5Cheat cheat;
  final ConsolePlatform platform;

  const Gta5CheatCard({
    super.key,
    required this.cheat,
    required this.platform,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 8),
      decoration: BoxDecoration(
        color: p.nav,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.text.withOpacity(0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr(cheat.name),
                  style: TextStyle(color: p.text, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: context.tr('Practice'),
                icon: Icon(Icons.play_circle_outline_rounded,
                    color: AppColors.pink),
                onPressed: () => showPracticeSheet(
                  context,
                  name: context.tr(cheat.name),
                  tokens: cheat.tokens,
                  platform: platform,
                ),
              ),
            ],
          ),
          GameKeyRow(tokens: cheat.tokens, platform: platform),
        ],
      ),
    );
  }
}