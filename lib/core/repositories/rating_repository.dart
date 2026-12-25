import '../demo/demo_store.dart';
import '../models/reward_model.dart';
import 'demo_repositories.dart';
import 'rating_repository_impl.dart';

/// Ratings are written once per completed connection per rater.
/// The Firestore implementation uses a deterministic document id
/// (applicationId_fromUid) and rules deny updates, so a rating
/// cannot be duplicated or edited after the fact.
abstract class RatingRepository {
  factory RatingRepository.create() => DemoStore.instance.demoMode
      ? DemoRatingRepository()
      : RatingRepositoryImpl();

  Future<void> addRating({
    required String applicationId,
    required String requestId,
    required String fromUid,
    required String toUid,
    required int stars,
    String comment = '',
  });

  Stream<List<RewardModel>> watchRatingsFor(String uid);

  /// Whether [fromUid] already rated this connection (one rating
  /// per connection per rater), so rate buttons can hide.
  Future<bool> hasRated(String applicationId, String fromUid);
}
