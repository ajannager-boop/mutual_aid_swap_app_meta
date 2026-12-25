import '../models/message_model.dart';

/// Chat is scoped to one application (one accepted connection), never
/// to the listing itself, so different applicants never share a thread.
abstract class MessageRepository {
  Stream<List<MessageModel>> watchMessages(String applicationId, {int? limit});
  Future<void> sendMessage({
    required String applicationId,
    required String senderId,
    required String text,
  });

  /// Group-activity chat: one thread per listing, visible to the
  /// organizer and accepted participants only (rules enforce via
  /// the listing's participants list).
  Stream<List<MessageModel>> watchGroupMessages(String requestId, {int? limit});
  Future<void> sendGroupMessage({
    required String requestId,
    required String senderId,
    required String senderName,
    required String text,
  });
}
