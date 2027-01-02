import 'dart:async';

import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/model/app_notification.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/utils/date_formatter.dart';
import 'package:app_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// List of the customer's notifications, newest first.
/// Tap = mark as read. Pull down (or the button) = reload.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _isOpeningBooking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_reload());
    });
  }

  Future<void> _reload() async {
    await context.read<MyAppState>().loadNotifications();
    _goToLoginIfLoggedOut();
  }

  /// After a 401 the app state has logged out -> show the login screen.
  void _goToLoginIfLoggedOut() {
    if (!mounted || context.read<MyAppState>().isLoggedIn) return;
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (_) => false);
  }

  /// Tap: mark as read, then open the booking if the notification has one.
  Future<void> _onTap(AppNotification notification) async {
    if (_isOpeningBooking) return;
    final appState = context.read<MyAppState>();

    try {
      await appState.markNotificationAsRead(notification);
    } catch (e) {
      // not being marked as read must not block opening the booking
      if (mounted) {
        AppSnackbar.show(
          context,
          message: e.toString(),
          type: SnackBarType.error,
        );
      }
    }
    _goToLoginIfLoggedOut();

    final bookingId = notification.bookingId;
    if (bookingId == null || !mounted || !appState.isLoggedIn) return;

    setState(() => _isOpeningBooking = true);
    try {
      final found = await appState.findBookingWithTitle(bookingId);
      if (!mounted) return;
      if (found == null) {
        AppSnackbar.show(
          context,
          message: 'Buchung #$bookingId wurde nicht gefunden.',
          type: SnackBarType.warning,
        );
        return;
      }
      await Navigator.pushNamed(
        context,
        Routes.bookingDetails,
        arguments: found,
      );
      // back from the details: a cancellation there creates a new notification
      if (mounted) unawaited(_reload());
    } finally {
      if (mounted) setState(() => _isOpeningBooking = false);
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await context.read<MyAppState>().markAllNotificationsAsRead();
      _goToLoginIfLoggedOut();
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: e.toString(),
        type: SnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();
    final notifications = appState.notifications;

    final Widget content;
    if (appState.isLoadingNotifications && notifications.isEmpty) {
      content = const Center(child: CircularProgressIndicator());
    } else if (appState.notificationsError != null && notifications.isEmpty) {
      content = _Message(
        text: appState.notificationsError!,
        action: TextButton(
          onPressed: _reload,
          child: const Text('Erneut versuchen'),
        ),
      );
    } else if (notifications.isEmpty) {
      content = const _Message(text: 'Keine Benachrichtigungen');
    } else {
      content = RefreshIndicator(
        onRefresh: _reload,
        child: ListView.separated(
          itemCount: notifications.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) => _NotificationTile(
            notification: notifications[index],
            onTap: () => _onTap(notifications[index]),
          ),
        ),
      );
    }

    return AppScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Benachrichtigungen',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Aktualisieren',
                  icon: const Icon(Icons.refresh),
                  onPressed: appState.isLoadingNotifications ? null : _reload,
                ),
                TextButton.icon(
                  icon: const Icon(Icons.done_all),
                  label: const Text('Alle als gelesen markieren'),
                  onPressed: appState.unreadNotificationCount > 0
                      ? _markAllAsRead
                      : null,
                ),
              ],
            ),
          ),
          if (_isOpeningBooking) const LinearProgressIndicator(),
          Expanded(child: content),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  IconData get _icon => switch (notification.eventType) {
    'BOOKING_CONFIRMED' => Icons.check_circle_outline,
    'BOOKING_CANCELLED_BY_CUSTOMER' ||
    'BOOKING_CANCELLED_BY_EMPLOYEE' => Icons.cancel_outlined,
    'PICKUP_REMINDER' => Icons.alarm,
    _ => Icons.notifications_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final unread = !notification.isRead;

    return ListTile(
      tileColor: unread ? colors.primary.withValues(alpha: 0.06) : null,
      leading: Icon(_icon, color: unread ? colors.primary : null),
      title: Text(
        notification.title,
        style: TextStyle(fontWeight: unread ? FontWeight.bold : null),
      ),
      subtitle: Text(
        '${notification.message}\n${formatDateTime(notification.sentAt)}',
      ),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (unread) Icon(Icons.circle, size: 10, color: colors.primary),
          if (notification.bookingId != null) const Icon(Icons.chevron_right),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final Widget? action;

  const _Message({required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [Text(text), ?action],
      ),
    );
  }
}
