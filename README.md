# Barber Booking Mobile App

Customer-facing mobile application for a white-label barber booking platform.

This repository is one part of a larger product suite:
- `mobile-app` - customer mobile experience
- `admin-web` - salon/admin dashboard
- `backend` - NestJS booking API

## Project Summary

This app is built for barber salon customers.

It allows a customer to:
- log in with a phone-based MVP flow
- browse barbers in a specific salon
- choose a service for a selected barber
- see available time slots by date
- book an appointment
- view future bookings
- cancel bookings within product rules
- view salon contact information

The app follows a white-label model where one mobile app instance represents one salon brand.

## Core Features

- MVP customer login without real OTP
- White-label single-salon flow
- Barber list screen
- Barber detail screen
- Service selection before availability
- Availability by day with next/previous day navigation
- Booking confirmation flow
- `My bookings` screen with future bookings only
- `REQUIRES_RESCHEDULE` messaging
- Contact screen
- Branded visual theme with custom palette and typography

## UX Highlights

- Branded hero sections and stronger salon identity
- Booking confirmation bottom sheet
- Improved booking cards and status presentation
- Clear reschedule messaging when a barber becomes unavailable
- Visual placeholders for barber photos and salon branding

## Tech Stack

- Flutter
- Dart
- Material 3
- `google_fonts`
- local session storage
- custom REST API client

## App Flow

Core customer flow:

1. Login
2. Browse barbers
3. Open barber detail
4. Choose service
5. Select date and free slot
6. Confirm booking
7. Review future bookings

## Local Development

### Requirements

- Flutter SDK
- Android Studio or device tooling
- running backend API

### Install Dependencies

```bash
flutter pub get
```

### Run

```bash
flutter run
```

### Analyze and Test

```bash
flutter analyze
flutter test
```

## Backend Configuration

The app uses a centralized backend URL in:

`lib/src/core/app_config.dart`

For local development, point it to your local API.
For demo or production builds, point it to your deployed backend URL.

Current demo infrastructure used with the mobile app:
- mobile app connects to backend API deployed on `Render`
- backend persists data in PostgreSQL hosted on `Supabase`
- the same API is shared with the `admin-web` app deployed on `Vercel`

## Android Device Testing

For physical device testing:

```bash
adb devices
flutter run
```

If using a local backend during USB debugging, `adb reverse` can be used as needed.

## Release Build

Example:

```bash
flutter build apk --release
```

## Screenshots

Current mobile app preview:

![Home](./docs/screenshots/home.jpg)
![Barber detail](./docs/screenshots/barber.jpg)
![My bookings](./docs/screenshots/bookings.jpg)
![Contact](./docs/screenshots/contact.jpg)

## What This Project Demonstrates

This repository is good portfolio/CV material for:
- mobile product design and implementation
- Flutter app architecture for MVP products
- booking and availability UX
- white-label product thinking
- mobile integration with a custom backend API

## Related Repositories

This mobile app is intended to be presented together with:
- the backend API repository
- the salon admin dashboard repository
