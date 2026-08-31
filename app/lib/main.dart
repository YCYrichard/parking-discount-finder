import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'home_page.dart';
import 'mall_page.dart';

void main() => runApp(const ParkingInfoApp());

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomePage()),
    GoRoute(
      path: '/mall/:id',
      builder: (_, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        return id == null ? const _BadRoute() : MallPage(id: id);
      },
    ),
  ],
);

class ParkingInfoApp extends StatelessWidget {
  const ParkingInfoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Parking Discounts',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        routerConfig: _router,
      );
}

class _BadRoute extends StatelessWidget {
  const _BadRoute();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("That mall link doesn't look right."),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Back to search'),
              ),
            ],
          ),
        ),
      );
}
