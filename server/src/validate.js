// Request-parameter validation. Kept free of DB and Express imports so it stays
// directly testable — see validate.test.js.

/** Query params arrive as strings (or arrays, for repeated keys); anything else is invalid. */
export function num(v) {
  if (typeof v !== 'string') return null;
  const s = v.trim();
  if (s === '') return null;
  const n = Number(s);
  return Number.isFinite(n) ? n : null;
}

/** Positive integers only — route ids and the like. */
export function intId(v) {
  const n = num(v);
  return n !== null && Number.isInteger(n) && n > 0 ? n : null;
}

/** Defaults to 'car' when absent; null means "supplied but not a real vehicle type". */
export function vehicleOf(v) {
  if (v === undefined) return 'car';
  return v === 'car' || v === 'motorcycle' ? v : null;
}

/** @returns {{lat: number, lng: number} | {error: string}} */
export function coords(latRaw, lngRaw) {
  const lat = num(latRaw);
  const lng = num(lngRaw);
  if (lat === null || lng === null) return { error: 'lat and lng must be numbers' };
  if (lat < -90 || lat > 90) return { error: 'lat must be between -90 and 90' };
  if (lng < -180 || lng > 180) return { error: 'lng must be between -180 and 180' };
  return { lat, lng };
}

/** Parses the `near=lat,lng` form used by GET /malls. */
export function nearParam(v) {
  if (typeof v !== 'string') return { error: 'near must be "lat,lng"' };
  const parts = v.split(',');
  if (parts.length !== 2) return { error: 'near must be "lat,lng"' };
  return coords(parts[0], parts[1]);
}

/** Non-negative and finite. */
export function spendOf(v) {
  const n = num(v);
  return n !== null && n >= 0 ? n : null;
}
