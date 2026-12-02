import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/cheats_data.dart';
import '../data/gta_games.dart';
import '../widgets/game_key.dart';
import 'practice_sheet.dart';

/// A cheat code added by the user.
class UserCheat {
  final String id;
  final String name;
  final ConsolePlatform platform;
  final List<String> tokens;
  final bool favorite;
  final GtaGame game;

  const UserCheat({
    required this.id,
    required this.name,
    required this.platform,
    required this.tokens,
    this.favorite = false,
    this.game = GtaGame.vi,
  });

  UserCheat withFavorite(bool value) => UserCheat(
    id: id,
    name: name,
    platform: platform,
    tokens: tokens,
    favorite: value,
    game: game,
  );

  /// The code as text, ready to share.
  String get shareText {
    final ps = platform == ConsolePlatform.ps5;
    const arrows = {'U': '↑', 'D': '↓', 'L': '←', 'R': '→'};
    const playStation = {
      'A': '✕', 'B': '○', 'X': '□', 'Y': '△', //
      'LB': 'L1', 'RB': 'R1', 'LT': 'L2', 'RT': 'R2',
    };
    final keys = tokens
        .map((t) => arrows[t] ?? (ps ? playStation[t] ?? t : t))
        .join(' ');
    return '$name (${ps ? 'PS5' : 'Xbox'}): $keys';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'platform': platform.name,
    'tokens': tokens,
    'favorite': favorite,
    'game': game.name,
  };

  factory UserCheat.fromJson(Map<String, dynamic> json) => UserCheat(
    id: json['id'] as String,
    name: json['name'] as String,
    platform: ConsolePlatform.values.byName(json['platform'] as String),
    tokens: List<String>.from(json['tokens'] as List),
    favorite: json['favorite'] as bool? ?? false,
    // Codes saved before this update belong to GTA VI
    game: GtaGame.values.byName(json['game'] as String? ?? 'vi'),
  );
}

/// Saves the user's codes on the phone.
class UserCheatStore {
  static const _key = 'user_cheats';

  static Future<List<UserCheat>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final result = <UserCheat>[];
    for (final raw in prefs.getStringList(_key) ?? <String>[]) {
      try {
        result.add(UserCheat.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (e) {
        debugPrint('Skipped a damaged cheat: $e');
      }
    }
    return result;
  }

  static Future<void> save(List<UserCheat> cheats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _key, cheats.map((c) => jsonEncode(c.toJson())).toList());
  }
}

/// Card shown in the list for a user's code.
class UserCheatCard extends StatelessWidget {
  final UserCheat cheat;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onFavorite;

  const UserCheatCard({
    super.key,
    required this.cheat,
    required this.onDelete,
    required this.onEdit,
    required this.onFavorite,
  });

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.tr('Code copied');
    await Clipboard.setData(ClipboardData(text: cheat.shareText));
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 8),
      decoration: BoxDecoration(
        color: p.nav,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.pink.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.person_rounded, size: 18, color: AppColors.pink),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cheat.name,
                  style: TextStyle(color: p.text, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: context.tr('Favorite'),
                icon: Icon(
                  cheat.favorite
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: cheat.favorite ? Colors.amber : p.textDim,
                ),
                onPressed: onFavorite,
              ),
              PopupMenuButton<VoidCallback>(
                icon: Icon(Icons.more_vert_rounded, color: p.textDim),
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: () {
                      showPracticeSheet(
                        context,
                        name: cheat.name,
                        tokens: cheat.tokens,
                        platform: cheat.platform,
                      );
                    },
                    child: Text(context.tr('Practice')),
                  ),
                  PopupMenuItem(
                    value: () {
                      _copy(context);
                    },
                    child: Text(context.tr('Copy')),
                  ),
                  PopupMenuItem(
                      value: onEdit, child: Text(context.tr('Edit'))),
                  PopupMenuItem(
                      value: onDelete, child: Text(context.tr('Delete'))),
                ],
              ),
            ],
          ),
          GameKeyRow(tokens: cheat.tokens, platform: cheat.platform),
        ],
      ),
    );
  }
}

/// Opens the "add a code" panel. Returns null if the user closes it.
/// Pass [existing] to edit a code.
Future<UserCheat?> showAddCheatSheet(
    BuildContext context, ConsolePlatform platform,
    {UserCheat? existing, GtaGame game = GtaGame.vi}) {
  return showModalBottomSheet<UserCheat>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _AddCheatSheet(
        initialPlatform: platform, existing: existing, game: game),
  );
}

class _AddCheatSheet extends StatefulWidget {
  final ConsolePlatform initialPlatform;

  final UserCheat? existing;

  final GtaGame game;

  const _AddCheatSheet({
    required this.initialPlatform,
    required this.game,
    this.existing,
  });

  @override
  State<_AddCheatSheet> createState() => _AddCheatSheetState();
}

class _AddCheatSheetState extends State<_AddCheatSheet> {
  static const _allKeys = [
    'U', 'D', 'L', 'R', //
    'A', 'B', 'X', 'Y', //
    'LB', 'RB', 'LT', 'RT',
  ];
  static const _maxKeys = 30;

  late final _name = TextEditingController(text: widget.existing?.name);
  late final List<String> _tokens = [...?widget.existing?.tokens];
  late ConsolePlatform _platform =
      widget.existing?.platform ?? widget.initialPlatform;

  bool get _canSave => _name.text.trim().isNotEmpty && _tokens.length >= 2;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.pop(
      context,
      UserCheat(
        id: widget.existing?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        favorite: widget.existing?.favorite ?? false,
        game: widget.existing?.game ?? widget.game,
        name: _name.text.trim(),
        platform: _platform,
        tokens: List.of(_tokens),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(
                widget.existing == null ? 'Add a code' : 'Edit code'),
            style: TextStyle(
                color: p.text, fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            maxLength: 40,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: context.tr('Code name'),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final option in const [
                (ConsolePlatform.xbox, 'Xbox'),
                (ConsolePlatform.ps5, 'PS5'),
              ])
                ChoiceChip(
                  label: Text(option.$2),
                  selected: _platform == option.$1,
                  onSelected: (_) => setState(() => _platform = option.$1),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Preview of the code being typed
          Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.pink.withOpacity(0.45)),
            ),
            child: _tokens.isEmpty
                ? Center(
              child: Text(
                context.tr('Tap the buttons below'),
                style: TextStyle(color: p.textDim),
              ),
            )
                : Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in _tokens)
                    GameKey(token: t, platform: _platform),
                ],
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: _tokens.isEmpty
                  ? null
                  : () => setState(() => _tokens.removeLast()),
              icon: const Icon(Icons.backspace_outlined, size: 18),
              label: Text(context.tr('Undo')),
            ),
          ),
          // Controller keys
          Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final key in _allKeys)
                  InkResponse(
                    radius: 32,
                    onTap: _tokens.length >= _maxKeys
                        ? null
                        : () => setState(() => _tokens.add(key)),
                    child: GameKey(token: key, platform: _platform),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _canSave ? _submit : null,
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.check_rounded),
            label: Text(context.tr('Save code')),
          ),
        ],
      ),
    );
  }
}