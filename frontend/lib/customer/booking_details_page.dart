import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/model/booking.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/styles/space_widgets.dart';
import 'package:app_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BookingDetailsPage extends StatelessWidget {
  final Booking booking;
  final String vehicleTitle;

  const BookingDetailsPage({
    super.key,
    required this.booking,
    required this.vehicleTitle,
  });

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    final local = dt.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$d.$m.${local.year} $h:$min';
  }

  Widget _infoRow(String label, String value, {bool bold = false}) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.bold) : null;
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

  //Pop-up Window, um Stornierung zu bestätigen
  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Buchung stornieren?'),
        content: Text(
          'Möchtest du diese Buchung wirklich stornieren?\n\n'
          'Fahrzeug: $vehicleTitle\n'
          'Buchung: #${booking.bookingId}\n'
          'Zeitraum: ${_formatDate(booking.pickupTime)} – ${_formatDate(booking.returnTime)}\n'
          'Gesamtpreis: ${booking.totalPrice.toStringAsFixed(2)} €',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Ja, stornieren'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<MyAppState>().cancelBooking(booking.bookingId!);
      if (!context.mounted) return;
      AppSnackbar.show(
        context,
        message: 'Buchung erfolgreich storniert.',
        type: SnackBarType.success,
      );
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      AppSnackbar.show(
        context,
        message: e.toString(),
        type: SnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    //Stornierungsbutton wird nur angezeigt, wenn Status auf Reserved ist und max. 24h vor Buchungsstart
    final canCancel =
        booking.status == 'RESERVED' &&
        booking.bookingId != null &&
        booking.pickupTime != null &&
        DateTime.now().isBefore(
          booking.pickupTime!.subtract(const Duration(hours: 24)),
        );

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
                  vehicleTitle,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                SpaceWidgets.medium,
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _infoRow('Buchung', '#${booking.bookingId ?? '-'}'),
                        _infoRow('Status', booking.status ?? '-'),
                        _infoRow('Abholung', _formatDate(booking.pickupTime)),
                        _infoRow('Rückgabe', _formatDate(booking.returnTime)),
                        _infoRow('Mietdauer', '${booking.rentalDays} Tag(e)'),
                        const Divider(height: 24),
                        _infoRow(
                          'Gesamtpreis',
                          '${booking.totalPrice.toStringAsFixed(2)} €',
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                //Wenn Status noch reserviert ist, die Buchung aber unter 24h in Zukunft liegt -> Meldung anzeigen
                if (booking.status == 'RESERVED' && !canCancel) ...[
                  SpaceWidgets.small,
                  const Text(
                    'Stornierung nur bis 24h vor Abholung möglich.',
                    textAlign: TextAlign.center,
                  ),
                ],
                SpaceWidgets.large,
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Zurück'),
                      ),
                    ),
                    if (canCancel) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _confirmCancel(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('Stornieren'),
                        ),
                      ),
                    ],
                  ],
                ),
                // Platz für zukünftige Aktionen (z. B. Schaden melden, Rechnung)
              ],
            ),
          ),
        ),
      ),
    );
  }
}
