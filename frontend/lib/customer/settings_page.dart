import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _logout(BuildContext context) {
    context.read<MyAppState>().logout();
    AppSnackbar.show(context, message: 'Abgemeldet', type: SnackBarType.info);
    Navigator.of(context)
        .pushNamedAndRemoveUntil(Routes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: ElevatedButton.icon(
          onPressed: () {
            _logout(context);
          },
          icon: const Icon(Icons.logout),
          label: const Text('Abmelden'),
        ),
      ),
    );
  }
}
