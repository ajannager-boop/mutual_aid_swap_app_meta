import '../models/message_model.dart';

/// Chat is scoped to one application (one accepted connection), never
/// to the listing itself, so different applicants never share a thread.
abstract class MessageRepository {
  Stream<List<MessageModel>> watchMessages(String applicationId);
  Future<void> sendMessage({
    required String applicationId,
    required String senderId,
    required String text,
  });
}
