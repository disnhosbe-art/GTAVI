import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/cheats_data.dart';
import '../data/gta_games.dart';
import '../widgets/game_key.dart';
import '../widgets/user_cheats.dart';

/// Opens the full "add / edit a code" page.
/// Returns the saved cheat, or null if the user goes back.
Future<UserCheat?> openAddCheatScreen(
    BuildContext context,
    ConsolePlatform platform, {
      UserCheat? existing,
      GtaGame game = GtaGame.vi,
    }) {
  return Navigator.of(context).push<UserCheat>(
    MaterialPageRoute(
      builder: (_) => AddCheatScreen(
        initialPlatform: platform,
        existing: existing,
        game: game,
      ),
    ),
  );
}

class AddCheatScreen extends StatefulWidget {
  final ConsolePlatform initialPlatform;
  final UserCheat? existing;
  final GtaGame game;

  const AddCheatScreen({
    super.key,
    required this.initialPlatform,
    required this.game,
    this.existing,
  });

  @override
  State<AddCheatScreen> createState() => _AddCheatScreenState();
}

class _AddCheatScreenState extends State<AddCheatScreen> {
  static const _maxKeys = 30;
  static const _dpad = ['U', 'D', 'L', 'R'];
  static const _face = ['A', 'B', 'X', 'Y'];
  static const _shoulders = ['LB', 'RB', 'LT', 'RT'];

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

  void _add(String key) {
    if (_tokens.length >= _maxKeys) return;
    setState(() => _tokens.add(key));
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
    final editing = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(editing ? 'Edit code' : 'Add a code')),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Name
          TextField(
            controller: _name,
            maxLength: 40,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: context.tr('Code name'),
              prefixIcon: const Icon(Icons.edit_rounded),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 8),

          // Platform
          Row(
            children: [
              for (final option in const [
                (ConsolePlatform.xbox, 'Xbox'),
                (ConsolePlatform.ps5, 'PS5'),
              ]) ...[
                Expanded(
                  child: ChoiceChip(
                    showCheckmark: false,
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(option.$2, textAlign: TextAlign.center),
                    ),
                    selected: _platform == option.$1,
                    onSelected: (_) =>
                        setState(() => _platform = option.$1),
                  ),
                ),
                if (option.$1 == ConsolePlatform.xbox)
                  const SizedBox(width: 10),
              ],
            ],
          ),
          const SizedBox(height: 18),

          // Preview
          Container(
            constraints: const BoxConstraints(minHeight: 90),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: AppColors.pink.withOpacity(0.55), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.gamepad_rounded,
                        size: 18, color: AppColors.pink),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _name.text.trim().isEmpty
                            ? context.tr('Code name')
                            : _name.text.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _name.text.trim().isEmpty
                              ? p.textDim
                              : p.text,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${_tokens.length}/$_maxKeys',
                      style: TextStyle(color: p.textDim, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _tokens.isEmpty
                    ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      context.tr('Tap the buttons below'),
                      style: TextStyle(color: p.textDim),
                    ),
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
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Wrap(
              children: [
                TextButton.icon(
                  onPressed: _tokens.isEmpty
                      ? null
                      : () => setState(_tokens.clear),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: Text(context.tr('Clear')),
                ),
                TextButton.icon(
                  onPressed: _tokens.isEmpty
                      ? null
                      : () => setState(() => _tokens.removeLast()),
                  icon: const Icon(Icons.backspace_outlined, size: 18),
                  label: Text(context.tr('Undo')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Keys
          _KeyGroup(
            title: context.tr('Directions'),
            keys: _dpad,
            platform: _platform,
            onKey: _add,
          ),
          const SizedBox(height: 12),
          _KeyGroup(
            title: context.tr('Buttons'),
            keys: _face,
            platform: _platform,
            onKey: _add,
          ),
          const SizedBox(height: 12),
          _KeyGroup(
            title: context.tr('Shoulders'),
            keys: _shoulders,
            platform: _platform,
            onKey: _add,
          ),
        ],
      ),

      // Save button always visible
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _canSave ? _submit : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              backgroundColor: AppColors.pink,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.check_rounded),
            label: Text(
              context.tr('Save code'),
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyGroup extends StatelessWidget {
  final String title;
  final List<String> keys;
  final ConsolePlatform platform;
  final ValueChanged<String> onKey;

  const _KeyGroup({
    required this.title,
    required this.keys,
    required this.platform,
    required this.onKey,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: p.textDim.withAlpha(18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.textDim.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: p.textDim,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              spacing: 16,
              runSpacing: 14,
              children: [
                for (final key in keys)
                  InkResponse(
                    radius: 32,
                    onTap: () => onKey(key),
                    child: GameKey(token: key, platform: platform),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}