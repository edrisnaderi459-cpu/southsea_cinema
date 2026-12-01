import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:southsea_cinema/models/booking.dart';

class CinemaDatabase {
  CinemaDatabase({this.databasePath});

  final String? databasePath;

  Database? _database;

  Future<Database> get database async {
    return _database ??= await openDatabase(
      databasePath ?? join(await getDatabasesPath(), 'southsea_cinema.db'),
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_number INTEGER NOT NULL,
        summary TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    final sampleBookings = [
      const Booking(
        bookingNumber: 1001,
        summary: '2 x Film Tickets',
        total: 16.50,
        date: '01/01/2026 09:05',
      ),
      const Booking(
        bookingNumber: 1002,
        summary: '1 x Film Ticket',
        total: 8.00,
        date: '02/01/2026 10:20',
      ),
      const Booking(
        bookingNumber: 1003,
        summary: '3 x Film Tickets',
        total: 24.00,
        date: '03/01/2026 11:30',
      ),
    ];

    for (final booking in sampleBookings) {
      await db.insert('bookings', booking.toMap());
    }
  }

  Future<int> insertBooking(Booking booking) async {
    final Database db = await database;
    return db.insert('bookings', booking.toMap());
  }

  Future<List<Booking>> getBookings() async {
    final Database db = await database;

    final rows = await db.query(
      'bookings',
      orderBy: 'booking_number DESC',
    );

    return rows.map((row) => Booking.fromMap(row)).toList();
  }

  Future<int> getNextBookingNumber() async {
    final Database db = await database;

    final result = await db.rawQuery(
      'SELECT MAX(booking_number) AS highest FROM bookings',
    );

    return ((result.first['highest'] as int?) ?? 1000) + 1;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
