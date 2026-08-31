// Pure tier math for parking discount policies. No DB access, no I/O — see calculator.test.js.

/**
 * Work out how much free parking a given spend has earned under one policy.
 *
 * @param {object} policy row from mall_discount_policies
 * @param {number} spend  NT$ spent so far — non-negative and finite (validated at the route)
 * @returns {{computable: boolean, minutes_free: number|null,
 *            next_threshold_amount: number|null, max_minutes: number|null}}
 *   `computable: false` means we can't put a number on it and the UI should show
 *   the policy's `notes` instead. `max_minutes: null` means uncapped.
 */
export function calculate(policy, spend) {
  const max = policy.max_free_minutes ?? null;
  const blank = { computable: false, minutes_free: null, next_threshold_amount: null, max_minutes: max };

  if (policy.policy_type === 'free_unlimited') {
    return { computable: true, minutes_free: max, next_threshold_amount: null, max_minutes: max };
  }

  // Points schemes depend on the shopper's own membership balance, which we don't have.
  if (policy.policy_type === 'membership_points') return blank;

  const threshold = policy.spend_threshold;
  const granted = policy.minutes_granted;
  // Missing or zero threshold would divide by zero — treat as unknown rather than crash.
  if (!threshold || !granted) return blank;

  const tiers = Math.floor(spend / threshold);
  const earned = tiers * granted;
  const minutes_free = max === null ? earned : Math.min(earned, max);
  const atCap = max !== null && minutes_free >= max;

  return {
    computable: true,
    minutes_free,
    next_threshold_amount: atCap ? null : (tiers + 1) * threshold - spend,
    max_minutes: max,
  };
}
