import 'dart:async';

import 'package:app_frontend/app_state.dart';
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
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<MyAppState>().loadVehicleByVin(widget.vin));
    });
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
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text('${vehicle.brand} ${vehicle.model}'),
              vehicle.imageUrl == null
                  ? const Icon(Icons.image)
                  : Image.network(vehicle.imageUrl!),
              Text('VIN: ${vehicle.vin}'),
              Text('License plate: ${vehicle.licensePlate}'),
              Text('Mileage: ${vehicle.mileage}'),
              Text('Brand: ${vehicle.brand}'),
              Text('Vehicle Class: ${vehicle.vehicleClass}'),
              Text('Fuel type: ${vehicle.fuelType}'),
              Text('Seats: ${vehicle.seats}'),
              Text('Trunk capacity: ${vehicle.trunkCapacity}'),
              Text('URL: ${vehicle.imageUrl}'),
              Text('Status: ${vehicle.status}'),
              Text('Daily price: ${vehicle.dailyPrice}'),
              Text('Color: ${vehicle.color}'),
              Text('Power: ${vehicle.power}'),
              Text('Transmission: ${vehicle.transmission}'),
              Text('Drive type: ${vehicle.driveType}'),
              Text('Inspection expiry date: ${vehicle.inspectionExpiryDate}'),
              Text('Location: ${vehicle.locationId}'),
            ],
          ),
        ),
      ),
    );
  }
}
