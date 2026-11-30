import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';

class FakeCinemaDatabase extends CinemaDatabase {
  Booking? savedBooking;

  @override
  Future<int> getNextBookingNumber() async => 1004;

  @override
  Future<int> insertBooking(Booking booking) async {
    savedBooking = booking;
    return 1;
  }

  @override
  Future<List<Booking>> getBookings() async =>
      savedBooking == null ? [] : [savedBooking!];
}

final fakeCinemaDatabase = FakeCinemaDatabase();

Future<void> pumpHomePage(WidgetTester tester) async {
  await tester.pumpWidget(
    SouthseaCinemaApp(
      cinemaDatabase: fakeCinemaDatabase,
    ),
  );

  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });

  await tester.pump();

  expect(find.text('BOOK NOW'), findsNWidgets(2));
}

Future<void> addOneTicket(WidgetTester tester, int movieIndex) async {
  final bookNowButton = find.text('BOOK NOW').at(movieIndex);

  // Scroll the movie button into view.
  await tester.ensureVisible(bookNowButton);
  await tester.pumpAndSettle();

  await tester.tap(bookNowButton);
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.byType(DropdownMenu<int>));
  await tester.pumpAndSettle();

  await tester.tap(find.byType(DropdownMenu<int>));
  await tester.pumpAndSettle();

  await tester.tap(find.text('1').last);
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.text('Add to order'));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Add to order'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets(
    'JSON movies can be booked, removed and checked out',
    (WidgetTester tester) async {
      final basket = BasketRepository.instance;
      basket.clearBasket();

      await pumpHomePage(tester);

      expect(find.textContaining('Interstellar'), findsOneWidget);
      expect(find.textContaining('Spider-Man'), findsOneWidget);

      await addOneTicket(tester, 0);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      await addOneTicket(tester, 1);

      expect(basket.items.length, 2);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      await tester.tap(find.text('My Basket'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Interstellar'), findsOneWidget);
      expect(find.textContaining('Spider-Man'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();

      expect(find.textContaining('Spider-Man'), findsOneWidget);
      expect(find.textContaining('Interstellar'), findsNothing);
      expect(basket.items.length, 1);

      final buyTicketsButton = find.text('BUY TICKETS');
      await tester.ensureVisible(buyTicketsButton);
      await tester.pumpAndSettle();
      await tester.tap(buyTicketsButton);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Thank you for your order!'),
        findsOneWidget,
      );
      expect(find.textContaining('Booking number:'), findsOneWidget);
      expect(find.textContaining('Booking #'), findsOneWidget);
      expect(basket.items, isEmpty);
      expect(fakeCinemaDatabase.savedBooking?.bookingNumber, 1004);
    },
  );

  testWidgets(
    'Basket shows a message when there are no previous bookings',
    (WidgetTester tester) async {
      final emptyDatabase = FakeCinemaDatabase();

      BasketRepository.instance.clearBasket();

      await tester.pumpWidget(
        MaterialApp(
          home: BasketView(
            cinemaDatabase: emptyDatabase,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('No previous bookings found.'),
        findsOneWidget,
      );
    },
  );
}
