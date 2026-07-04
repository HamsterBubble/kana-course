import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../application/progress_controller.dart';
import '../../application/progress_sync_controller.dart';
import '../../domain/kana.dart';
import '../../domain/kana_row.dart';
import '../../domain/practice_item.dart';
import '../../domain/study_stage.dart';
import '../../settings/app_settings.dart';
import '../keyboard/primary_action_keyboard.dart';
import '../theme/app_theme.dart';
import '../widgets/kana_chart_widget.dart';
import 'practice_session_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final progress = context.watch<ProgressController>();
    final sync = context.watch<ProgressSyncController>();
    if (!progress.isLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final session = progress.buildSession();
    final due = progress.dueCount;
    final weak = progress.weakCount;
    final row = progress.currentRow;
    final (rowDone, rowTotal) = progress.rowProgress;
    final stage = progress.record.stage;

    return PrimaryActionKeyboard(
      enabled: session.isNotEmpty,
      onAction: () => _startPractice(context, session),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('日语五十音'),
          actions: [
            IconButton(
              tooltip: settings.showRomaji ? '隐藏罗马音' : '显示罗马音',
              onPressed: () => settings.showRomaji = !settings.showRomaji,
              icon: Icon(
                settings.showRomaji ? Icons.visibility : Icons.visibility_off,
              ),
            ),
            IconButton(
              tooltip: '设置',
              onPressed: () => _openSettings(context),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        body: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('打字练习', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      '日语五十音',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${stage.labelZh}阶段'
                              '${row != null
                                  ? ' · ${row.label}'
                                  : stage == StudyStage.mixed
                                  ? ' · 巩固练习'
                                  : ' · 已完成'}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (progress.phrasesUnlocked &&
                                stage != StudyStage.mixed) ...[
                              const SizedBox(height: 4),
                              Text(
                                '短语练习已解锁',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppTheme.moss),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _StatChip(
                                    icon: Icons.refresh,
                                    label: '待复习',
                                    value: '$due 项',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatChip(
                                    icon: Icons.warning_amber_outlined,
                                    label: '薄弱',
                                    value: '$weak 个',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: rowTotal > 0 ? rowDone / rowTotal : 0,
                                minHeight: 6,
                                backgroundColor: AppTheme.hairline,
                                color: AppTheme.vermillion,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              stage == StudyStage.mixed
                                  ? '混合阶段'
                                  : '行关卡 $rowDone / $rowTotal',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            _SyncStatusChip(
                              status: sync.status,
                              message: sync.message,
                              isSyncing: sync.isSyncing,
                              onTap: () => _openSettings(context),
                            ),
                            if (session.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              FilledButton.icon(
                                onPressed: () =>
                                    _startPractice(context, session),
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('继续练习（Enter）'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Text(
                  '假名热力图',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: TabBar(
                  controller: _tabController,
                  labelColor: AppTheme.vermillion,
                  indicatorColor: AppTheme.vermillion,
                  tabs: const [
                    Tab(text: '平假名'),
                    Tab(text: '片假名'),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              sliver: SliverToBoxAdapter(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: AnimatedBuilder(
                      animation: _tabController,
                      builder: (context, _) {
                        final script = _tabController.index == 0
                            ? Script.hiragana
                            : Script.katakana;
                        return KanaChartWidget(
                          script: script,
                          masteryPercentFor: progress.masteryPercentFor,
                          unlockedIds: progress.unlockedKanaIdsFor(script),
                          showRomaji: settings.showRomaji,
                          onRowPractice:
                              stage != StudyStage.mixed &&
                                  script == stage.primaryScript
                              ? (row) => _startRowPractice(context, row)
                              : null,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  void _startPractice(BuildContext context, List<PracticeItem> items) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => PracticeSessionScreen(
          items: items,
          onFinished: () {
            final nav = Navigator.of(routeContext);
            if (nav.canPop()) nav.pop();
          },
        ),
      ),
    );
  }

  void _startRowPractice(BuildContext context, KanaRow row) {
    final progress = context.read<ProgressController>();
    final session = progress.buildSession(focusRow: row);
    if (session.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => PracticeSessionScreen(
          items: session,
          focusRow: row,
          onFinished: () {
            final nav = Navigator.of(routeContext);
            if (nav.canPop()) nav.pop();
          },
        ),
      ),
    );
  }
}

class _SyncStatusChip extends StatelessWidget {
  final ProgressSyncStatus status;
  final String? message;
  final bool isSyncing;
  final VoidCallback onTap;

  const _SyncStatusChip({
    required this.status,
    required this.message,
    required this.isSyncing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _syncColor(context, status);
    return Material(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              if (isSyncing)
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                )
              else
                Icon(_syncIcon(status), size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message ?? _syncTitle(status),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.vermillion),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

IconData _syncIcon(ProgressSyncStatus status) {
  switch (status) {
    case ProgressSyncStatus.idle:
      return Icons.cloud_queue;
    case ProgressSyncStatus.syncing:
      return Icons.sync;
    case ProgressSyncStatus.synced:
      return Icons.cloud_done_outlined;
    case ProgressSyncStatus.conflict:
      return Icons.report_problem_outlined;
    case ProgressSyncStatus.failed:
      return Icons.cloud_off_outlined;
  }
}

Color _syncColor(BuildContext context, ProgressSyncStatus status) {
  switch (status) {
    case ProgressSyncStatus.synced:
      return AppTheme.moss;
    case ProgressSyncStatus.conflict:
    case ProgressSyncStatus.failed:
      return Theme.of(context).colorScheme.error;
    case ProgressSyncStatus.idle:
    case ProgressSyncStatus.syncing:
      return AppTheme.vermillion;
  }
}

String _syncTitle(ProgressSyncStatus status) {
  switch (status) {
    case ProgressSyncStatus.idle:
      return '尚未同步';
    case ProgressSyncStatus.syncing:
      return '正在同步';
    case ProgressSyncStatus.synced:
      return '进度已同步';
    case ProgressSyncStatus.conflict:
      return '需要选择进度版本';
    case ProgressSyncStatus.failed:
      return '同步失败';
  }
}
