import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'pronunciation_control.dart';
import 'translia_button.dart';
import 'translia_card.dart';

/// Interactive word-matching activity where learners connect Tamil words on the
/// left with their correct English meanings on the right, complete with smooth
/// curved connector lines, audio pronunciation, instant feedback, and rounds.
class WordMatchingActivity extends StatefulWidget {
  const WordMatchingActivity({
    super.key,
    required this.entries,
    required this.pronunciationController,
    this.roundSize = 5,
    this.onRoundCompleted,
  });

  /// Pool of vocabulary entries to draw matching pairs from.
  final List<DictionaryEntry> entries;
  final PronunciationController pronunciationController;
  final int roundSize;
  final void Function(int matched, int attempts)? onRoundCompleted;

  @override
  State<WordMatchingActivity> createState() => _WordMatchingActivityState();
}

class _WordMatchingActivityState extends State<WordMatchingActivity> {
  final GlobalKey _boardKey = GlobalKey();
  final Map<String, GlobalKey> _leftKeys = <String, GlobalKey>{};
  final Map<String, GlobalKey> _rightKeys = <String, GlobalKey>{};
  final Map<String, (double, double)> _lineEndpoints = <String, (double, double)>{};

  late List<DictionaryEntry> _roundPairs;
  late List<DictionaryEntry> _shuffledEnglish;

  int _roundIndex = 0;
  String? _selectedTamilId;
  String? _selectedEnglishId;
  String? _wrongTamilId;
  String? _wrongEnglishId;
  final Set<String> _matchedIds = <String>{};
  final List<String> _matchOrder = <String>[];

  int _attempts = 0;
  int _streak = 0;
  int _bestStreak = 0;
  String? _feedbackText;
  bool? _feedbackSuccess;
  bool _layoutScheduled = false;

  @override
  void initState() {
    super.initState();
    _prepareRound(resetRoundIndex: true);
  }

