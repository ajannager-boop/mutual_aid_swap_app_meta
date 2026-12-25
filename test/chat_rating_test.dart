import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/demo/demo_store.dart';

void main() {
  final store = DemoStore.instance;

  setUp(() {
    store.messages.clear();
    store.ratings.clear();
  });

  test('chat threads are isolated per application', () {
    store.addMessage('app-1', senderId: 'u1', text: 'hello one');
    store.addMessage('app-2', senderId: 'u2', text: 'hello two');
    expect(store.messagesOf('app-1').single.text, 'hello one');
    expect(store.messagesOf('app-2').single.text, 'hello two');
    expect(store.messagesOf('app-1').single.applicationId, 'app-1');
  });

  test('rating is once per connection and never for yourself', () {
    store.addRating(
      applicationId: 'app-1',
      requestId: 'r1',
      fromUid: 'u1',
      toUid: 'u2',
      stars: 5,
    );
    store.addRating(
      applicationId: 'app-1',
      requestId: 'r1',
      fromUid: 'u1',
      toUid: 'u2',
      stars: 1,
    );
    store.addRating(
      applicationId: 'app-2',
      requestId: 'r2',
      fromUid: 'u1',
      toUid: 'u1',
      stars: 5,
    );
    expect(store.ratings.length, 1);
    expect(store.ratings.single.stars, 5);
    expect(store.ratingFor('u2'), 5);
  });
}
