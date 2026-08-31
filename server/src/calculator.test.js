import { test } from 'node:test';
import assert from 'node:assert/strict';
import { calculate } from './calculator.js';

// NT$500 buys 1hr, repeatable, capped at 4hr.
const tiered = {
  policy_type: 'spend_threshold',
  spend_threshold: 500,
  minutes_granted: 60,
  max_free_minutes: 240,
};
const uncapped = { ...tiered, max_free_minutes: null };

test('zero spend earns nothing and points at the first threshold', () => {
  const r = calculate(tiered, 0);
  assert.equal(r.minutes_free, 0);
  assert.equal(r.next_threshold_amount, 500);
});

test('below the first threshold earns nothing', () => {
  const r = calculate(tiered, 300);
  assert.equal(r.minutes_free, 0);
  assert.equal(r.next_threshold_amount, 200);
});

test('exactly on a threshold earns that tier', () => {
  const r = calculate(tiered, 500);
  assert.equal(r.minutes_free, 60);
  assert.equal(r.next_threshold_amount, 500);
});

test('mid-tier keeps the lower tier and counts down to the next', () => {
  const r = calculate(tiered, 750);
  assert.equal(r.minutes_free, 60);
  assert.equal(r.next_threshold_amount, 250);
});

test('at the cap stops offering a next threshold', () => {
  const r = calculate(tiered, 2000);
  assert.equal(r.minutes_free, 240);
  assert.equal(r.next_threshold_amount, null);
});

test('past the cap does not exceed it', () => {
  const r = calculate(tiered, 5000);
  assert.equal(r.minutes_free, 240);
  assert.equal(r.next_threshold_amount, null);
});

test('uncapped policy keeps accruing', () => {
  const r = calculate(uncapped, 1500);
  assert.equal(r.minutes_free, 180);
  assert.equal(r.next_threshold_amount, 500);
  assert.equal(r.max_minutes, null);
});

test('free_unlimited grants the cap regardless of spend', () => {
  const r = calculate({ policy_type: 'free_unlimited', max_free_minutes: 120 }, 0);
  assert.equal(r.computable, true);
  assert.equal(r.minutes_free, 120);
  assert.equal(r.next_threshold_amount, null);
});

test('membership_points is not computable from spend alone', () => {
  const r = calculate({ policy_type: 'membership_points', max_free_minutes: 240 }, 3000);
  assert.equal(r.computable, false);
  assert.equal(r.minutes_free, null);
});

test('a zero or missing threshold is reported as unknown, not a division by zero', () => {
  for (const bad of [0, null, undefined]) {
    const r = calculate({ ...tiered, spend_threshold: bad }, 1000);
    assert.equal(r.computable, false);
    assert.equal(r.minutes_free, null);
  }
  const noMinutes = calculate({ ...tiered, minutes_granted: 0 }, 1000);
  assert.equal(noMinutes.computable, false);
});
