import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'format.dart';
import 'models.dart';

class MallPage extends StatefulWidget {
  final int id;
  const MallPage({super.key, required this.id});

  @override
  State<MallPage> createState() => _MallPageState();
}

class _MallPageState extends State<MallPage> {
  late final Future<MallPolicy> _policy = Api.policy(widget.id);
  final _spendController = TextEditingController();
  Future<CalcResult>? _result;

  @override
  void dispose() {
    _spendController.dispose();
    super.dispose();
  }

  void _calculate() {
    final spend = num.tryParse(_spendController.text.trim());
    if (spend == null || spend < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the amount spent, as a number.')),
      );
      return;
    }
    setState(() => _result = Api.calculate(widget.id, spend));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: const Text('Parking Discount'),
      ),
      body: FutureBuilder<MallPolicy>(
        future: _policy,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('${snapshot.error}', textAlign: TextAlign.center),
            ));
          }

          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(data.mall.name, style: Theme.of(context).textTheme.headlineSmall),
              if (data.mall.address != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(data.mall.address!,
                      style: Theme.of(context).textTheme.bodySmall),
                ),
              const SizedBox(height: 24),
              _PolicyCard(policy: data.policy),
              const SizedBox(height: 24),
              if (data.policy != null) ..._calculator(),
              if (data.payment != null) ...[
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  icon: const Icon(Icons.open_in_new),
                  label: Text('Confirm or pay on ${data.payment!.provider}'),
                  onPressed: () => launchUrl(
                    Uri.parse(data.payment!.url),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
              const SizedBox(height: 32),
              _Disclaimer(lastVerifiedAt: data.policy?.lastVerifiedAt),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _calculator() => [
        Text('Spent here today', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _spendController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onSubmitted: (_) => _calculate(),
                decoration: const InputDecoration(
                  prefixText: 'NT\$ ',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(onPressed: _calculate, child: const Text('Check')),
          ],
        ),
        if (_result != null) ...[
          const SizedBox(height: 16),
          FutureBuilder<CalcResult>(
            future: _result,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) return Text('${snapshot.error}');
              return _ResultCard(result: snapshot.data!);
            },
          ),
        ],
      ];
}

class _PolicyCard extends StatelessWidget {
  final Policy? policy;
  const _PolicyCard({this.policy});

  @override
  Widget build(BuildContext context) {
    final p = policy;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              p == null
                  ? 'No discount policy on file for this location yet.'
                  : describePolicy(
                      policyType: p.policyType,
                      spendThreshold: p.spendThreshold,
                      minutesGranted: p.minutesGranted,
                      maxFreeMinutes: p.maxFreeMinutes,
                    ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (p?.notes != null) ...[
              const SizedBox(height: 8),
              Text(p!.notes!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final CalcResult result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (!result.computable) {
      return Card(
        color: theme.colorScheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(result.notes ?? "This mall's discount can't be worked out from spend alone."),
        ),
      );
    }

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('You have earned ${formatMinutes(result.minutesFree ?? 0)}',
                style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(nextStepMessage(
              nextThresholdAmount: result.nextThresholdAmount,
              minutesPerTier: result.minutesPerTier,
            )),
          ],
        ),
      ),
    );
  }
}

class _Disclaimer extends StatelessWidget {
  final DateTime? lastVerifiedAt;
  const _Disclaimer({this.lastVerifiedAt});

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final d = lastVerifiedAt;
    final verified = d == null
        ? 'Verification date unknown.'
        : 'Policy as of ${_months[d.month - 1]} ${d.year}.';
    return Text(
      '$verified Policies change and vary by branch and card tier — '
      'confirm at the mall before you rely on it.',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}
