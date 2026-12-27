import 'dart:async';

import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/customer/booking_summary_page.dart';
import 'package:app_frontend/model/vehicle.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/styles/space_widgets.dart';
import 'package:app_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VehicleDetails extends StatefulWidget {
  final String vin;

  const VehicleDetails({super.key, required this.vin});

  @override
  State<VehicleDetails> createState() => _VehicleDetailsState();
}

class _VehicleDetailsState extends State<VehicleDetails> {
  bool _isLoadingPreview = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<MyAppState>().loadVehicleByVin(widget.vin));
    });
  }

  Widget _titleBar(BuildContext context, dynamic vehicle) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '${vehicle.brand} ${vehicle.model}',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          SpaceWidgets.large,
          vehicle.imageUrl == null
              ? const Icon(Icons.image)
              : Image.network(vehicle.imageUrl!, height: 300),
        ],
      ),
    );
  }

  Widget _highLevelSpecs(BuildContext context, dynamic vehicle) {
    final specs = <({IconData icon, String value})>[
      (icon: Icons.person, value: '${vehicle.seats}'),
      (icon: Icons.luggage, value: '${vehicle.trunkCapacity}'),
      (icon: Icons.settings, value: '${vehicle.transmission}'),
      (icon: Icons.two_wheeler, value: '${vehicle.driveType}'),
      (icon: Icons.speed, value: '${vehicle.power}'),
      (icon: Icons.local_gas_station, value: '${vehicle.fuelType}'),
    ];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            'Fahrzeugdaten auf einen Blick',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SpaceWidgets.medium,
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 120,
              mainAxisExtent: 64,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: specs.length,
            itemBuilder: (BuildContext context, int index) {
              final spec = specs[index];
              return Card(
                color: Theme.of(context).primaryColor,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(5),
                  leading: Icon(spec.icon),
                  title: Text(
                    spec.value.toLowerCase(),
                    style: const TextStyle(fontSize: 12),
                  ),
                  iconColor: Theme.of(context).scaffoldBackgroundColor,
                  textColor: Theme.of(context).scaffoldBackgroundColor,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _furtherEquipment(BuildContext context, dynamic vehicle) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            'Weitere Ausstattungsmerkmale',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text('Fahrzeugklasse: ${vehicle.vehicleClass}'),
        ],
      ),
    );
  }

  Widget _bookingBox(BuildContext context, dynamic vehicle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              '${vehicle.brand} ${vehicle.model} buchen',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SpaceWidgets.medium,
            Text(vehicle.status.toString().toLowerCase()),
            SpaceWidgets.medium,
            Text('Basispreis pro Tag: €${vehicle.dailyPrice}'),
            SpaceWidgets.medium,
            FilledButton(
              onPressed: _isLoadingPreview
                  ? null
                  : () {
                      unawaited(bookVehicle(context, vehicle));
                    },
              child: _isLoadingPreview
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Buchen'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTwoColumnLayout(BuildContext context, dynamic vehicle) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _titleBar(context, vehicle),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _highLevelSpecs(context, vehicle),
                      _furtherEquipment(context, vehicle),
                    ],
                  ),
                ),
                Expanded(child: _bookingBox(context, vehicle)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleColumnLayout(BuildContext context, dynamic vehicle) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _titleBar(context, vehicle),
          _highLevelSpecs(context, vehicle),
          _furtherEquipment(context, vehicle),
          _bookingBox(context, vehicle),
        ],
      ),
    );
  }

  Future<void> bookVehicle(BuildContext context, Vehicle vehicle) async {
    final appState = context.read<MyAppState>();

    if (appState.pickupTime == null || appState.returnTime == null) {
      AppSnackbar.show(
        context,
        message:
            'Bitte wähle zuerst Abhol- und Rückgabezeit in der Fahrzeugsuche.',
        type: SnackBarType.info,
      );
      return;
    }

    setState(() => _isLoadingPreview = true);
    try {
      final preview = await appState.previewBooking(vehicle);
      if (!context.mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => BookingSummaryPage(
            vehicle: vehicle,
            preview: preview,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      AppSnackbar.show(
        context,
        message: e.toString(),
        type: SnackBarType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingPreview = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();
    final vehicle = appState.selectedVehicle;
    if (vehicle == null) {
      return const AppScaffold(
        body: Center(child: Column(children: [CircularProgressIndicator()])),
      );
    }

    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return _buildTwoColumnLayout(context, vehicle);
          } else {
            return _buildSingleColumnLayout(context, vehicle);
          }
        },
      ),
    );
  }
}
