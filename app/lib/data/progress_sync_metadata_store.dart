class ProgressSyncMetadata {
  final DateTime? lastRemoteUpdatedAt;
  final String? lastSyncedPayloadJson;

  const ProgressSyncMetadata({
    this.lastRemoteUpdatedAt,
    this.lastSyncedPayloadJson,
  });

  factory ProgressSyncMetadata.empty() => const ProgressSyncMetadata();

  Map<String, dynamic> toJson() => {
    'lastRemoteUpdatedAt': lastRemoteUpdatedAt?.toUtc().toIso8601String(),
    'lastSyncedPayloadJson': lastSyncedPayloadJson,
  };

  factory ProgressSyncMetadata.fromJson(Map<String, dynamic> json) {
    final rawUpdatedAt = json['lastRemoteUpdatedAt'];
    return ProgressSyncMetadata(
      lastRemoteUpdatedAt: rawUpdatedAt is String
          ? DateTime.tryParse(rawUpdatedAt)
          : null,
      lastSyncedPayloadJson: json['lastSyncedPayloadJson'] as String?,
    );
  }
}

abstract class ProgressSyncMetadataStore {
  Future<ProgressSyncMetadata> load();
  Future<void> save(ProgressSyncMetadata metadata);
}

class InMemoryProgressSyncMetadataStore implements ProgressSyncMetadataStore {
  ProgressSyncMetadata metadata;

  InMemoryProgressSyncMetadataStore({ProgressSyncMetadata? initial})
    : metadata = initial ?? ProgressSyncMetadata.empty();

  @override
  Future<ProgressSyncMetadata> load() async => metadata;

  @override
  Future<void> save(ProgressSyncMetadata value) async {
    metadata = value;
  }
}
