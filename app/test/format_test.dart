import 'package:flutter_test/flutter_test.dart';
import 'package:parking_info_app/format.dart';

void main() {
  test('formatMinutes drops empty halves', () {
    expect(formatMinutes(0), 'none yet');
    expect(formatMinutes(-10), 'none yet');
    expect(formatMinutes(30), '30min');
    expect(formatMinutes(60), '1hr');
    expect(formatMinutes(90), '1hr 30min');
    expect(formatMinutes(240), '4hr');
  });

  test('formatNt shows whole amounts without decimals', () {
    expect(formatNt(500), 'NT\$500');
    expect(formatNt(120.0), 'NT\$120');
    expect(formatNt(99.5), 'NT\$99.50');
  });

  test('nextStepMessage nudges toward the next tier, or says there is none', () {
    expect(
      nextStepMessage(nextThresholdAmount: 120, minutesPerTier: 60),
      'NT\$120 more spend gets you another 1hr.',
    );
    expect(
      nextStepMessage(nextThresholdAmount: 250, minutesPerTier: null),
      'NT\$250 more spend reaches the next tier.',
    );
    expect(
      nextStepMessage(nextThresholdAmount: null, minutesPerTier: 60),
      "That's the most free parking this mall gives.",
    );
  });

  test('describePolicy covers every policy_type', () {
    expect(
      describePolicy(
        policyType: 'spend_threshold',
        spendThreshold: 500,
        minutesGranted: 60,
        maxFreeMinutes: 240,
      ),
      'NT\$500 spend = 1hr free, stacking to a 4hr cap.',
    );
    expect(
      describePolicy(policyType: 'spend_threshold', spendThreshold: 1000, minutesGranted: 120),
      'NT\$1000 spend = 2hr free, stacking with no stated cap.',
    );
    expect(
      describePolicy(policyType: 'free_unlimited', maxFreeMinutes: 120),
      '2hr free — no minimum spend.',
    );
    expect(
      describePolicy(policyType: 'membership_points'),
      startsWith('Redeemed with membership points'),
    );
    // Malformed row: threshold type with no threshold must not render nonsense.
    expect(
      describePolicy(policyType: 'spend_threshold'),
      'Policy details unavailable — check at the mall.',
    );
  });
}
