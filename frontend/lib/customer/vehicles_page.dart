import 'dart:async';

import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VehiclesPage extends StatefulWidget {
  const VehiclesPage({super.key});

  @override
  State<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends State<VehiclesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<MyAppState>().loadEquipments());
      unawaited(context.read<MyAppState>().loadVehicles());
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();

    return AppScaffold(
      body: Column(
        children: [
          //ExpansionTile ist perfekt zum späteren hinzufügen von Preis, Standort etc.
          ExpansionTile(
            leading: const Icon(Icons.filter_list),
            title: const Text('Filter'),
            subtitle: Text(
              appState.selectedEquipmentIds.isEmpty
                  ? 'Keine Filter aktiv'
                  : '${appState.selectedEquipmentIds.length} ausgewählt',
            ),
            childrenPadding: const EdgeInsets.all(12.0),
            children: [
              if (appState.equipments.isEmpty)
                const Text('Keine Equipments geladen')
              else
                Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: appState.equipments.map((eq) {
                    final isSelected = appState.selectedEquipmentIds.contains(
                      eq.equipmentId,
                    );
                    return FilterChip(
                      label: Text(eq.name),
                      selected: isSelected,
                      onSelected: (_) =>
                          appState.toggleEquipmentFilter(eq.equipmentId),
                    );
                  }).toList(),
                ),
              // Platz für zukünftige Filter (z. B. Preis, Standort)
            ],
          ),
          //Expanded checkt, wie viel Platz es noch hat, wenn das ExpansionTile auf- bzw. zugeklappt ist
          Expanded(
            child: ListView.builder(
              itemCount: appState.vehicles.length,
              itemBuilder: (context, index) {
                final vehicle = appState.vehicles[index];
                final imageUrl = vehicle.imageUrl;

                return ListTile(
                  title: Text('${vehicle.brand} ${vehicle.model}'),
                  subtitle: Text(vehicle.licensePlate),
                  trailing: (imageUrl == null)
                      ? const Icon(Icons.image)
                      : Image.network(imageUrl),
                  minTileHeight: 100,
                  onTap: () => Navigator.pushNamed(
                    context,
                    Routes.vehicleDetails,
                    arguments: vehicle.vin,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
