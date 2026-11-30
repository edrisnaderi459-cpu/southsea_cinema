import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class MovieListing extends StatefulWidget {
  final Movie movie;

  const MovieListing({super.key, required this.movie});

  @override
  State<MovieListing> createState() => _MovieListingState();
}

class _MovieListingState extends State<MovieListing> {
  int _quantity = 0;
  String _message = '';

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;

    return Scaffold(
      appBar: AppBar(
        title: const Text(appTitle),
      ),
      drawer: const NavDrawer(),
      body: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Movie title and age rating
                    Text(
                      '${movie.title} (${movie.ageRating})',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Movie poster
                    Image.asset(
                      movie.image,
                      width: 160,
                      height: 240,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                    ),

                    const SizedBox(height: 16),

                    // Cinema room
                    Text(
                      'Southsea Cinema Room',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 20,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Screening date and time
                    Text(
                      movie.screeningDate,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 20,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Movie description
                    Text(
                      movie.description,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 18,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Ticket selection
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final ticketSelector = Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Tickets (${movie.formattedPrice} each)',
                                style: TextStyle(
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            DropdownMenu<int>(
                              width: 120,
                              initialSelection: _quantity,
                              onSelected: (int? value) {
                                if (value != null) {
                                  setState(() {
                                    _quantity = value;
                                    _message = '';
                                  });
                                }
                              },
                              dropdownMenuEntries: List.generate(
                                6,
                                (index) => DropdownMenuEntry<int>(
                                  value: index,
                                  label: '$index',
                                ),
                              ),
                            ),
                          ],
                        );

                        final addButton = PrimaryButton(
                          label: 'Add to order',
                          onPressed: () {
                            if (_quantity == 0) {
                              setState(() {
                                _message = 'Please select at least one ticket';
                              });
                              return;
                            }

                            for (int i = 0; i < _quantity; i++) {
                              BasketRepository.instance.addTicket(
                                movieTitle: movie.title,
                                ticketPrice: movie.price,
                                screeningDate: movie.screeningDate,
                              );
                            }

                            setState(() {
                              _message =
                                  '$_quantity tickets added to the order';
                              _quantity = 0;
                            });
                          },
                        );

                        if (constraints.maxWidth > 600) {
                          return Row(
                            children: [
                              Expanded(child: ticketSelector),
                              const SizedBox(width: 24),
                              addButton,
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ticketSelector,
                            const SizedBox(height: 24),
                            addButton,
                          ],
                        );
                      },
                    ),

                    if (_message.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        _message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
