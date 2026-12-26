import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/demo/demo_store.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';
import 'package:mutual_aid_swap_app/l10n/app_localizations.dart';
import 'package:mutual_aid_swap_app/ui/widgets/app_logo.dart';
import 'package:mutual_aid_swap_app/ui/widgets/empty_state.dart';
import 'package:mutual_aid_swap_app/ui/widgets/request_card.dart';

Widget _wrap(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  // Avoid ML Kit translation timers in widget tests.
  DemoStore.instance.translateMessages = false;
  group('EmptyState', () {
    for (final brightness in Brightness.values) {
      testWidgets('renders title + hint in $brightness', (tester) async {
        await tester.pumpWidget(_wrap(
          const EmptyState(
            icon: Icons.notifications_none_rounded,
            title: 'No notifications yet',
            hint: 'Updates about your listings will appear here.',
          ),
          brightness: brightness,
        ));
        expect(find.text('No notifications yet'), findsOneWidget);
        expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('no overflow at 1.3 text scale', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: EmptyState(
            icon: Icons.favorite_border_rounded,
            title: 'No favorites yet',
            hint: 'Tap the heart on a listing to save it here for later.',
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
    });
  });

  group('RequestCard', () {
    RequestModel listing({int capacity = 1, List<String> participants = const []}) {
      return RequestModel(
        id: 'r1',
        ownerId: 'owner',
        ownerName: 'Elif D.',
        title: 'Sunday walking group in the park',
        description: 'Easy walk, coffee afterwards. Everyone welcome.',
        offerCategory: 'social',
        kind: 'offer',
        city: 'Eindhoven',
        countryCode: 'NL',
        capacity: capacity,
        participants: participants,
        expiresAt: DateTime.now().add(const Duration(days: 6)),
      );
    }

    testWidgets('shows title, favorite toggle with tooltip', (tester) async {
      var toggled = false;
      await tester.pumpWidget(_wrap(RequestCard(
        request: listing(),
        onInterest: () {},
        isFavorite: true,
        onFavoriteToggle: () => toggled = true,
      )));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 10));
      expect(find.textContaining('Sunday walking group'), findsWidgets);
      final fav = find.byTooltip('Remove from favorites');
      expect(fav, findsOneWidget);
      tester.widgetList<IconButton>(find.byType(IconButton)).first.onPressed!();
      expect(toggled, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('full group shows waitlist state without overflow at 1.3',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: RequestCard(
            request: listing(
                capacity: 2, participants: const ['owner', 'a', 'b']),
            onInterest: () {},
          ),
        ),
        brightness: Brightness.dark,
      ));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 10));
      expect(find.textContaining('waitlist'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('BrandMark renders at small and large sizes', (tester) async {
    await tester.pumpWidget(_wrap(const Column(children: [
      BrandMark(size: 27),
      BrandMark(size: 120),
    ])));
    expect(find.byType(BrandMark), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
