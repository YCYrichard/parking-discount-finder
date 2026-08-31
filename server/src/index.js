import express from 'express';
import { calculate } from './calculator.js';
import { listMalls, nearestMall, getMall, getPolicy } from './malls.js';
import { intId, vehicleOf, coords, nearParam, spendOf, num } from './validate.js';

const app = express();

// Public, read-only, no cookies or credentials — a wildcard origin is the whole CORS story.
app.use((_req, res, next) => {
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'GET, OPTIONS');
  next();
});

// Deliberately no request logger: query strings carry user coordinates, and spec §6 promises
// they are used for the one request and never stored against any identifier.

const fail = (res, message) => res.status(400).json({ error: message });
const missing = (res, message) => res.status(404).json({ error: message });

const paymentOf = (mall) =>
  mall.online_payment_provider && mall.online_payment_url
    ? { provider: mall.online_payment_provider, url: mall.online_payment_url }
    : null;

// Express 5 forwards rejected promises to the error handler, so no async wrapper is needed.

app.get('/api/v1/malls', async (req, res) => {
  let lat, lng, radius;

  if (req.query.near !== undefined) {
    const parsed = nearParam(req.query.near);
    if (parsed.error) return fail(res, parsed.error);
    ({ lat, lng } = parsed);
  }

  if (req.query.radius !== undefined) {
    if (lat === undefined) return fail(res, 'radius requires near');
    radius = num(req.query.radius);
    if (radius === null || radius <= 0) return fail(res, 'radius must be a positive number');
  }

  const q = typeof req.query.q === 'string' && req.query.q.trim() ? req.query.q.trim() : undefined;
  res.json({ data: await listMalls({ lat, lng, radius, q }) });
});

// Registered before /:id so the literal path always wins.
app.get('/api/v1/malls/nearest', async (req, res) => {
  const parsed = coords(req.query.lat, req.query.lng);
  if (parsed.error) return fail(res, parsed.error);

  const mall = await nearestMall(parsed.lat, parsed.lng);
  if (!mall) return missing(res, 'no malls available');

  const { distance_meters, ...rest } = mall;
  res.json({ data: { mall: rest, distance_meters: Math.round(distance_meters) } });
});

app.get('/api/v1/malls/:id/policy', async (req, res) => {
  const id = intId(req.params.id);
  if (id === null) return fail(res, 'invalid mall id');

  const vehicle = vehicleOf(req.query.vehicle);
  if (vehicle === null) return fail(res, 'vehicle must be car or motorcycle');

  const mall = await getMall(id);
  if (!mall) return missing(res, 'mall not found');

  res.json({
    data: {
      mall,
      policy: await getPolicy(id, vehicle),   // null when this mall has no policy on file
      online_payment: paymentOf(mall),
    },
  });
});

app.get('/api/v1/malls/:id/calculate', async (req, res) => {
  const id = intId(req.params.id);
  if (id === null) return fail(res, 'invalid mall id');

  const spend = spendOf(req.query.spend);
  if (spend === null) return fail(res, 'spend must be a non-negative number');

  const vehicle = vehicleOf(req.query.vehicle);
  if (vehicle === null) return fail(res, 'vehicle must be car or motorcycle');

  const mall = await getMall(id);
  if (!mall) return missing(res, 'mall not found');

  const policy = await getPolicy(id, vehicle);
  if (!policy) return missing(res, 'no policy on file for this vehicle type');

  res.json({
    data: {
      ...calculate(policy, spend),
      minutes_per_tier: policy.minutes_granted,   // lets the UI say "another 1hr"
      notes: policy.notes,
      last_verified_at: policy.last_verified_at,
      online_payment: paymentOf(mall),
    },
  });
});

app.use((_req, res) => missing(res, 'not found'));

app.use((err, _req, res, _next) => {
  console.error(err);   // the error only — never req.query, which holds coordinates
  res.status(500).json({ error: 'internal error' });
});

const port = Number(process.env.PORT ?? 3000);
app.listen(port, () => console.log(`parking-info API listening on :${port}`));
