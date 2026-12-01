import 'package:app_frontend/customer/home_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/routes.dart';

import 'package:app_frontend/authentication/login_page.dart';
import 'package:app_frontend/authentication/registration_page.dart';

import 'package:app_frontend/customer/vehicles_page.dart';
import 'package:app_frontend/customer/bookings_page.dart';
import 'package:app_frontend/customer/settings_page.dart';
import 'package:app_frontend/customer/vehicle_details.dart';

import 'package:app_frontend/styles/app_themes.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: AppContent(),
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
        Routes.register: (context) => RegistrationPage(),
        Routes.login: (context) => LoginPage(),
        Routes.vehicles: (context) => VehiclesPage(),
        VehicleDetails.routeName: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is! String || args.isEmpty) {
            return VehiclesPage();
          }

          return VehicleDetails(vin: args);
        },
        Routes.bookings: (context) => BookingsPage(),
        Routes.settings: (context) => SettingsPage(),
      },
      // state-based navigation --> eingeloggt oder nicht?
      home: appState.isLoggedIn ? HomePage() : LoginPage(),
    );
  }
}
