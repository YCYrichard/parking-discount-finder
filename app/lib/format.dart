// Display formatting. Pure functions — see test/format_test.dart.

String formatMinutes(int minutes) {
  if (minutes <= 0) return 'none yet';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '${rest}min';
  if (rest == 0) return '${hours}hr';
  return '${hours}hr ${rest}min';
}

String formatNt(num amount) {
  final rounded = amount.round();
  return rounded == amount ? 'NT\$$rounded' : 'NT\$${amount.toStringAsFixed(2)}';
}

/// "NT$120 more gets you another 1hr" — the nudge from spec §3.
String nextStepMessage({num? nextThresholdAmount, int? minutesPerTier}) {
  if (nextThresholdAmount == null) return "That's the most free parking this mall gives.";
  final more = formatNt(nextThresholdAmount);
  return minutesPerTier == null
      ? '$more more spend reaches the next tier.'
      : '$more more spend gets you another ${formatMinutes(minutesPerTier)}.';
}

/// Plain-language summary of a policy, matching the spec's
/// "NT$500 spend = 1hr free, stacks to a 4hr cap" phrasing.
String describePolicy({
  required String policyType,
  int? spendThreshold,
  int? minutesGranted,
  int? maxFreeMinutes,
}) {
  switch (policyType) {
    case 'free_unlimited':
      return maxFreeMinutes == null
          ? 'Free parking — no minimum spend.'
          : '${formatMinutes(maxFreeMinutes)} free — no minimum spend.';
    case 'membership_points':
      return 'Redeemed with membership points, so the amount depends on your account.';
    case 'spend_threshold':
      if (spendThreshold == null || minutesGranted == null) break;
      final base = '${formatNt(spendThreshold)} spend = ${formatMinutes(minutesGranted)} free';
      return maxFreeMinutes == null
          ? '$base, stacking with no stated cap.'
          : '$base, stacking to a ${formatMinutes(maxFreeMinutes)} cap.';
  }
  return 'Policy details unavailable — check at the mall.';
}
