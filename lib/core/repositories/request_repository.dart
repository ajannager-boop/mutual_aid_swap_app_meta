import '../models/request_model.dart';

abstract class RequestRepository {
  Stream<List<RequestModel>> watchRequests();

  Future<RequestModel> createRequest({
    required String ownerId,
    required String ownerName,
    required String title,
    required String description,
    required String offerCategory,
    String subcategory = '',
    String kind = 'request',
    required int validDays,
    String locationLabel = '',
    String countryCode = '',
    String city = '',
    double? latitude,
    double? longitude,
    String rewardNote = '',
    bool ownerVerified = false,
    int capacity = 1,
    DateTime? eventAt,
    bool repeatWeekly = false,
  });

  Future<void> updateRequest(RequestModel request);
  Future<void> deleteRequest(String id);
  Future<void> setStatus(String id, String status);
  Future<void> setParticipants(String id, List<String> participants);
}