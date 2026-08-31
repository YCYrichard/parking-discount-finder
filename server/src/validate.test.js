import { test } from 'node:test';
import assert from 'node:assert/strict';
import { num, intId, vehicleOf, coords, nearParam, spendOf } from './validate.js';

test('num rejects everything that is not a finite numeric string', () => {
  assert.equal(num('12.5'), 12.5);
  assert.equal(num(' 42 '), 42);
  assert.equal(num('-3'), -3);
  for (const bad of ['', '   ', 'abc', 'NaN', 'Infinity', undefined, null, 12, ['1', '2']]) {
    assert.equal(num(bad), null, `expected ${JSON.stringify(bad)} to be rejected`);
  }
});

test('intId accepts only positive integers', () => {
  assert.equal(intId('7'), 7);
  for (const bad of ['0', '-1', '1.5', 'abc', '']) assert.equal(intId(bad), null);
});

test('vehicleOf defaults to car and rejects anything else', () => {
  assert.equal(vehicleOf(undefined), 'car');
  assert.equal(vehicleOf('car'), 'car');
  assert.equal(vehicleOf('motorcycle'), 'motorcycle');
  assert.equal(vehicleOf('boat'), null);
  assert.equal(vehicleOf(''), null);
});

test('coords enforce real latitude and longitude ranges', () => {
  assert.deepEqual(coords('25.033', '121.5654'), { lat: 25.033, lng: 121.5654 });
  assert.ok(coords('999', '121').error);
  assert.ok(coords('25', '999').error);
  assert.ok(coords('abc', '121').error);
  assert.ok(coords(undefined, undefined).error);
});

test('nearParam splits the lat,lng form and validates both halves', () => {
  assert.deepEqual(nearParam('25.033,121.5654'), { lat: 25.033, lng: 121.5654 });
  assert.ok(nearParam('25.033').error);
  assert.ok(nearParam('25,121,3').error);
  assert.ok(nearParam('999,121').error);
  assert.ok(nearParam(undefined).error);
});

test('spendOf accepts zero but not negatives or junk', () => {
  assert.equal(spendOf('0'), 0);
  assert.equal(spendOf('1250.5'), 1250.5);
  assert.equal(spendOf('-5'), null);
  assert.equal(spendOf('abc'), null);
  assert.equal(spendOf(''), null);
});
