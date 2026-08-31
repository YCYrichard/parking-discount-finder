import { pool } from './db.js';

const COLS = `id, name, address, lat, lng, city, category,
              online_payment_provider, online_payment_url`;

// ST_Distance_Sphere takes POINT(longitude, latitude) — lng first, in both arguments.
const DISTANCE = `ST_Distance_Sphere(POINT(lng, lat), POINT(?, ?)) AS distance_meters`;

export async function listMalls({ lat, lng, radius, q, limit = 50 }) {
  const near = lat !== undefined && lng !== undefined;
  const params = near ? [lng, lat] : [];

  let sql = `SELECT ${COLS}${near ? `, ${DISTANCE}` : ''} FROM malls`;
  if (q) {
    sql += ` WHERE name LIKE ?`;
    params.push(`%${q}%`);
  }
  if (near && radius !== undefined) {
    sql += ` HAVING distance_meters <= ?`;
    params.push(radius);
  }
  sql += near ? ` ORDER BY distance_meters` : ` ORDER BY name`;
  sql += ` LIMIT ?`;
  params.push(limit);

  const [rows] = await pool.query(sql, params);
  return rows;
}

export async function nearestMall(lat, lng) {
  const [rows] = await pool.query(
    `SELECT ${COLS}, ${DISTANCE} FROM malls ORDER BY distance_meters LIMIT 1`,
    [lng, lat],
  );
  return rows[0] ?? null;
}

export async function getMall(id) {
  const [rows] = await pool.query(`SELECT ${COLS} FROM malls WHERE id = ?`, [id]);
  return rows[0] ?? null;
}

export async function getPolicy(mallId, vehicleType) {
  const [rows] = await pool.query(
    `SELECT * FROM mall_discount_policies WHERE mall_id = ? AND vehicle_type = ?`,
    [mallId, vehicleType],
  );
  return rows[0] ?? null;
}
