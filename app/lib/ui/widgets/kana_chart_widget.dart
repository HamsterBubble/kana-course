import 'package:flutter/material.dart';

import '../../domain/kana.dart';
import '../../domain/kana_registry.dart';
import '../../domain/kana_row.dart';
import '../theme/app_theme.dart';

const _practiceCellHeight = 50.0;
const _practiceRomajiSize = 12.5;
const _practiceRomajiHighlightSize = 13.5;

/// Fifty-kana heatmap in classic gojūon grid layout. See CONTEXT.md "Kana heatmap".
class KanaChartWidget extends StatelessWidget {
  final Script script;
  final int Function(String kanaId) masteryPercentFor;
  final Set<String> unlockedIds;
  final bool showRomaji;
  final void Function(KanaRow row)? onRowPractice;
  final Set<String> highlightIds;
  final bool practiceMode;

  const KanaChartWidget({
    super.key,
    required this.script,
    required this.masteryPercentFor,
    required this.unlockedIds,
    this.showRomaji = false,
    this.onRowPractice,
    this.highlightIds = const {},
    this.practiceMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final seion = KanaRowCatalog.rowsFor(
      script,
    ).where((r) => r.soundClass == SoundClass.seion).toList();
    final extended = KanaRowCatalog.rowsFor(
      script,
    ).where((r) => r.soundClass != SoundClass.seion).toList();

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: practiceMode ? MainAxisSize.min : MainAxisSize.max,
      children: [
        for (final row in seion)
          _SeionRowBlock(
            row: row,
            script: script,
            masteryPercentFor: masteryPercentFor,
            unlockedIds: unlockedIds,
            showRomaji: showRomaji,
            onRowPractice: practiceMode ? null : onRowPractice,
            highlightIds: highlightIds,
            practiceMode: practiceMode,
          ),
        if (extended.isNotEmpty) ...[
          SizedBox(height: practiceMode ? 10 : 12),
          if (practiceMode) ...[
            const _PracticeSectionDivider(label: '浊音·拗音·其他'),
            const SizedBox(height: 8),
          ] else ...[
            Text('浊音·拗音·其他', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
          ],
        ],
        for (final row in extended)
          _CompactRowBlock(
            row: row,
            script: script,
            masteryPercentFor: masteryPercentFor,
            unlockedIds: unlockedIds,
            showRomaji: showRomaji,
            onRowPractice: practiceMode ? null : onRowPractice,
            highlightIds: highlightIds,
            practiceMode: practiceMode,
          ),
      ],
    );

    if (practiceMode) {
      return _PracticeChartShell(child: content);
    }
    return content;
  }
}

/// Seion rows use the classic 5-column gojūon grid (や/わ行含空位).
class _SeionRowBlock extends StatelessWidget {
  final KanaRow row;
  final Script script;
  final int Function(String kanaId) masteryPercentFor;
  final Set<String> unlockedIds;
  final bool showRomaji;
  final void Function(KanaRow row)? onRowPractice;
  final Set<String> highlightIds;
  final bool practiceMode;