  @override
  void didUpdateWidget(covariant WordMatchingActivity oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entries != widget.entries ||
        oldWidget.roundSize != widget.roundSize) {
      _prepareRound(resetRoundIndex: true);
    }
  }

  void _prepareRound({bool resetRoundIndex = false}) {
    if (resetRoundIndex) {
      _roundIndex = 0;
    }

    final pool = widget.entries;
    if (pool.isEmpty) {
      _roundPairs = const <DictionaryEntry>[];
      _shuffledEnglish = const <DictionaryEntry>[];
      return;
    }

    final count = math.min(widget.roundSize, pool.length);
    final start = (_roundIndex * count) % pool.length;
    final selected = <DictionaryEntry>[];
    for (var i = 0; i < count; i++) {
      selected.add(pool[(start + i) % pool.length]);
    }

    // Deterministic derangement-friendly shuffle so columns don't line up flat.
    final shuffled = List<DictionaryEntry>.from(selected);
    if (shuffled.length > 1) {
      final rand = math.Random(17 + (_roundIndex * 31));
      for (var i = shuffled.length - 1; i > 0; i--) {
        final j = rand.nextInt(i + 1);
        final temp = shuffled[i];
        shuffled[i] = shuffled[j];
        shuffled[j] = temp;
      }
      // Guarantee the first element isn't identical to the first Tamil item.
      if (shuffled.first.id == selected.first.id) {
        final swap = shuffled.first;
        shuffled[0] = shuffled[shuffled.length - 1];
        shuffled[shuffled.length - 1] = swap;
      }
    }

    _roundPairs = selected;
    _shuffledEnglish = shuffled;
    _leftKeys
      ..clear()
      ..addEntries(selected.map((e) => MapEntry(e.id, GlobalKey())));
    _rightKeys
      ..clear()
      ..addEntries(shuffled.map((e) => MapEntry(e.id, GlobalKey())));
    _lineEndpoints.clear();

    _selectedTamilId = null;
    _selectedEnglishId = null;
    _wrongTamilId = null;
    _wrongEnglishId = null;
    _matchedIds.clear();
    _matchOrder.clear();
    _attempts = 0;
    _streak = 0;
    _bestStreak = 0;
    _feedbackText = null;
    _feedbackSuccess = null;

    _scheduleMeasure();
  }

  void _scheduleMeasure() {
    if (_layoutScheduled) return;
    _layoutScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _layoutScheduled = false;
      if (!mounted) return;
      _measureConnectors();
    });
  }

  void _measureConnectors() {
    final boardBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (boardBox == null || !boardBox.hasSize) return;

    final next = <String, (double, double)>{};
    for (final id in _matchedIds) {
      final leftBox =
          _leftKeys[id]?.currentContext?.findRenderObject() as RenderBox?;
      final rightBox =
          _rightKeys[id]?.currentContext?.findRenderObject() as RenderBox?;
      if (leftBox == null || rightBox == null) continue;
      if (!leftBox.hasSize || !rightBox.hasSize) continue;

      final leftCenter = leftBox.localToGlobal(
        Offset(leftBox.size.width, leftBox.size.height / 2),
        ancestor: boardBox,
      );
      final rightCenter = rightBox.localToGlobal(
        Offset(0, rightBox.size.height / 2),
        ancestor: boardBox,
      );
      next[id] = (leftCenter.dy, rightCenter.dy);
    }

    var changed = next.length != _lineEndpoints.length;
    if (!changed) {
      for (final entry in next.entries) {
        final prev = _lineEndpoints[entry.key];
        if (prev == null ||
            (prev.$1 - entry.value.$1).abs() > 0.5 ||
            (prev.$2 - entry.value.$2).abs() > 0.5) {
          changed = true;
          break;
        }
      }
    }
    if (changed) {
      setState(() {
        _lineEndpoints
          ..clear()
          ..addAll(next);
      });
    }
  }

  void _tapTamil(String id) {
    if (_matchedIds.contains(id)) return;
    setState(() {
      _wrongTamilId = null;
      _wrongEnglishId = null;
      if (_selectedTamilId == id) {
        _selectedTamilId = null;
        return;
      }
      _selectedTamilId = id;
    });
    _evaluatePair();
  }

  void _tapEnglish(String id) {
    if (_matchedIds.contains(id)) return;
    setState(() {
      _wrongTamilId = null;
      _wrongEnglishId = null;
      if (_selectedEnglishId == id) {
        _selectedEnglishId = null;
        return;
      }
      _selectedEnglishId = id;
    });
    _evaluatePair();
  }

  void _evaluatePair() {
    final tamilId = _selectedTamilId;
    final englishId = _selectedEnglishId;
    if (tamilId == null || englishId == null) return;

    final isMatch = tamilId == englishId;
    setState(() {
      _attempts += 1;
      if (isMatch) {
        _matchedIds.add(tamilId);
        _matchOrder.add(tamilId);
        _selectedTamilId = null;
        _selectedEnglishId = null;
        _wrongTamilId = null;
        _wrongEnglishId = null;
        _streak += 1;
        if (_streak > _bestStreak) _bestStreak = _streak;
        _feedbackText = 'Matched! · சரியான இணைப்பு!';
        _feedbackSuccess = true;
      } else {
        _wrongTamilId = tamilId;
        _wrongEnglishId = englishId;
        _selectedTamilId = null;
        _selectedEnglishId = null;
        _streak = 0;
        _feedbackText = 'Not a match — try again! · மீண்டும் முயற்சிக்கவும்';
        _feedbackSuccess = false;
      }
    });

    if (isMatch) {
      _scheduleMeasure();
      if (_matchedIds.length == _roundPairs.length) {
        widget.onRoundCompleted?.call(_matchedIds.length, _attempts);
      }
    }
  }

  void _restartRound() {
    widget.pronunciationController.stop();
    setState(() {
      _prepareRound(resetRoundIndex: false);
    });
  }

  void _nextRound() {
    widget.pronunciationController.stop();
    setState(() {
      _roundIndex += 1;
      _prepareRound(resetRoundIndex: false);
    });
  }

  Color _lineColorFor(BuildContext context, int index) {
    final colors = Theme.of(context).colorScheme;
    final custom = context.transliaColors;
    final palette = <Color>[
      custom.success,
      colors.primary,
      colors.secondary,
      custom.info,
      custom.warning,
    ];
    return palette[index % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    if (_roundPairs.isEmpty) {
      return TransliaCard(
        padding: AppSpacing.cardPadding,
        child: Text(
          'No words available for matching yet.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      );
    }

    final totalPairs = _roundPairs.length;
    final matchedCount = _matchedIds.length;
    final isComplete = matchedCount == totalPairs;
    final progress = matchedCount / totalPairs;
    final accuracy = _attempts == 0
        ? 0
        : ((matchedCount / _attempts) * 100).round();
    final hasMultipleRounds = widget.entries.length > totalPairs;

    // Re-measure after layout changes (e.g., resizing or orientation).
    _scheduleMeasure();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Score, Streak & Round Counter
        Row(
          children: [
            Flexible(
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  LanguageBadge(label: 'Matched: $matchedCount / $totalPairs'),
                  LanguageBadge(
                    label: 'Attempts: $_attempts',
                    backgroundColor: colors.surfaceContainerHigh,
                    foregroundColor: colors.onSurfaceVariant,
                  ),
                  if (_streak >= 2)
                    LanguageBadge(
                      label: 'Streak: $_streak',
                      backgroundColor: custom.warningContainer,
                      foregroundColor: custom.warning,
                    ),
                ],
              ),
            ),
            AppSpacing.hGapXs,
            Text(
              'Round ${_roundIndex + 1}',
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
        AppSpacing.gapXs,
        ClipRRect(
          borderRadius: AppSpacing.borderPill,
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: colors.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation<Color>(
              isComplete ? custom.success : colors.primary,
            ),
          ),
        ),
        AppSpacing.gapSm,
        // Instructions
        Row(
          children: [
            Expanded(
              child: Text(
                'Tap a Tamil word, then tap its English meaning to connect them.',
                style: theme.textTheme.bodySmall,
              ),
            ),
            if (!isComplete)
              TextButton.icon(
                onPressed: _restartRound,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Reset'),
              ),
          ],
        ),
        AppSpacing.gapXs,
        // Instant feedback banner
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: _feedbackText == null || isComplete
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: (_feedbackSuccess ?? false)
                          ? custom.successContainer
                          : colors.errorContainer,
                      borderRadius: AppSpacing.borderSm,
                      border: Border.all(
                        color: (_feedbackSuccess ?? false)
                            ? custom.success
                            : colors.error,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          (_feedbackSuccess ?? false)
                              ? Icons.check_circle_rounded
                              : Icons.info_rounded,
                          size: 18,
                          color: (_feedbackSuccess ?? false)
                              ? custom.success
                              : colors.error,
                        ),
                        AppSpacing.hGapXs,
                        Expanded(
                          child: Text(
                            _feedbackText!,
                            style: AppTypography.tamil(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                              color: (_feedbackSuccess ?? false)
                                  ? custom.success
                                  : colors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        // Column headers
        Row(
          children: [
            Expanded(
              child: Text(
                'தமிழ் சொற்கள்',
                style: AppTypography.tamil(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: colors.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 36),
            Expanded(
              child: Text(
                'English Meanings',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.secondary,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        AppSpacing.gapXs,
        // Two-column matching board with curved SVG-like connector painter
        Stack(
          key: _boardKey,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _PairConnectorPainter(
                    endpoints: _lineEndpoints,
                    matchOrder: _matchOrder,
                    colorForIndex: (i) => _lineColorFor(context, i),
                  ),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left column: Tamil words
                Expanded(
                  child: Column(
                    children: _roundPairs.map((entry) {
                      final isMatched = _matchedIds.contains(entry.id);
                      final isSelected = _selectedTamilId == entry.id;
                      final isWrong = _wrongTamilId == entry.id;
                      final pairIndex = _matchOrder.indexOf(entry.id);
                      final pairColor = pairIndex >= 0
                          ? _lineColorFor(context, pairIndex)
                          : custom.success;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: _MatchTile(
                          key: _leftKeys[entry.id],
                          isMatched: isMatched,
                          isSelected: isSelected,
                          isWrong: isWrong,
                          accentColor: isMatched ? pairColor : colors.primary,
                          onTap: () => _tapTamil(entry.id),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.tamil,
                                      style: AppTypography.tamil(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        height: 1.35,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                    Text(
                                      entry.pronunciation,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 11,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              if (isMatched)
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: pairColor,
                                )
                              else
                                PronunciationIconButton(
                                  controller: widget.pronunciationController,
                                  audioKey: 'match_ta_${entry.id}',
                                  text: entry.tamil,
                                  language: PronunciationLanguage.tamil,
                                  size: 32,
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 36),
                // Right column: English meanings (shuffled)
                Expanded(
                  child: Column(
                    children: _shuffledEnglish.map((entry) {
                      final isMatched = _matchedIds.contains(entry.id);
                      final isSelected = _selectedEnglishId == entry.id;
                      final isWrong = _wrongEnglishId == entry.id;
                      final pairIndex = _matchOrder.indexOf(entry.id);
                      final pairColor = pairIndex >= 0
                          ? _lineColorFor(context, pairIndex)
                          : custom.success;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: _MatchTile(
                          key: _rightKeys[entry.id],
                          isMatched: isMatched,
                          isSelected: isSelected,
                          isWrong: isWrong,
                          accentColor: isMatched ? pairColor : colors.secondary,
                          onTap: () => _tapEnglish(entry.id),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.english,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      entry.meaningEn,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 11,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              if (isMatched) ...[
                                AppSpacing.hGapXxs,
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: pairColor,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
        // Completion Summary Card
        if (isComplete) ...[
          AppSpacing.gapMd,
          TransliaCard(
            variant: TransliaCardVariant.elevated,
            padding: AppSpacing.cardPadding,
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: custom.successContainer,
                    borderRadius: AppSpacing.borderXl,
                  ),
                  child: Icon(
                    Icons.emoji_events_rounded,
                    size: 32,
                    color: custom.success,
                  ),
                ),
                AppSpacing.gapSm,
                Text(
                  'All Pairs Matched! · அனைத்தும் இணைக்கப்பட்டது!',
                  style: AppTypography.tamil(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: colors.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gapXs,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  alignment: WrapAlignment.center,
                  children: [
                    LanguageBadge(label: 'Accuracy: $accuracy%'),
                    LanguageBadge(
                      label: 'Attempts: $_attempts',
                      backgroundColor: colors.surfaceContainerHigh,
                      foregroundColor: colors.onSurfaceVariant,
                    ),
                    LanguageBadge(
                      label: 'Best Streak: $_bestStreak',
                      backgroundColor: colors.secondaryContainer,
                      foregroundColor: colors.secondary,
                    ),
                  ],
                ),
                AppSpacing.gapMd,
                Row(
                  children: [
                    Expanded(
                      child: TransliaButton(
                        label: 'Play Again',
                        icon: Icons.replay_rounded,
                        variant: TransliaButtonVariant.outlined,
                        onPressed: _restartRound,
                      ),
                    ),
                    if (hasMultipleRounds) ...[
                      AppSpacing.hGapSm,
                      Expanded(
                        child: TransliaButton(
                          label: 'Next Round',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: _nextRound,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    super.key,
    required this.isMatched,
    required this.isSelected,
    required this.isWrong,
    required this.accentColor,
    required this.onTap,
    required this.child,
  });

  final bool isMatched;
  final bool isSelected;
  final bool isWrong;
  final Color accentColor;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final custom = context.transliaColors;

    Color bg = colors.surface;
    Color border = custom.cardBorder;
    double borderWidth = AppSpacing.borderThin;

    if (isMatched) {
      bg = accentColor.withValues(alpha: 0.12);
      border = accentColor;
      borderWidth = AppSpacing.borderFocus;
    } else if (isWrong) {
      bg = colors.errorContainer;
      border = colors.error;
      borderWidth = AppSpacing.borderFocus;
    } else if (isSelected) {
      bg = accentColor.withValues(alpha: 0.12);
      border = accentColor;
      borderWidth = AppSpacing.borderFocus;
    }

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: !isMatched,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isMatched ? null : onTap,
          borderRadius: AppSpacing.borderMd,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppSpacing.borderMd,
              border: Border.all(color: border, width: borderWidth),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _PairConnectorPainter extends CustomPainter {
  _PairConnectorPainter({
    required this.endpoints,
    required this.matchOrder,
    required this.colorForIndex,
  });

  final Map<String, (double, double)> endpoints;
  final List<String> matchOrder;
  final Color Function(int index) colorForIndex;

  @override
  void paint(Canvas canvas, Size size) {
    const gapWidth = 36.0;
    final startX = (size.width - gapWidth) / 2;
    final endX = startX + gapWidth;
    final midX = size.width / 2;

    for (var i = 0; i < matchOrder.length; i++) {
      final id = matchOrder[i];
      final pair = endpoints[id];
      if (pair == null) continue;

      final color = colorForIndex(i);
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final path = Path()
        ..moveTo(startX, pair.$1)
        ..cubicTo(midX, pair.$1, midX, pair.$2, endX, pair.$2);
      canvas.drawPath(path, paint);

      final dotPaint = Paint()..color = color;
      canvas.drawCircle(Offset(startX, pair.$1), 3.6, dotPaint);
      canvas.drawCircle(Offset(endX, pair.$2), 3.6, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PairConnectorPainter oldDelegate) {
    return oldDelegate.endpoints != endpoints ||
        oldDelegate.matchOrder != matchOrder;
  }
}
