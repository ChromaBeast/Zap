/// Strongly typed descriptor for files sent in Offline Nearby handshakes.
class OfflineNearbyFileDescriptor {
  final String id;
  final String name;
  final int size;
  final String? sha256;

  const OfflineNearbyFileDescriptor({
    required this.id,
    required this.name,
    required this.size,
    this.sha256,
  });

  factory OfflineNearbyFileDescriptor.fromMap(Map<String, dynamic> map) {
    return OfflineNearbyFileDescriptor(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      size: (map['size'] as num?)?.toInt() ?? 0,
      sha256: map['sha256']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'size': size,
      if (sha256 != null) 'sha256': sha256,
    };
  }
}