  const _SeionRowBlock({
    required this.row,
    required this.script,
    required this.masteryPercentFor,
    required this.unlockedIds,
    required this.showRomaji,
    this.onRowPractice,
    this.highlightIds = const {},
    this.practiceMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final cells = _cellsForRow(row.id, script);
    return Padding(
      padding: EdgeInsets.only(bottom: practiceMode ? 6 : 8),
      child: practiceMode
          ? _PracticeLabeledRow(
              label: row.label,
              cells: cells,
              masteryPercentFor: masteryPercentFor,
              unlockedIds: unlockedIds,
              highlightIds: highlightIds,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RowLabel(
                  label: row.label,
                  onPractice: onRowPractice == null
                      ? null
                      : () => onRowPractice!(row),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    for (final kana in cells)
                      Expanded(
                        child: kana == null
                            ? const SizedBox(height: 52)
                            : _KanaCellTile(
                                kana: kana,
                                percent: masteryPercentFor(kana.id),
                                unlocked: unlockedIds.contains(kana.id),
                                showRomaji: showRomaji,
                                highlighted: highlightIds.contains(kana.id),
                              ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }

  static List<Kana?> _cellsForRow(String rowId, Script script) {
    Kana? find(String romaji) => KanaRegistry.byRomaji(romaji, script);
    return switch (rowId) {
      'seion-a' => [find('a'), find('i'), find('u'), find('e'), find('o')],
      'seion-ka' => [
        find('ka'),
        find('ki'),
        find('ku'),
        find('ke'),
        find('ko'),
      ],
      'seion-sa' => [
        find('sa'),
        find('shi'),
        find('su'),
        find('se'),
        find('so'),
      ],
      'seion-ta' => [
        find('ta'),
        find('chi'),
        find('tsu'),
        find('te'),
        find('to'),
      ],
      'seion-na' => [
        find('na'),
        find('ni'),
        find('nu'),
        find('ne'),
        find('no'),
      ],
      'seion-ha' => [
        find('ha'),
        find('hi'),
        find('fu'),
        find('he'),
        find('ho'),
      ],
      'seion-ma' => [
        find('ma'),
        find('mi'),
        find('mu'),
        find('me'),
        find('mo'),
      ],
      'seion-ya' => [find('ya'), null, find('yu'), null, find('yo')],
      'seion-ra' => [
        find('ra'),
        find('ri'),
        find('ru'),
        find('re'),
        find('ro'),
      ],
      'seion-wa' => [find('wa'), null, null, find('wo'), find('n')],
      _ =>
        rowId.startsWith('seion-')
            ? KanaRowCatalog.byId(rowId)!.kanaFor(script).cast<Kana?>()
            : const <Kana?>[],
    };
  }
}

/// Dakuten / yōon / っ / ー — same row grid, only occupied slots.
class _CompactRowBlock extends StatelessWidget {
  final KanaRow row;
  final Script script;
  final int Function(String kanaId) masteryPercentFor;
  final Set<String> unlockedIds;
  final bool showRomaji;
  final void Function(KanaRow row)? onRowPractice;
  final Set<String> highlightIds;
  final bool practiceMode;

  const _CompactRowBlock({
    required this.row,
    required this.script,
    required this.masteryPercentFor,
    required this.unlockedIds,
    required this.showRomaji,
    this.onRowPractice,
    this.highlightIds = const {},
    this.practiceMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final kanaList = row.kanaFor(script);
    final slots = List<Kana?>.filled(5, null);
    if (kanaList.length == 1) {
      slots[2] = kanaList[0];
    } else if (kanaList.length == 3) {
      slots[0] = null;
      slots[1] = kanaList[0];
      slots[2] = kanaList[1];
      slots[3] = kanaList[2];
      slots[4] = null;
    } else if (kanaList.length == 4) {
      for (var i = 0; i < 4; i++) {
        slots[i] = kanaList[i];
      }
    } else {
      for (var i = 0; i < kanaList.length && i < 5; i++) {
        slots[i] = kanaList[i];
      }
    }

    return Padding(
      padding: EdgeInsets.only(bottom: practiceMode ? 6 : 6),
      child: practiceMode
          ? _PracticeLabeledRow(
              label: row.label,
              cells: slots,
              masteryPercentFor: masteryPercentFor,
              unlockedIds: unlockedIds,
              highlightIds: highlightIds,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RowLabel(
                  label: row.label,
                  onPractice: onRowPractice == null
                      ? null
                      : () => onRowPractice!(row),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    for (final kana in slots)
                      Expanded(
                        child: kana == null
                            ? const SizedBox(height: 48)
                            : _KanaCellTile(
                                kana: kana,
                                percent: masteryPercentFor(kana.id),
                                unlocked: unlockedIds.contains(kana.id),
                                showRomaji: showRomaji,
                                compact: true,
                                highlighted: highlightIds.contains(kana.id),
                              ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _RowLabel extends StatelessWidget {
  final String label;
  final VoidCallback? onPractice;

  const _RowLabel({required this.label, this.onPractice});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        if (onPractice != null) ...[
          const SizedBox(width: 4),
          InkWell(
            onTap: onPractice,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                Icons.fitness_center_outlined,
                size: 14,
                color: AppTheme.vermillion.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PracticeChartShell extends StatelessWidget {
  final Widget child;

  const _PracticeChartShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.hairline),
        boxShadow: [
          BoxShadow(
            color: AppTheme.ink.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppTheme.ink.withValues(alpha: 0.03),
            blurRadius: 1,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 12, 12),
        child: child,
      ),
    );
  }
}

class _PracticeSectionDivider extends StatelessWidget {
  final String label;

  const _PracticeSectionDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: AppTheme.ink.withValues(alpha: 0.5),
    );
    return Row(
      children: [
        Expanded(child: Divider(color: AppTheme.hairline, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(label, style: style),
        ),
        Expanded(child: Divider(color: AppTheme.hairline, height: 1)),
      ],
    );
  }
}

class _PracticeLabeledRow extends StatelessWidget {
  final String label;
  final List<Kana?> cells;
  final int Function(String kanaId) masteryPercentFor;
  final Set<String> unlockedIds;
  final Set<String> highlightIds;

  const _PracticeLabeledRow({
    required this.label,
    required this.cells,
    required this.masteryPercentFor,
    required this.unlockedIds,
    required this.highlightIds,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppTheme.paper,
              borderRadius: BorderRadius.circular(6),
            ),
            child: SizedBox(
              width: 40,
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                    color: AppTheme.ink.withValues(alpha: 0.62),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _PracticeGridRow(
                cells: cells,
                masteryPercentFor: masteryPercentFor,
                unlockedIds: unlockedIds,
                highlightIds: highlightIds,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeGridRow extends StatelessWidget {
  static final _gridBorder = BorderSide(
    color: AppTheme.ink.withValues(alpha: 0.1),
    width: 1,
  );

  final List<Kana?> cells;
  final int Function(String kanaId) masteryPercentFor;
  final Set<String> unlockedIds;
  final Set<String> highlightIds;

  const _PracticeGridRow({
    required this.cells,
    required this.masteryPercentFor,
    required this.unlockedIds,
    required this.highlightIds,
  });

  @override
  Widget build(BuildContext context) {
    return Table(
      border: TableBorder(
        top: _gridBorder,
        bottom: _gridBorder,
        left: _gridBorder,
        right: _gridBorder,
        horizontalInside: _gridBorder,
        verticalInside: _gridBorder,
      ),
      defaultColumnWidth: const FlexColumnWidth(),
      children: [
        TableRow(
          children: [
            for (final kana in cells)
              kana == null
                  ? const SizedBox(height: _practiceCellHeight)
                  : _KanaCellTile(
                      kana: kana,
                      percent: masteryPercentFor(kana.id),
                      unlocked: unlockedIds.contains(kana.id),
                      showRomaji: true,
                      highlighted: highlightIds.contains(kana.id),
                      practiceMode: true,
                    ),
          ],
        ),
      ],
    );
  }
}

class _KanaCellTile extends StatelessWidget {
  final Kana kana;
  final int percent;
  final bool unlocked;
  final bool showRomaji;
  final bool compact;
  final bool highlighted;
  final bool practiceMode;

  const _KanaCellTile({
    required this.kana,
    required this.percent,
    required this.unlocked,
    required this.showRomaji,
    this.compact = false,
    this.highlighted = false,
    this.practiceMode = false,
  });

  @override
  Widget build(BuildContext context) {
    if (practiceMode) {
      return _buildPracticeCell();
    }

    final height = compact
        ? (showRomaji ? 44.0 : 40.0)
        : (showRomaji ? 56.0 : 52.0);
    final bg = highlighted
        ? AppTheme.vermillion.withValues(alpha: 0.16)
        : !unlocked
        ? Colors.white
        : Color.lerp(Colors.white, AppTheme.moss, percent / 100) ??
              Colors.white;
    final border = highlighted
        ? AppTheme.vermillion
        : !unlocked
        ? AppTheme.hairline
        : (percent >= 85
              ? AppTheme.moss
              : AppTheme.vermillion.withValues(alpha: 0.4));
    final borderWidth = highlighted ? 2.0 : 1.0;

    return Padding(
      padding: EdgeInsets.all(2),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: border, width: borderWidth),
        ),
        child: SizedBox(
          height: height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                kana.glyph,
                style: TextStyle(
                  fontSize: compact ? 14 : 18,
                  fontWeight: highlighted ? FontWeight.w700 : FontWeight.normal,
                  color: highlighted ? AppTheme.vermillion : null,
                ),
              ),
              Text(
                unlocked ? '$percent%' : '—',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: compact ? 8 : 9),
              ),
              if (showRomaji)
                Text(
                  kana.romaji,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: compact ? 7 : 8,
                    color: highlighted
                        ? AppTheme.vermillion.withValues(alpha: 0.85)
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPracticeCell() {
    const cellHeight = _practiceCellHeight;
    final bg = highlighted
        ? AppTheme.vermillion.withValues(alpha: 0.1)
        : Colors.white;
    final glyphColor = highlighted
        ? AppTheme.vermillion
        : AppTheme.ink.withValues(alpha: 0.88);
    final romajiColor = highlighted
        ? AppTheme.vermillion
        : AppTheme.ink.withValues(alpha: 0.62);
    final romajiSize = highlighted
        ? _practiceRomajiHighlightSize
        : _practiceRomajiSize;

    return ColoredBox(
      color: bg,
      child: SizedBox(
        height: cellHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              kana.glyph,
              style: TextStyle(
                fontSize: highlighted ? 19 : 17,
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w600,
                height: 1,
                color: glyphColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              kana.romaji,
              style: TextStyle(
                fontSize: romajiSize,
                height: 1.1,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
                color: romajiColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
