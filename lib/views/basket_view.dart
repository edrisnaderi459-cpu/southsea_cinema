import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class BasketView extends StatefulWidget {
  const BasketView({
    super.key,
    this.cinemaDatabase,
  });

  final CinemaDatabase? cinemaDatabase;

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  String _message = '';
  final double serviceCharge = 4.00;

  List<Booking> _bookings = [];
  bool _isCheckingOut = false;
  late final CinemaDatabase _cinemaDatabase =
      widget.cinemaDatabase ?? CinemaDatabase();

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final bookings = await _cinemaDatabase.getBookings();

      if (!mounted) return;

      setState(() {
        _bookings = bookings;
      });
    } catch (error) {
      debugPrint('Error loading bookings: $error');
    }
  }

  Future<void> _checkout() async {
    final basket = BasketRepository.instance;

    if (basket.items.isEmpty || _isCheckingOut) return;

    setState(() {
      _isCheckingOut = true;
      _message = '';
    });

    try {
      final items = List<BasketItem>.from(basket.items);
      final bookingNumber = await _cinemaDatabase.getNextBookingNumber();

      final booking = Booking(
        bookingNumber: bookingNumber,
        summary: items
            .map((item) => '${item.quantity} x ${item.movieTitle}')
            .join(', '),
        total: basket.total + serviceCharge,
        date: DateTime.now().toString(),
      );

      await _cinemaDatabase.insertBooking(booking);

      if (!mounted) return;

      setState(() {
        basket.clearBasket();
        _message = 'Thank you for your order! Booking number: $bookingNumber.';
      });

      await _loadBookings();
    } catch (error) {
      debugPrint('Checkout error: $error');

      if (!mounted) return;

      setState(() {
        _message = 'Checkout error: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final basket = BasketRepository.instance;
    final List<BasketItem> items = basket.items;

    final double charge = items.isEmpty ? 0 : serviceCharge;
    final double totalDue = basket.total + charge;

    return Scaffold(
      appBar: AppBar(
        title: const Text(appTitle),
      ),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MY ORDER',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            if (items.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Your basket is empty',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 18,
                    ),
                  ),
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Item',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      'Details',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Price',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final item in items) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${item.quantity} Tickets',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: Text(
                        '${item.quantity} Standard\n'
                        '${item.movieTitle}, ${item.screeningDate}, '
                        'Southsea Cinema Room',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          '£${item.totalPrice.toStringAsFixed(2)}',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      key: ValueKey(
                        'delete-${item.movieTitle}-${item.screeningDate}',
                      ),
                      icon: Icon(
                        Icons.delete,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: cinemaBrand,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(0),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          basket.removeAllTickets(
                            item.movieTitle,
                            item.screeningDate,
                          );
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              Divider(color: Theme.of(context).colorScheme.outlineVariant),
              _buildTotalRow(
                'Service Charge',
                '£${charge.toStringAsFixed(2)}',
              ),
              const SizedBox(height: 12),
              _buildTotalRow(
                'Total Due',
                '£${totalDue.toStringAsFixed(2)}',
                bold: true,
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'UPDATE ORDER',
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: PrimaryButton(
                      label: 'BUY TICKETS',
                      onPressed: () {
                        if (!_isCheckingOut) {
                          _checkout();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
            if (_message.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                _message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            const SizedBox(height: 32),
            Divider(color: Theme.of(context).colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              'PREVIOUS BOOKINGS',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (_bookings.isEmpty)
              Text(
                'No previous bookings found.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 16,
                ),
              )
            else
              for (final booking in _bookings) ...[
                Card(
                  child: ListTile(
                    title: Text(
                      'Booking #${booking.bookingNumber}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${booking.summary}\n'
                      'Total: £${booking.total.toStringAsFixed(2)}\n'
                      'Date: ${booking.date}',
                    ),
                    isThreeLine: true,
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: bold ? 22 : 18,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: bold ? 22 : 18,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
