import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';
import 'message_repository.dart';

class MessageRepositoryImpl implements MessageRepository {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _messages(String applicationId) =>
      _db.collection('applications').doc(applicationId).collection('messages');

  @override
  Stream<List<MessageModel>> watchMessages(String applicationId,
      {int? limit}) {
    var query = _messages(applicationId).orderBy('createdAt', descending: true);
    if (limit != null) query = query.limit(limit);
    return query.snapshots().map((snap) => snap.docs
        .map((d) => MessageModel.fromJson(d.data(), id: d.id))
        .toList()
        .reversed
        .toList());
  }

  @override
  Future<void> sendMessage({
    required String applicationId,
    required String senderId,
    required String text,
  }) async {
    final doc = _messages(applicationId).doc();
    final message = MessageModel(
      id: doc.id,
      applicationId: applicationId,
      senderId: senderId,
      text: text,
    );
    await doc.set(message.toJson()..remove('id'));
  }

  CollectionReference<Map<String, dynamic>> _groupMessages(
          String requestId) =>
      _db.collection('requests').doc(requestId).collection('groupMessages');

  @override
  Stream<List<MessageModel>> watchGroupMessages(String requestId,
      {int? limit}) {
    var query =
        _groupMessages(requestId).orderBy('createdAt', descending: true);
    if (limit != null) query = query.limit(limit);
    return query.snapshots().map((snap) => snap.docs
        .map((d) => MessageModel.fromJson(d.data(), id: d.id))
        .toList()
        .reversed
        .toList());
  }

  @override
  Future<void> sendGroupMessage({
    required String requestId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    final doc = _groupMessages(requestId).doc();
    final message = MessageModel(
      id: doc.id,
      applicationId: requestId,
      senderId: senderId,
      senderName: senderName,
      text: text,
    );
    await doc.set(message.toJson()..remove('id'));
  }
}
