import 'dart:async';

import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/authentication/login_page.dart';
import 'package:app_frontend/authentication/registration_page.dart';
import 'package:app_frontend/customer/booking_details_page.dart';
import 'package:app_frontend/customer/booking_summary_page.dart';
import 'package:app_frontend/customer/bookings_page.dart';
import 'package:app_frontend/customer/home_page.dart';
import 'package:app_frontend/customer/notifications_page.dart';
import 'package:app_frontend/customer/profile_page.dart';
import 'package:app_frontend/customer/vehicle_details.dart';
import 'package:app_frontend/customer/vehicles_page.dart';
import 'package:app_frontend/model/booking.dart';
import 'package:app_frontend/model/vehicle.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/styles/app_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';

void main() {
  debugPaintSizeEnabled = false;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final appState = MyAppState();
        // check a stored token right when the app starts (runs in background)
        unawaited(appState.tryRestoreSession());
        return appState;
      },
      child: const AppContent(),
    );
  }
}

class AppContent extends StatelessWidget {
  const AppContent({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();

    return MaterialApp(
      title: 'Nibelungen-Rent',
      theme: !appState.isLoggedIn
          ? AppTheme.general
          : (appState.isEmployee ? AppTheme.employee : AppTheme.customer),
      routes: {
        // named navigation --> Navigator.pushNamed
        Routes.register: (context) => const RegistrationPage(),
        Routes.login: (context) => const LoginPage(),
        Routes.vehicles: (context) => const VehiclesPage(),
        Routes.vehicleDetails: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is! String || args.isEmpty) {
            return const VehiclesPage();
          }

          return VehicleDetails(vin: args);
        },
        Routes.bookings: (context) => const BookingsPage(),
        Routes.bookingDetails: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is! ({Booking booking, String vehicleTitle})) {
            return const BookingsPage();
          }

          return BookingDetailsPage(
            booking: args.booking,
            vehicleTitle: args.vehicleTitle,
          );
        },
        Routes.bookingSummary: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is! ({Vehicle vehicle, Booking preview})) {
            return const VehiclesPage();
          }

          return BookingSummaryPage(
            vehicle: args.vehicle,
            preview: args.preview,
          );
        },
        Routes.profile: (context) => const ProfilePage(),
        Routes.notifications: (context) => const NotificationsPage(),
      },
      // state-based navigation --> Token wird noch geprüft? eingeloggt oder nicht?
      home: appState.isCheckingSession
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : (appState.isLoggedIn ? const HomePage() : const LoginPage()),
    );
  }
}
