import 'package:app_frontend/app_state.dart';
import 'package:app_frontend/routes.dart';
import 'package:app_frontend/widgets/notification_bell.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;

  const AppScaffold({super.key, required this.body});

  static const double _breakpoint = 800;

  void _goTo(BuildContext context, String route) {
    // ist schon auf dieser Seite? dann mach nichts
    if (ModalRoute.of(context)?.settings.name == route) return;
    Navigator.pushReplacementNamed(context, route);
  }

  void _logout(BuildContext context) {
    context.read<MyAppState>().logout();
    Navigator.of(context)
        .pushNamedAndRemoveUntil(Routes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width >= _breakpoint;
    final currentRoute = ModalRoute.of(context)?.settings.name;

    final logo = InkWell(
      child: Image.asset('assets/images/logo_darker.png', height: 80),
      onTap: () => _goTo(context, Routes.home),
    );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: !isWideScreen,
        toolbarHeight: 120,
        title: isWideScreen
            ? Row(
                children: [
                  logo,
                  if (isWideScreen)
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 50,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.car_rental),
                            label: const Text('Fahrzeuge'),
                            style: TextButton.styleFrom(
                              textStyle: Theme.of(context).textTheme.titleLarge,
                              foregroundColor: currentRoute == Routes.vehicles
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.onSurface,
                              backgroundColor: currentRoute == Routes.vehicles
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : Theme.of(context).colorScheme.surface,
                            ),
                            onPressed: () => _goTo(context, Routes.vehicles),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.car_rental),
                            label: const Text('Buchungen'),
                            style: TextButton.styleFrom(
                              textStyle: Theme.of(context).textTheme.titleLarge,
                              foregroundColor: currentRoute == Routes.bookings
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.onSurface,
                              backgroundColor: currentRoute == Routes.bookings
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : Theme.of(context).colorScheme.surface,
                            ),
                            onPressed: () => _goTo(context, Routes.bookings),
                          ),
                        ],
                      ),
                    ),
                ],
              )
            : logo,
        actions: isWideScreen
            ? [
                const NotificationBell(),
                PopupMenuButton<String>(
                  tooltip: 'Account',
                  icon: const Icon(Icons.account_circle),
                  onSelected: (value) {
                    if (value == 'profile') _goTo(context, Routes.profile);
                    if (value == 'logout') _logout(context);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'profile',
                      child: Text('Profil'),
                    ),
                    const PopupMenuItem(
                      value: 'logout',
                      child: Text('Abmelden'),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
              ]
            : [
                const NotificationBell(),
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                  ),
                ),
              ],
      ),
      endDrawer: isWideScreen
          ? null
          : Drawer(
              child: ListView(
                children: [
                  DrawerHeader(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Theme.of(context).primaryColor,
                        padding: const EdgeInsets.all(
                          0,
                        ), // funktioniert noch nicht
                      ),
                      onPressed: () {
                        Navigator.pop(context); // Menu schliessen
                      },
                      child: const Icon(Icons.menu),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(Icons.home),
                    title: const Text('Home'),
                    selected: currentRoute == Routes.home,
                    onTap: () {
                      Navigator.pop(context);
                      _goTo(context, Routes.home);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.car_rental),
                    title: const Text('Fahrzeuge'),
                    selected: currentRoute == Routes.vehicles,
                    onTap: () {
                      Navigator.pop(context);
                      _goTo(context, Routes.vehicles);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.car_rental_outlined),
                    title: const Text('Buchungen'),
                    selected: currentRoute == Routes.bookings,
                    onTap: () {
                      Navigator.pop(context);
                      _goTo(context, Routes.bookings);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: const Text('Profil'),
                    selected: currentRoute == Routes.profile,
                    onTap: () {
                      Navigator.pop(context);
                      _goTo(context, Routes.profile);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Abmelden'),
                    onTap: () {
                      Navigator.pop(context);
                      _logout(context);
                    },
                  ),
                ],
              ),
            ),
      body: body,
    );
  }
}
