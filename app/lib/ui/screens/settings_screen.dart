import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../application/progress_controller.dart';
import '../../audio/voice_pack.dart';
import '../../data/progress_transfer.dart';
import '../../settings/app_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  var _busy = false;

  Future<void> _exportProgress() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final progress = context.read<ProgressController>();
      final json = progress.exportProgressJsonPretty();
      final bytes = utf8.encode(json);
      await FilePicker.platform.saveFile(
        dialogTitle: '导出学习进度',
        fileName: 'japanese-kana-progress.json',
        type: FileType.custom,
        allowedExtensions: const ['json'],
        bytes: bytes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('进度已导出')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importProgress() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        withData: true,
      );
      if (!mounted) return;
      if (result == null || result.files.isEmpty) return;

      final progress = context.read<ProgressController>();
      final file = result.files.single;
      final json = file.bytes != null
          ? utf8.decode(file.bytes!)
          : await file.xFile.readAsString();

      await progress.importProgressJson(json);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('进度已恢复')),
      );
    } on ProgressTransferException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('显示罗马音'),
            subtitle: const Text('关闭后隐藏假名下方的罗马字'),
            value: settings.showRomaji,
            onChanged: _busy ? null : (v) => settings.showRomaji = v,
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('语音选择', style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final pack in VoicePackCatalog.packs)
            ListTile(
              enabled: !_busy,
              title: Text(pack.displayName),
              trailing: settings.selectedVoicePackId == pack.id
                  ? const Icon(Icons.check_circle)
                  : null,
              onTap: _busy
                  ? null
                  : () => settings.setSelectedVoicePackId(pack.id),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('进度转移', style: Theme.of(context).textTheme.titleMedium),
          ),
          ListTile(
            enabled: !_busy,
            leading: const Icon(Icons.upload_file),
            title: const Text('导出进度'),
            onTap: _busy ? null : _exportProgress,
          ),
          ListTile(
            enabled: !_busy,
            leading: const Icon(Icons.download),
            title: const Text('导入进度'),
            onTap: _busy ? null : _importProgress,
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '课时音频由 VOICEVOX 预生成。使用四国めたん语音时请注明：VOICEVOX:四国めたん',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
