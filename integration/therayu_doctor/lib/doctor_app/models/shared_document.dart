class SharedDocument {
  final int id;
  final String fileName;
  final String? contentType;
  final int? fileSizeBytes;
  final int ownerId;
  final String ownerRole;
  final int recipientId;
  final String recipientRole;
  final int? appointmentId;
  final String? note;
  final String? url;
  final bool request;
  final DateTime? createdAt;

  SharedDocument({
    required this.id,
    required this.fileName,
    this.contentType,
    this.fileSizeBytes,
    required this.ownerId,
    required this.ownerRole,
    required this.recipientId,
    required this.recipientRole,
    this.appointmentId,
    this.note,
    this.url,
    this.request = false,
    this.createdAt,
  });

  /// True if this doctor received the document (someone shared it with them).
  bool incomingForDoctor(int drId) =>
      recipientId == drId && recipientRole.toUpperCase() == 'DOCTOR';

  factory SharedDocument.fromJson(Map<String, dynamic> json) {
    return SharedDocument(
      id: json['id'] as int,
      fileName: (json['fileName'] as String?) ?? 'Document',
      contentType: json['contentType'] as String?,
      fileSizeBytes: json['fileSizeBytes'] as int?,
      ownerId: (json['ownerId'] as int?) ?? 0,
      ownerRole: (json['ownerRole'] as String?) ?? '',
      recipientId: (json['recipientId'] as int?) ?? 0,
      recipientRole: (json['recipientRole'] as String?) ?? '',
      appointmentId: json['appointmentId'] as int?,
      note: json['note'] as String?,
      url: json['url'] as String?,
      request: json['request'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
