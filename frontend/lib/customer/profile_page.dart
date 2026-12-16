import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/model/current_user.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/styles/app_snackbar.dart';
import 'package:app_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _logout(BuildContext context) {
    context.read<MyAppState>().logout();
    AppSnackbar.show(context, message: 'Abgemeldet', type: SnackBarType.info);
    Navigator.of(context)
        .pushNamedAndRemoveUntil(Routes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();
    final CurrentUser? user = appState.currentUser;

    final errorMessage = 'Profil konnte nicht geladen werden';

    final theme = Theme.of(context);

    return AppScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Profil',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          Table(
            columnWidths: const {
              0: IntrinsicColumnWidth(),
              1: IntrinsicColumnWidth(),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              _buildTableRow(
                context,
                'Vorname',
                user != null ? user.firstName : errorMessage,
              ),
              _buildTableRow(
                context,
                'Nachname',
                user != null ? user.lastName : errorMessage,
              ),
              _buildTableRow(
                context,
                'Account',
                user != null ? user.accountType : errorMessage,
              ),
              _buildTableRow(
                context,
                'E-Mail',
                user != null ? user.email : errorMessage,
              ),
            ],
          ),

          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                _logout(context);
              },
              icon: const Icon(Icons.logout),
              label: const Text('Abmelden'),
            ),
          ),
        ],
      ),
    );
  }
}

TableRow _buildTableRow(BuildContext context, String label, String value) {
  return TableRow(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Text(value),
      ),
    ],
  );
}
