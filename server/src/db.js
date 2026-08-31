import mysql from 'mysql2/promise';

export const pool = mysql.createPool({
  host: process.env.DB_HOST ?? '127.0.0.1',
  port: Number(process.env.DB_PORT ?? 3306),
  user: process.env.DB_USER ?? 'root',
  password: process.env.DB_PASSWORD ?? '',
  database: process.env.DB_NAME ?? 'parking_info',
  waitForConnections: true,
  connectionLimit: 10,
  charset: 'utf8mb4',
  // DATE columns carry no time or timezone. Without this, mysql2 builds a JS Date at
  // LOCAL midnight and JSON serialises it to UTC — in Asia/Taipei that shifts
  // last_verified_at a day early, and a whole month early at month boundaries.
  dateStrings: ['DATE'],
  // Without this, DECIMAL lat/lng come back as strings and leak into the JSON as strings.
  decimalNumbers: true,
});
