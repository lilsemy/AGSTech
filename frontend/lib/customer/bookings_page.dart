import 'dart:async';

import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/utils/date_formatter.dart';
import 'package:app_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<MyAppState>().loadBookings());
      if (context.read<MyAppState>().vehicles.isEmpty) {
        unawaited(context.read<MyAppState>().loadVehicles());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();

    if (appState.isLoadingBookings) {
      return const AppScaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (appState.bookings.isEmpty) {
      return const AppScaffold(
        body: Center(child: Text('Noch keine Buchungen')),
      );
    }

    return AppScaffold(
      body: ListView.builder(
        itemCount: appState.bookings.length,
        itemBuilder: (context, index) {
          final booking = appState.bookings[index];
          final vehicle = appState.vehicles
              .where((v) => v.vin == booking.vin)
              .firstOrNull;
          final title = vehicle != null
              ? '${vehicle.brand} ${vehicle.model}'
              : booking.vin;
          final statusColor = switch (booking.status) {
            'ACTIVE' => Colors.green.withValues(alpha: 0.25),
            'RESERVED' => Colors.amber.withValues(alpha: 0.25),
            'CANCELLED' => Colors.red.withValues(alpha: 0.25),
            _ => null,
          };

          return ListTile(
            title: Text(title),
            subtitle: Text(
              '${formatDateTime(booking.pickupTime, includeYear: false)} – '
              '${formatDateTime(booking.returnTime, includeYear: false)} • '
              '${booking.totalPrice.toStringAsFixed(2)} €',
            ),
            trailing: Chip(
              label: Text(booking.status ?? '-'),
              backgroundColor: statusColor,
            ),
            minTileHeight: 80,
            onTap: () => Navigator.pushNamed(
              context,
              Routes.bookingDetails,
              arguments: (booking: booking, vehicleTitle: title),
            ),
          );
        },
      ),
    );
  }
}
