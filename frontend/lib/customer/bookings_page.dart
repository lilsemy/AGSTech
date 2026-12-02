import 'package:app_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(body: Center(child: Text('Noch keine Buchungen')));
  }
}
