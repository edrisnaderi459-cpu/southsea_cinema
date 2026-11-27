import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  const booking = Booking(
    bookingNumber: 1004,
    summary: '2 x Film Tickets',
    total: 16.50,
    date: '01/01/2026 09:05',
  );

  test('New bookings omit database ids and convert to map', () {
    expect(booking.id, isNull);
    expect(booking.toMap(), {
      'booking_number': 1004,
      'summary': '2 x Film Tickets',
      'total': 16.50,
      'date': '01/01/2026 09:05',
    });
  });

  test('A database map converts back into a booking', () {
    final row = {
      'id': 7,
      'booking_number': 1010,
      'summary': '1 x Film Ticket',
      'total': 8.0,
      'date': '02/01/2026 10:20',
    };

    final restored = Booking.fromMap(row);

    expect(restored.id, 7);
    expect(restored.bookingNumber, 1010);
    expect(restored.summary, '1 x Film Ticket');
    expect(restored.total, 8.0);
    expect(restored.date, '02/01/2026 10:20');
    expect(restored.toMap(), row);
  });

  test('Booking converts an integer total into a double', () {
    final row = {
      'booking_number': 1011,
      'summary': '1 x Film Ticket',
      'total': 8,
      'date': '03/01/2026 11:30',
    };

    final restored = Booking.fromMap(row);

    expect(restored.total, 8.0);
    expect(restored.total, isA<double>());
  });
}
