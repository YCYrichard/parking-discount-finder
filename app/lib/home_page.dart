import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'api.dart';
import 'models.dart';

/// Tries once to jump straight to the nearest mall; falls back to a searchable
/// list. Location is never allowed to block or interrupt — see spec §3.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _locating = true;
  Future<List<Mall>> _malls = Api.malls();

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    final mall = await _nearestOrNull();
    if (!mounted) return;
    if (mall != null) {
      context.go('/mall/${mall.id}');
      return;
    }
    setState(() => _locating = false);
  }

  /// Never throws. Denied permission, disabled services, a timeout, or an offline
  /// API all mean the same thing: show the list instead, with no error surfaced.
  Future<Mall?> _nearestOrNull() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: Duration(seconds: 6)),
      );
      return await Api.nearest(position.latitude, position.longitude);
    } catch (_) {
      return null;
    }
  }

  void _search(String query) => setState(() => _malls = Api.malls(query: query));

  @override
  Widget build(BuildContext context) {
    if (_locating) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Finding the nearest mall…'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Parking Discounts')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onSubmitted: _search,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                labelText: 'Search malls and stores',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Mall>>(
              future: _malls,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return _Message('${snapshot.error}', onRetry: () => _search(''));
                }
                final malls = snapshot.data ?? const [];
                if (malls.isEmpty) return const _Message('No malls matched that search.');

                return ListView.separated(
                  itemCount: malls.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final mall = malls[i];
                    return ListTile(
                      title: Text(mall.name),
                      subtitle: Text(mall.address ?? mall.city ?? ''),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.go('/mall/${mall.id}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final VoidCallback? onRetry;
  const _Message(this.text, {this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 12),
                FilledButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ],
          ),
        ),
      );
}
