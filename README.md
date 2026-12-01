# Southsea Cinema

A Flutter app for browsing cinema listings, booking tickets and managing
customer settings.

## Features

- Browse movies, view screening details and choose tickets.

![a pic of my menu](images/step2_clone_repository.png)

![browse movies](browse_movies.png)



- Add tickets to an in-memory basket and check out.
- Save bookings in a local SQLite database and view previous bookings.
- Save customer details, email preferences and the selected theme on the
  device.

## Platform

The app uses `sqflite` to store bookings and must run on a platform supported
by that package, such as Android, iOS or macOS. A web-compatible database has
not been configured, so Flutter Web is not supported.

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) with a supported
  platform toolchain.
- Git.
- An Android or iOS emulator/device, or a Mac for macOS.

### Clone

Fork the [Southsea Cinema repository][repository], then clone your fork:

```bash
git clone https://github.com/edrisnaderi459-cpu/southsea_cinema.git
cd southsea_cinema
```

Replace `YOUR-USERNAME` with your GitHub username.

### Install dependencies

From the project directory, run:

```bash
flutter pub get
```

### Run

Start a supported device or simulator, then run:

```bash
flutter run
```

## Tests

Run the unit and widget tests with:

```bash
flutter test
```

The database tests use in-memory SQLite and do not require a device or
emulator.

## Project structure

- `lib/views/` contains the home, movie listing, basket and settings screens.
- `lib/models/` contains the movie, basket, booking and settings data classes.
- `lib/repositories/` loads movies and manages the basket and user settings.
- `lib/database/` contains the SQLite database for saved bookings.
- `lib/widgets/` contains reusable movie cards, buttons and navigation.
- `assets/data/` and `assets/images/` contain the bundled movie data and
  posters.
- `test/` contains the project tests.

[repository]: https://github.com/manighahrmani/southsea_cinema
