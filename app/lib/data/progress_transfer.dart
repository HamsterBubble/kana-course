import 'dart:convert';

import 'progress_record_codec.dart';

class ProgressTransferException implements Exception {
  final String message;
  ProgressTransferException(this.message);

  @override
  String toString() => message;
}

/// Export/import [ProgressRecord] as portable JSON. See CONTEXT.md.
class ProgressTransfer {
  static String encode(Map<String, dynamic> json) =>
      const JsonEncoder.withIndent('  ').convert(json);

  static Map<String, dynamic> decode(String json) {
    final parsed = jsonDecode(json);
    if (parsed is! Map<String, dynamic>) {
      throw ProgressTransferException('进度文件格式无效');
    }
    return parsed;
  }

  static Map<String, dynamic> validateAndParse(String json) {
    try {
      final map = decode(json);
      ProgressRecordCodec.fromJson(map);
      return map;
    } on FormatException catch (e) {
      throw ProgressTransferException('无法读取进度：${e.message}');
    }
  }
}
