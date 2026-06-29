import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'application/progress_controller.dart';
import 'audio/lesson_audio_player.dart';
import 'content/corpus.dart';
import 'data/hive_progress_store.dart';
import 'data/hive_settings_store.dart';
import 'settings/app_settings.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final progressStore = HiveProgressStore();
  await progressStore.init();

  final settingsStore = HiveSettingsStore();
  await settingsStore.init();

  final progressController = ProgressController(progressStore);
  await progressController.load();

  final corpus = await CorpusRepository().load();
  await progressController.setCorpus(corpus);

  final appSettings = AppSettings(settingsStore);
  await appSettings.load();

  final audioPlayer = LessonAudioPlayer();

  runApp(JapaneseKanaApp(
    progressController: progressController,
    appSettings: appSettings,
    audioPlayer: audioPlayer,
  ));
}

class JapaneseKanaApp extends StatelessWidget {
  final ProgressController progressController;
  final AppSettings appSettings;
  final LessonAudioPlayer audioPlayer;

  const JapaneseKanaApp({
    super.key,
    required this.progressController,
    required this.appSettings,
    required this.audioPlayer,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appSettings),
        ChangeNotifierProvider.value(value: progressController),
        Provider<LessonAudioPlayer>.value(value: audioPlayer),
      ],
      child: MaterialApp(
        title: '日语五十音',
        theme: AppTheme.light(),
        home: const HomeScreen(),
      ),
    );
  }
}
