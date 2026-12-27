import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/model/booking.dart';
import 'package:app_frontend/model/vehicle.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/styles/space_widgets.dart';
import 'package:app_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BookingSummaryPage extends StatefulWidget {
  final Vehicle vehicle;
  final Booking preview;

  const BookingSummaryPage({
    super.key,
    required this.vehicle,
    required this.preview,
  });

  @override
  State<BookingSummaryPage> createState() => _BookingSummaryPageState();
}

class _BookingSummaryPageState extends State<BookingSummaryPage> {
  //Bool um zu checken, ob aktuell noch auf Antwort aus dem Backend gewartet wird.
  bool _isSubmitting = false;

  Future<void> _confirmBooking() async {
    setState(() => _isSubmitting = true);
    try {
      await context.read<MyAppState>().confirmBooking(
        widget.vehicle,
        widget.preview,
      );
      //Wenn Seite in der Zwischenzeit nicht geschlossen wurde weitermachen
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: 'Buchung erfolgreich bestätigt!',
        type: SnackBarType.success,
      );
      //Auf Bookings Seite weiterleiten und verhindern, dass man zurückgehen kann
      Navigator.of(context).pushNamedAndRemoveUntil(
        Routes.bookings,
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: e.toString(),
        type: SnackBarType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }


  //Formatieren der Zeitangaben
  String _formatDateTime(DateTime? dt) {
    if (dt == null) return '-';
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day.$month.$year $hour:$minute';
  }

  Widget _priceRow(String label, String value, {bool bold = false}) {
    final style = bold
        ? Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          )
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;
    final preview = widget.preview;

    return AppScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Buchungsübersicht',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                SpaceWidgets.medium,
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vehicle.brand} ${vehicle.model}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        SpaceWidgets.small,
                        Text('Kennzeichen: ${vehicle.licensePlate}'),
                        SpaceWidgets.medium,
                        _priceRow(
                          'Abholung',
                          _formatDateTime(preview.pickupTime),
                        ),
                        _priceRow(
                          'Rückgabe',
                          _formatDateTime(preview.returnTime),
                        ),
                      ],
                    ),
                  ),
                ),
                SpaceWidgets.medium,
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preisübersicht',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        SpaceWidgets.small,
                        _priceRow(
                          'Tagespreis',
                          '${preview.dailyPrice.toStringAsFixed(2)} €',
                        ),
                        _priceRow(
                          'Mietdauer',
                          '${preview.rentalDays} Tag(e)',
                        ),
                        _priceRow(
                          'Basispreis',
                          '${preview.basePrice.toStringAsFixed(2)} €',
                        ),
                        if (preview.discountAmount > 0)
                          _priceRow(
                            'Rabatt',
                            '-${preview.discountAmount.toStringAsFixed(2)} €',
                          ),
                        const Divider(height: 24),
                        _priceRow(
                          'Gesamtpreis',
                          '${preview.totalPrice.toStringAsFixed(2)} €',
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                SpaceWidgets.large,
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Zurück'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : _confirmBooking,
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Verbindlich buchen'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
