# Parking Discount Finder

Tells shoppers how much free parking a mall gives for what they've spent, and what more
spending would earn. Browse or search malls, or let the app find the nearest one.

```
server/   Node 24 + Express 5 + MySQL — public read-only API
app/      Flutter Web client
```

No accounts, no auth, no personal data stored.

## Setup

### 1. Database

Requires MySQL 5.7.6+ (for `ST_Distance_Sphere`). Run both files as a user that can
create databases:

```bash
mysql -u root -p < server/schema.sql
```

```bash
mysql -u root -p < server/seed.sql
```

On Windows the client is usually not on PATH — it lives at
`C:\Program Files\MySQL\MySQL Server <version>\bin\mysql.exe`.

> **The seed is placeholder data.** Every mall name, coordinate, and threshold in
> `server/seed.sql` is invented, and exists only so the app runs end to end. Replace it
> with real, sourced policy data before showing this to anyone.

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
database — anything touching MySQL is verified by hand against a seeded instance.

## API

All public, no auth. Responses are wrapped in `{ "data": ... }`.

| Endpoint | Notes |
|---|---|
| `GET /api/v1/malls?near={lat},{lng}&radius={m}&q={name}` | All params optional |
| `GET /api/v1/malls/nearest?lat={lat}&lng={lng}` | Adds `distance_meters` |
| `GET /api/v1/malls/:id/policy?vehicle=car\|motorcycle` | `vehicle` defaults to `car` |
| `GET /api/v1/malls/:id/calculate?spend={amount}&vehicle=` | The calculator |

Coordinates are used to compute distance for the one request and are never stored or
logged — hence no request logger, since query strings would capture them.

## Known limits

- **A policy models only linear repeating tiers** — NT$X buys Y minutes, repeatedly, up
  to a cap. Genuinely stepped policies (NT$500=1hr but NT$1000=3hr) can't be represented.
  See the `ponytail:` note at the bottom of `server/schema.sql` for the upgrade path.
- **Chinese text renders as empty boxes.** CanvasKit only draws glyphs from fonts it has
  loaded, ignores OS fonts, and this build never requests a CJK font — so every Han
  character is tofu. Verified in a live browser, not inferred. The fix is to bundle a
  Traditional Chinese font (e.g. Noto Sans TC) as a Flutter asset and set
  `fontFamilyFallback`; not done yet because the subset-vs-full size tradeoff is a real
  decision.
- **Not indexable, and not screen-reader accessible.** Flutter's HTML renderer is gone,
  and CanvasKit rasterizes text into a WebGL canvas — so the page body is invisible to
  crawlers and to assistive technology alike. Server-rendered HTML routes on the Express
  app would fix both; the data and calculator are already there.
- **No state-management package.** `FutureBuilder` covers every screen currently in the
  app. A package earns its place when state needs to outlive a route.
- **Android/iOS need location permissions declared** before `geolocator` works there —
  `ACCESS_FINE_LOCATION` in `AndroidManifest.xml`, `NSLocationWhenInUseUsageDescription`
  in `Info.plist`. The current target is web, so neither is set up yet.

## Notes on two non-obvious fixes

Both were found by running the app against a real database, not by tests:

- `SET NAMES utf8mb4` at the top of both SQL files. The MySQL CLI can connect as `latin1`
  while the database is `utf8mb4`, which silently double-encodes UTF-8 on load and
  corrupts Chinese text. The round-trip hides it from the CLI but not from the driver.
- `dateStrings: ['DATE']` in the connection pool. A DATE has no time or timezone, but
  mysql2 otherwise builds a JS `Date` at *local* midnight and serialises it to UTC —
  east of Greenwich that shifts dates a day early, and a month early at month boundaries.
