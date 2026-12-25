class RewardModel {
  final String id;
  final String applicationId;
  final String requestId;
  final String fromUid;
  final String toUid;
  final int stars;
  final String comment;
  final DateTime createdAt;

  RewardModel({
    required this.id,
    this.applicationId = '',
    required this.requestId,
    required this.fromUid,
    required this.toUid,
    required this.stars,
    this.comment = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'applicationId': applicationId,
        'requestId': requestId,
        'fromUid': fromUid,
        'toUid': toUid,
        'stars': stars,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };

  factory RewardModel.fromJson(Map<String, dynamic> json, {String? id}) {
    return RewardModel(
      id: id ?? (json['id'] ?? '').toString(),
      applicationId: (json['applicationId'] ?? '').toString(),
      requestId: (json['requestId'] ?? '').toString(),
      fromUid: (json['fromUid'] ?? '').toString(),
      toUid: (json['toUid'] ?? '').toString(),
      stars: (json['stars'] is num) ? (json['stars'] as num).toInt() : 5,
      comment: (json['comment'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}