import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../application/progress_controller.dart';
import '../../domain/kana.dart';
import '../../domain/kana_progress.dart';
import '../../domain/progress_gate.dart';
import '../../domain/study_queue.dart';
import '../../settings/app_settings.dart';
import '../keyboard/primary_action_keyboard.dart';
import '../theme/app_theme.dart';
import '../widgets/kana_chart_widget.dart';
import 'settings_screen.dart';
import 'study_session_screen.dart';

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
    if (!progress.isLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final queue = progress.studyQueue();
    final reviewCount =
        queue.where((i) => i.kind == StudyQueueItemKind.kanaReview).length;
    final gate = ProgressGate(progress.path);
    final nextLesson = gate.nextUnlocked(progress.record.kana);
    final mastered = progress.masteredCount;
    final total = progress.totalKanaCount;
    final pct = total > 0 ? (mastered / total * 100).round() : 0;

    return PrimaryActionKeyboard(
      enabled: queue.isNotEmpty,
      onAction: () => _continue(context, queue),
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
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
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
                  Text('从零开始', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text('日语五十音', style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _StatChip(
                                  icon: Icons.school_outlined,
                                  label: '已掌握',
                                  value: '$mastered / $total',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatChip(
                                  icon: Icons.refresh,
                                  label: '待复习',
                                  value: '$reviewCount 项',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: total > 0 ? mastered / total : 0,
                              minHeight: 6,
                              backgroundColor: AppTheme.hairline,
                              color: AppTheme.vermillion,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('掌握进度 $pct%',
                              style: Theme.of(context).textTheme.bodySmall),
                          if (nextLesson != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              '下一课',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppTheme.vermillion),
                            ),
                            Text(
                              nextLesson.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                          if (queue.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: () => _continue(context, queue),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('继续学习（Enter）'),
                            ),
                          ] else if (mastered >= total) ...[
                            const SizedBox(height: 16),
                            const Text('五十音已全部掌握，继续保持复习节奏。'),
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
              child: Text('五十音进度地图', style: Theme.of(context).textTheme.titleLarge),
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
              child: AnimatedBuilder(
                animation: _tabController,
                builder: (context, _) {
                  final script = _tabController.index == 0
                      ? Script.hiragana
                      : Script.katakana;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: KanaChartWidget(
                        script: script,
                        progress: progress.record.kana,
                        showRomaji: settings.showRomaji,
                        onCellTap: (kana) => _showKanaSheet(context, kana),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  void _continue(BuildContext context, List<StudyQueueItem> queue) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StudySessionScreen(
          queue: queue,
          onFinished: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _showKanaSheet(BuildContext context, Kana kana) {
    final progress = context.read<ProgressController>();
    final life = progress.record.kana.lifeCycleOf(kana.id);
    final status = switch (life) {
      KanaLifeCycle.notIntroduced => '未学习',
      KanaLifeCycle.introduced => '已引入',
      KanaLifeCycle.mastered => '已掌握',
    };
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(kana.glyph, style: Theme.of(ctx).textTheme.displayMedium),
            Text(kana.romaji),
            const SizedBox(height: 8),
            Text(status),
          ],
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
