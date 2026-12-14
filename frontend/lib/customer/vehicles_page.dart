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
    final maxLimit = appState.maxVehiclePrice;
    final sliderValue = (appState.maxPrice ?? maxLimit).clamp(0.0, maxLimit);
    final hasActiveFilters =
        appState.selectedEquipmentIds.isNotEmpty ||
        appState.maxPrice != null ||
        appState.pickupTime != null ||
        appState.returnTime != null ||
        appState.selectedTransmissions.isNotEmpty ||
        appState.selectedFuelTypes.isNotEmpty ||
        appState.selectedVehicleClasses.isNotEmpty;
    return AppScaffold(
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
                      if (appState.pickupTime != null &&
                          appState.returnTime != null)
                        '${_formatDateTime(appState.pickupTime!)} – ${_formatDateTime(appState.returnTime!)}',
                      if (appState.selectedEquipmentIds.isNotEmpty)
                        '${appState.selectedEquipmentIds.length} Equipments ausgewählt',
                      if (appState.selectedTransmissions.isNotEmpty)
                        appState.selectedTransmissions.join(', '),
                      if (appState.selectedFuelTypes.isNotEmpty)
                        appState.selectedFuelTypes.join(', '),
                      if (appState.selectedVehicleClasses.isNotEmpty)
                        appState.selectedVehicleClasses.join(', '),
                      if (appState.maxPrice != null)
                        'bis ${appState.maxPrice!.round()} €/Tag',
                    ].join(' • '),
            ),
            childrenPadding: const EdgeInsets.all(12.0),
            children: [
              //Beschränken der maximalen Höhe der Filter, damit es auf kleinen Screens nicht zu voll wird (wird dann Scrollbar)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickDateTime(isReturn: false),
                              icon: const Icon(Icons.calendar_today, size: 16),
                              label: Text(
                                appState.pickupTime == null
                                    ? 'Abholung'
                                    : _formatDateTime(appState.pickupTime!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickDateTime(isReturn: true),
                              icon: const Icon(Icons.event, size: 16),
                              label: Text(
                                appState.returnTime == null
                                    ? 'Rückgabe'
                                    : _formatDateTime(appState.returnTime!),
                              ),
                            ),
                          ),
                        ],
                      ),
                      ..._buildFilterChips(
                        title: 'Ausstattung',
                        options: appState.equipments,
                        labelOf: (eq) => eq.name,
                        isSelected: (eq) =>
                            appState.selectedEquipmentIds.contains(
                          eq.equipmentId,
                        ),
                        onToggle: (eq) =>
                            appState.toggleEquipmentFilter(eq.equipmentId),
                        emptyText: 'Keine Equipments geladen',
                      ),
                      ..._buildFilterChips(
                        title: 'Getriebe',
                        options: appState.availableTransmissions,
                        labelOf: (option) => option,
                        isSelected: appState.selectedTransmissions.contains,
                        onToggle: appState.toggleTransmissionFilter,
                      ),
                      ..._buildFilterChips(
                        title: 'Kraftstoffart',
                        options: appState.availableFuelTypes,
                        labelOf: (option) => option,
                        isSelected: appState.selectedFuelTypes.contains,
                        onToggle: appState.toggleFuelTypeFilter,
                      ),
                      ..._buildFilterChips(
                        title: 'Fahrzeugklasse',
                        options: appState.availableVehicleClasses,
                        labelOf: (option) => option,
                        isSelected: appState.selectedVehicleClasses.contains,
                        onToggle: appState.toggleVehicleClassFilter,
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

  ///Erstellt die anwählbaren Filter Chips
  ///Nimmt generischen Type entgegen, da wir einerseits eine Liste mit Equipment Objekten übergeben und eine mit Strings (z.B. bei Getriebe)
  List<Widget> _buildFilterChips<T>({
    required String title,
    required List<T> options,
    required String Function(T) labelOf,
    required bool Function(T) isSelected,
    required ValueChanged<T> onToggle,
    String? emptyText,
  }) {
    if (options.isEmpty && emptyText == null) return const [];
    return [
      const SizedBox(height: 12),
      Text(title),
      const SizedBox(height: 4),
      if (options.isEmpty)
        Text(emptyText!)
      else
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: options
              .map(
                (option) => FilterChip(
                  label: Text(labelOf(option)),
                  selected: isSelected(option),
                  onSelected: (_) => onToggle(option),
                ),
              )
              .toList(),
        ),
    ];
  }

  //Function to generate the Dates to choose from
  Future<void> _pickDateTime({required bool isReturn}) async {
    final appState = context.read<MyAppState>();
    final now = DateTime.now();
    //Erst schauen, ob aktuell Rückgabe ausgewählt ist -> isReturn == true und entsprechend mögliches Datum als verfügbar zeigen
    final initialDate = isReturn
        ? (appState.returnTime ??
            appState.pickupTime?.add(const Duration(days: 1)) ??
            now.add(const Duration(days: 1)))
        : (appState.pickupTime ?? now);
    final firstDate = isReturn ? (appState.pickupTime ?? now) : now;

    //User kann bis ein Jahr in Zukunft Datum anwählen
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(firstDate) ? firstDate : initialDate,
      firstDate: DateTime(firstDate.year, firstDate.month, firstDate.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    //Halbe Stunde Zeiten generieren, aus denen ausgewählt werden kann
    final slots = List.generate(48, (i) {
      return TimeOfDay(hour: i ~/ 2, minute: (i % 2) * 30);
    });

    //Pop-Up Fenster bauen, welches die Uhrzeiten anzeigt
    final time = await showDialog<TimeOfDay>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(isReturn ? 'Rückgabe-Uhrzeit' : 'Abhol-Uhrzeit'),
        children: [
          SizedBox(
            width: 240,
            height: 300,
            child: ListView.builder(
              itemCount: slots.length,
              itemBuilder: (_, index) {
                final slot = slots[index];
                final label =
                    '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}';
                return SimpleDialogOption(
                  onPressed: () => Navigator.pop(dialogContext, slot),
                  child: Text(label),
                );
              },
            ),
          ),
        ],
      ),
    );
    if (time == null || !mounted) return;

    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    //Checken, ob gerade Rückgabe ausgewählt ist, die ausgewählte PickupTime nicht null ist und Rückgabe nach Abholung ist
    if (isReturn &&
        appState.pickupTime != null &&
        !picked.isAfter(appState.pickupTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rückgabe muss nach der Abholung liegen.'),
        ),
      );
      return;
    }

    if (isReturn) {
      appState.setReturnTime(picked);
    } else {
      appState.setPickupTime(picked);
    }
  }

  //Hilfsfunktion, um Datumsausgabe schicker zu machen (DateTime wird auf String gewandelt und solange mit 0en aufgefüllt, bis es 2Zeichen sind)
  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day.$month. $hour:$minute';
  }
}
