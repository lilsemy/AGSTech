import 'dart:async';

import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Bell in the top bar with the number of unread notifications.
/// Only shown to logged-in customers. Fetches the count each time a page
/// with the bell opens, so new reminders show up when the user navigates.
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final appState = context.read<MyAppState>();
      if (!appState.isLoggedIn || appState.isEmployee) return;
      await appState.refreshUnreadNotificationCount();
      // 401 -> the app state logged out -> show the login screen
      if (mounted && !appState.isLoggedIn) {
        unawaited(
          Navigator.of(context)
              .pushNamedAndRemoveUntil(Routes.login, (_) => false),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();
    if (!appState.isLoggedIn || appState.isEmployee) {
      return const SizedBox.shrink();
    }

    final count = appState.unreadNotificationCount;
    final onNotificationsPage =
        ModalRoute.of(context)?.settings.name == Routes.notifications;

    return IconButton(
      tooltip: 'Benachrichtigungen',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: Icon(count > 0 ? Icons.notifications : Icons.notifications_none),
      ),
      onPressed: onNotificationsPage
          ? null
          : () => Navigator.pushReplacementNamed(context, Routes.notifications),
    );
  }
}
