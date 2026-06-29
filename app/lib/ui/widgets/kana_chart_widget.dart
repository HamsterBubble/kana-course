import 'package:flutter/material.dart';

import '../../domain/kana.dart';
import '../../domain/kana_progress.dart';
import '../../domain/kana_registry.dart';
import '../theme/app_theme.dart';
/// Progress map for one script — cell color reflects Introduced/Mastered.
class KanaChartWidget extends StatelessWidget {
  final Script script;
  final KanaProgress progress;
  final bool showRomaji;
  final void Function(Kana kana)? onCellTap;

  const KanaChartWidget({
    super.key,
    required this.script,
    required this.progress,
    this.showRomaji = true,
    this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    final rows = _chartRows(script);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in rows) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              row.label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Row(
            children: [
              for (final cell in row.cells)
                Expanded(
                  child: cell == null
                      ? const SizedBox(height: 52)
                      : _KanaCellTile(
                          kana: cell,
                          lifeCycle: progress.lifeCycleOf(cell.id),
                          showRomaji: showRomaji,
                          onTap: onCellTap == null
                              ? null
                              : () => onCellTap!(cell),
                        ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _KanaCellTile extends StatelessWidget {
  final Kana kana;
  final KanaLifeCycle lifeCycle;
  final bool showRomaji;
  final VoidCallback? onTap;

  const _KanaCellTile({
    required this.kana,
    required this.lifeCycle,
    required this.showRomaji,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = switch (lifeCycle) {
      KanaLifeCycle.notIntroduced => Colors.white,
      KanaLifeCycle.introduced => AppTheme.paper,
      KanaLifeCycle.mastered => AppTheme.moss.withValues(alpha: 0.15),
    };
    final border = switch (lifeCycle) {
      KanaLifeCycle.notIntroduced => AppTheme.hairline,
      KanaLifeCycle.introduced => AppTheme.vermillion.withValues(alpha: 0.4),
      KanaLifeCycle.mastered => AppTheme.moss,
    };

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  kana.glyph,
                  style: const TextStyle(fontSize: 18),
                ),
                if (showRomaji)
                  Text(
                    kana.romaji,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 9,
                        ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartRow {
  final String label;
  final List<Kana?> cells;
  const _ChartRow(this.label, this.cells);
}

List<_ChartRow> _chartRows(Script script) {
  final seion = KanaRegistry.byClass(SoundClass.seion, script);
  Kana? find(String romaji) {
    for (final k in seion) {
      if (k.romaji == romaji) return k;
    }
    return null;
  }

  return [
    _ChartRow('あ行', [find('a'), find('i'), find('u'), find('e'), find('o')]),
    _ChartRow('か行', [find('ka'), find('ki'), find('ku'), find('ke'), find('ko')]),
    _ChartRow('さ行', [find('sa'), find('shi'), find('su'), find('se'), find('so')]),
    _ChartRow('た行', [find('ta'), find('chi'), find('tsu'), find('te'), find('to')]),
    _ChartRow('な行', [find('na'), find('ni'), find('nu'), find('ne'), find('no')]),
    _ChartRow('は行', [find('ha'), find('hi'), find('fu'), find('he'), find('ho')]),
    _ChartRow('ま行', [find('ma'), find('mi'), find('mu'), find('me'), find('mo')]),
    _ChartRow('や行', [find('ya'), null, find('yu'), null, find('yo')]),
    _ChartRow('ら行', [find('ra'), find('ri'), find('ru'), find('re'), find('ro')]),
    _ChartRow('わ行', [find('wa'), null, null, find('wo'), find('n')]),
  ];
}
