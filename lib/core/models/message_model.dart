class MessageModel {
  final String id;
  final String applicationId;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime createdAt;
  final bool read;

  MessageModel({
    required this.id,
    this.applicationId = '',
    required this.senderId,
    this.senderName = '',
    required this.text,
    DateTime? createdAt,
    this.read = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'applicationId': applicationId,
        'senderId': senderId,
        'senderName': senderName,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'read': read,
      };

  factory MessageModel.fromJson(Map<String, dynamic> json, {String? id}) {
    return MessageModel(
      id: id ?? (json['id'] ?? '').toString(),
      applicationId: (json['applicationId'] ?? '').toString(),
      senderId: (json['senderId'] ?? '').toString(),
      senderName: (json['senderName'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
      read: json['read'] == true,
    );
  }
}