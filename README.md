# Parking Discount Finder — Phase 0

Tells shoppers how much free parking a given mall gives, and what more spend earns.
Phase 0 per the MVP spec: mall directory, spend calculator, public read-only API, no auth.

```
server/   Node 24 + Express 5 + MySQL — public read-only API
app/      Flutter Web client
```

## Setup

### 1. Database

Requires MySQL 5.7.6+ (`ST_Distance_Sphere`). Run both files as a user that can create databases:

```bash
mysql -u root -p < server/schema.sql
```

```bash
mysql -u root -p < server/seed.sql
```

On Windows the client is usually not on PATH — it lives at
`C:\Program Files\MySQL\MySQL Server <version>\bin\mysql.exe`.

> **The seed is placeholder data.** Every mall name, coordinate, and threshold in
> `server/seed.sql` is invented, and exists only so the app runs end to end. The real
> researched data (`seed_malls_and_discount_policies.sql`, 8 malls + 4 hypermarkets)
> was not supplied. Replace the seed wholesale before any public launch.

### 2. API

```bash
cd server && npm install && cp .env.example .env
```

Fill in `DB_PASSWORD` in `.env`, then:

```bash
cd server && npm start
```

### 3. Client

```bash
cd app && flutter run -d chrome --dart-define=API_BASE=http://localhost:3000
```

## Tests

```bash
cd server && npm test
```

```bash
cd app && flutter test
```

The server suite covers the tier math (`src/calculator.js`) and request validation
(`src/validate.js`); the Flutter suite covers display formatting. Both run without a
database — anything that touches MySQL is verified by hand against a seeded instance.

## API

All public, no auth. Responses are wrapped in `{ "data": ... }`.

| Endpoint | Notes |
|---|---|
| `GET /api/v1/malls?near={lat},{lng}&radius={m}&q={name}` | All params optional |
| `GET /api/v1/malls/nearest?lat={lat}&lng={lng}` | Adds `distance_meters` |
| `GET /api/v1/malls/:id/policy?vehicle=car\|motorcycle` | `vehicle` defaults to `car` |
| `GET /api/v1/malls/:id/calculate?spend={amount}&vehicle=` | The calculator |

Coordinates are used to compute distance for the one request and are never stored or
logged — hence no request logger, since query strings carry them (spec §6).

## Known limits

- **A policy models only linear repeating tiers** — NT$X buys Y minutes, repeatedly, to a
  cap. Genuinely stepped policies (NT$500=1hr but NT$1000=3hr) can't be represented. See
  the `ponytail:` note at the bottom of `server/schema.sql` for the upgrade path. Re-check
  this when the real seed data lands.
- **Not indexable by search engines.** Flutter's HTML renderer is gone, and CanvasKit
  rasterizes text into a WebGL canvas, so spec §8's SEO/long-tail content channel does not
  work against this client. Go-to-market rests on §8 step 2 (seeding the existing PTT/Dcard
  threads). If organic search matters later, add server-rendered HTML routes to the Express
  app — the data and calculator are already there.
- **No state-management package.** `FutureBuilder` covers every Phase 0 screen. Riverpod
  earns its place at Phase 1, when the parking timer introduces state that outlives a route.
- **Android/iOS need location permissions declared** before `geolocator` works there —
  `ACCESS_FINE_LOCATION` in `AndroidManifest.xml`, `NSLocationWhenInUseUsageDescription` in
  `Info.plist`. Phase 0 targets web, so neither is set up yet.

## Not in Phase 0

The parking timer, spend reminders, the §5 crawler and its admin review queue, the compare
view, and all of Part 2 (the resale marketplace).
