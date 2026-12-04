import 'dart:async';

import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/styles/space_widgets.dart';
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
    final maxLimit = appState.maxVehiclePrice;
    final sliderValue = (appState.maxPrice ?? maxLimit).clamp(0.0, maxLimit);
    final hasActiveFilters =
        appState.selectedEquipmentIds.isNotEmpty || appState.maxPrice != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Fahrzeuge',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
      ),
      body: Column(
        children: [
          //ExpansionTile ist perfekt zum späteren hinzufügen von Preis, Standort etc.
          ExpansionTile(
            leading: const Icon(Icons.filter_list),
            title: const Text('Filter'),
            subtitle: Text(
              !hasActiveFilters
                  ? 'Keine Filter aktiv'
                  : [
                      if (appState.selectedEquipmentIds.isNotEmpty)
                        '${appState.selectedEquipmentIds.length} ausgewählt',
                      if (appState.maxPrice != null)
                        'bis ${appState.maxPrice!.round()} €/Tag',
                    ].join(' • '),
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
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Max. Tagespreis'),
                  Text(
                    appState.maxPrice == null
                        ? 'Alle (bis ${maxLimit.round()} €)'
                        : 'bis ${appState.maxPrice!.round()} €/Tag',
                  ),
                ],
              ),
              Slider(
                min: 0,
                max: maxLimit,
                value: sliderValue,
                divisions: (maxLimit / 5).round().clamp(1, 100),
                label: '${sliderValue.round()} €',
                onChanged: (value) => appState.setMaxPrice(value),
              ),
              if (hasActiveFilters)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: appState.resetFilters,
                    child: const Text('Filter zurücksetzen'),
                  ),
                ),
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
                  subtitle: Text('${vehicle.licensePlate} • ${vehicle.dailyPrice.toStringAsFixed(2)} €/Tag'),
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
