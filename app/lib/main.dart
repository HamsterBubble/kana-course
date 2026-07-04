import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'application/progress_controller.dart';
import 'application/progress_sync_controller.dart';
import 'audio/audio_availability.dart';
import 'audio/lesson_audio_player.dart';
import 'content/corpus.dart';
import 'data/hive_progress_store.dart';
import 'data/hive_progress_sync_metadata_store.dart';
import 'data/hive_settings_store.dart';
import 'data/progress_sync_client.dart';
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

  final progressSyncMetadataStore = HiveProgressSyncMetadataStore();
  await progressSyncMetadataStore.init();

  final progressController = ProgressController(progressStore);
  await progressController.load();

  final corpus = await CorpusRepository().load();
  await progressController.setCorpus(corpus);

  final appSettings = AppSettings(settingsStore);
  await appSettings.load();

  final audioPlayer = LessonAudioPlayer();
  final audioAvailability = AudioAvailability();
  await audioAvailability.warmUp();

  final progressSyncController = ProgressSyncController(
    progress: progressController,
    client: HttpProgressSyncClient(http.Client()),
    metadataStore: progressSyncMetadataStore,
  );
  progressController.onRecordSaved =
      progressSyncController.onLocalProgressSaved;

  runApp(
    JapaneseKanaApp(
      progressController: progressController,
      progressSyncController: progressSyncController,
      appSettings: appSettings,
      audioPlayer: audioPlayer,
      audioAvailability: audioAvailability,
    ),
  );
  unawaited(progressSyncController.sync());
}

class JapaneseKanaApp extends StatelessWidget {
  final ProgressController progressController;
  final ProgressSyncController progressSyncController;
  final AppSettings appSettings;
  final LessonAudioPlayer audioPlayer;
  final AudioAvailability audioAvailability;

  const JapaneseKanaApp({
    super.key,
    required this.progressController,
    required this.progressSyncController,
    required this.appSettings,
    required this.audioPlayer,
    required this.audioAvailability,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appSettings),
        ChangeNotifierProvider.value(value: progressController),
        ChangeNotifierProvider.value(value: progressSyncController),
        Provider<LessonAudioPlayer>.value(value: audioPlayer),
        Provider<AudioAvailability>.value(value: audioAvailability),
      ],
      child: MaterialApp(
        title: '日语五十音',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const HomeScreen(),
      ),
    );
  }
}
