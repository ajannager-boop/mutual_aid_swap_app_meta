/// In-app notification.
///
/// New notifications are typed events with parameters, rendered in the
/// reader's language. [title]/[body] remain only as a legacy fallback
/// for notifications stored by older app versions.
class AppNotification {
  final String id;
  final String type; // '' = legacy free-text notification
  final String actorId;
  final String actorName;
  final String listingId;
  final String listingTitle;
  final String applicationId;
  final int stars;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  AppNotification({
    required this.id,
    this.type = '',
    this.actorId = '',
    this.actorName = '',
    this.listingId = '',
    this.listingTitle = '',
    this.applicationId = '',
    this.stars = 0,
    this.title = '',
    this.body = '',
    DateTime? createdAt,
    this.read = false,
  }) : createdAt = createdAt ?? DateTime.now();

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        type: type,
        actorId: actorId,
        actorName: actorName,
        listingId: listingId,
        listingTitle: listingTitle,
        applicationId: applicationId,
        stars: stars,
        title: title,
        body: body,
        createdAt: createdAt,
        read: read ?? this.read,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'actorId': actorId,
        'actorName': actorName,
        'listingId': listingId,
        'listingTitle': listingTitle,
        'applicationId': applicationId,
        'stars': stars,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'read': read,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json, {String? id}) {
    final rawDate = json['createdAt'];
    DateTime created;
    if (rawDate is DateTime) {
      created = rawDate;
    } else {
      created = DateTime.tryParse((rawDate ?? '').toString()) ?? DateTime.now();
    }
    return AppNotification(
      id: id ?? (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      actorId: (json['actorId'] ?? '').toString(),
      actorName: (json['actorName'] ?? '').toString(),
      listingId: (json['listingId'] ?? '').toString(),
      listingTitle: (json['listingTitle'] ?? '').toString(),
      applicationId: (json['applicationId'] ?? '').toString(),
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      createdAt: created,
      read: json['read'] == true,
    );
  }
}

/// Notification event types stored in Firestore / demo storage.
abstract final class NotificationType {
  static const applicationReceived = 'application_received';
  static const applicationAccepted = 'application_accepted';
  static const applicationRejected = 'application_rejected';
  static const messageReceived = 'message_received';
  static const helpCompleted = 'help_completed';
  static const listingExpired = 'listing_expired';
  static const groupMessage = 'group_message';
  static const eventReminder = 'event_reminder';
  static const eventCancelled = 'event_cancelled';
  static const participantRemoved = 'participant_removed';
  static const eventCompleted = 'event_completed';
  static const chatStarted = 'chat_started';
  static const notSelected = 'not_selected';
  static const spotOpened = 'spot_opened';
  static const listingClosed = 'listing_closed';
  static const applicantWithdrawn = 'applicant_withdrawn';
  static const listingRepublished = 'listing_republished';
}
