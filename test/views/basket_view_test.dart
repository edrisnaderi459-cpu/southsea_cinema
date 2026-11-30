import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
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

void main() {
  final basket = BasketRepository.instance;

  setUp(() {
    basket.clearBasket();
  });

  testWidgets('Basket displays empty message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          cinemaDatabase: FakeCinemaDatabase(),
        ),
      ),
    );

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(find.text('No previous bookings found.'), findsOneWidget);
  });

  testWidgets('Basket displays added tickets and total', (tester) async {
    basket.addTicket(
      movieTitle: 'Interstellar',
      ticketPrice: 6.0,
      screeningDate: 'Sunday 4 Oct 2026 15:00',
    );

    basket.addTicket(
      movieTitle: 'Interstellar',
      ticketPrice: 6.0,
      screeningDate: 'Sunday 4 Oct 2026 15:00',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          cinemaDatabase: FakeCinemaDatabase(),
        ),
      ),
    );

    expect(find.text('2 Tickets'), findsOneWidget);
    expect(find.textContaining('Interstellar'), findsOneWidget);
    expect(find.text('£12.00'), findsOneWidget);
    expect(find.text('£16.00'), findsOneWidget);
  });

  testWidgets('Delete button removes tickets', (tester) async {
    basket.addTicket(
      movieTitle: 'Interstellar',
      ticketPrice: 6.0,
      screeningDate: 'Sunday 4 Oct 2026 15:00',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          cinemaDatabase: FakeCinemaDatabase(),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pump();

    expect(find.text('Your basket is empty'), findsOneWidget);
  });

  testWidgets('Buy tickets clears the basket', (tester) async {
    basket.addTicket(
      movieTitle: 'Interstellar',
      ticketPrice: 6.0,
      screeningDate: 'Sunday 4 Oct 2026 15:00',
    );
    final cinemaDatabase = FakeCinemaDatabase();

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          cinemaDatabase: cinemaDatabase,
        ),
      ),
    );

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
    expect(cinemaDatabase.savedBooking?.bookingNumber, 1004);
  });
}
