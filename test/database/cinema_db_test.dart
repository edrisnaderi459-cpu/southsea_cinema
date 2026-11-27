import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late CinemaDatabase cinemaDatabase;

  setUp(() {
    cinemaDatabase = CinemaDatabase(databasePath: inMemoryDatabasePath);
  });

  tearDown(() async {
    await cinemaDatabase.close();
  });

  test('Database creates sample bookings', () async {
    final bookings = await cinemaDatabase.getBookings();

    expect(bookings.length, 3);
    expect(bookings.first.bookingNumber, 1003);
    expect(bookings.last.bookingNumber, 1001);
  });

  test('Database inserts and retrieves a booking', () async {
    const booking = Booking(
      bookingNumber: 1004,
      summary: '2 x Film Tickets',
      total: 16.50,
      date: '04/01/2026 12:00',
    );

    await cinemaDatabase.insertBooking(booking);

    final bookings = await cinemaDatabase.getBookings();

    expect(bookings.length, 4);
    expect(bookings.first.bookingNumber, 1004);
    expect(bookings.first.summary, '2 x Film Tickets');
  });

  test('Database returns the next booking number', () async {
    final nextNumber = await cinemaDatabase.getNextBookingNumber();

    expect(nextNumber, 1004);
  });
}
