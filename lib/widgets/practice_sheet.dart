import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/cheats_data.dart';
import 'game_key.dart';

/// Practice mode: tap the buttons of a code in the right order.
Future<void> showPracticeSheet(
    BuildContext context, {
      required String name,
      required List<String> tokens,
      required ConsolePlatform platform,
    }) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) =>
        _PracticeSheet(name: name, tokens: tokens, platform: platform),
  );
}

class _PracticeSheet extends StatefulWidget {
  final String name;
  final List<String> tokens;
  final ConsolePlatform platform;

  const _PracticeSheet({
    required this.name,
    required this.tokens,
    required this.platform,
  });

  @override
  State<_PracticeSheet> createState() => _PracticeSheetState();
}

class _PracticeSheetState extends State<_PracticeSheet> {
  static const _allKeys = [
    'U', 'D', 'L', 'R', //
    'A', 'B', 'X', 'Y', //
    'LB', 'RB', 'LT', 'RT',
  ];

  final _timer = Stopwatch();
  int _step = 0;
  int _mistakes = 0;
  bool _wrong = false;
  Duration? _best;

  bool get _done => _step >= widget.tokens.length;

  void _press(String key) {
    if (_done) return;
    if (!_timer.isRunning) _timer.start();

    if (key == widget.tokens[_step]) {
      HapticFeedback.selectionClick();
      setState(() {
        _step++;
        _wrong = false;
        if (_done) {
          _timer.stop();
          final time = _timer.elapsed;
          if (_best == null || time < _best!) _best = time;
        }
      });
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _mistakes++;
        _wrong = true;
      });
    }
  }

  void _restart() {
    _timer
      ..stop()
      ..reset();
    setState(() {
      _step = 0;
      _mistakes = 0;
      _wrong = false;
    });
  }

  String _seconds(Duration d) =>
      '${(d.inMilliseconds / 1000).toStringAsFixed(2)} s';

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final total = widget.tokens.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.name,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: p.text, fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: total == 0 ? 0 : _step / total),
              duration: const Duration(milliseconds: 200),
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: AppColors.pink,
              ),
            ),
          ),
          const SizedBox(height: 18),
          // The code: finished keys are bright, the others are faded
          Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < total; i++)
                  AnimatedScale(
                    scale: i == _step ? 1.2 : 1,
                    duration: const Duration(milliseconds: 180),
                    child: AnimatedOpacity(
                      opacity: i <= _step ? 1 : 0.35,
                      duration: const Duration(milliseconds: 180),
                      child: GameKey(
                        token: widget.tokens[i],
                        platform: widget.platform,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _done
                ? '${context.tr('Well done!')}  ${_seconds(_timer.elapsed)}'
                : _wrong
                ? context.tr('Wrong button, try again')
                : context.tr('Tap the highlighted button'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _wrong ? Colors.redAccent : p.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${context.tr('Mistakes')}: $_mistakes'
                '${_best == null ? '' : '   •   ${context.tr('Best')}: ${_seconds(_best!)}'}',
            textAlign: TextAlign.center,
            style: TextStyle(color: p.textDim, fontSize: 12),
          ),
          const SizedBox(height: 22),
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
                    onTap: () => _press(key),
                    child: GameKey(token: key, platform: widget.platform),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: _restart,
            icon: const Icon(Icons.replay_rounded),
            label: Text(context.tr('Restart')),
          ),
        ],
      ),
    );
  }
}