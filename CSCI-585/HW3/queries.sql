-- HW3 Spatial Queries
-- All points as (longitude, latitude) in SRID 4326

-- Shared CTE with all 13 locations
WITH locations(name, geom) AS (VALUES
  ('Home',              ST_SetSRID(ST_MakePoint(-118.28839914675767, 34.032595987200025), 4326)),
  ('Doheny Library',   ST_SetSRID(ST_MakePoint(-118.2841244181112,  34.02031504511869),  4326)),
  ('Leavey Library',   ST_SetSRID(ST_MakePoint(-118.28308192013787, 34.02165630986252),  4326)),
  ('Hoose Library',    ST_SetSRID(ST_MakePoint(-118.28683560725142, 34.01857310909229),  4326)),
  ('RTCC',             ST_SetSRID(ST_MakePoint(-118.2859667998234,  34.020501048546414), 4326)),
  ('Tutor Hall Cafe',  ST_SetSRID(ST_MakePoint(-118.28998873799878, 34.020459027441525), 4326)),
  ('Fertitta Hall',    ST_SetSRID(ST_MakePoint(-118.28243596045941, 34.01896885110459),  4326)),
  ('Shumway Fountain', ST_SetSRID(ST_MakePoint(-118.28520924297867, 34.02017361862301),  4326)),
  ('Youth Triumphant', ST_SetSRID(ST_MakePoint(-118.28480229977484, 34.02046455450506),  4326)),
  ('Generations Fount',ST_SetSRID(ST_MakePoint(-118.28318772265811, 34.02266648591642),  4326)),
  ('OHE',              ST_SetSRID(ST_MakePoint(-118.28930482060505, 34.020480297131215), 4326)),
  ('Salvatore Hall',   ST_SetSRID(ST_MakePoint(-118.28806623880045, 34.0214672739471),   4326)),
  ('Seeley G. Mudd',   ST_SetSRID(ST_MakePoint(-118.28927989833538, 34.02113346972267),  4326))
)

-- Query 1: Convex hull of all 13 points
SELECT ST_AsText(ST_ConvexHull(ST_Collect(geom))) AS convex_hull
FROM locations;

-- Query 2: 4 nearest neighbors to Home
WITH locations(name, geom) AS (VALUES
  ('Home',              ST_SetSRID(ST_MakePoint(-118.28839914675767, 34.032595987200025), 4326)),
  ('Doheny Library',   ST_SetSRID(ST_MakePoint(-118.2841244181112,  34.02031504511869),  4326)),
  ('Leavey Library',   ST_SetSRID(ST_MakePoint(-118.28308192013787, 34.02165630986252),  4326)),
  ('Hoose Library',    ST_SetSRID(ST_MakePoint(-118.28683560725142, 34.01857310909229),  4326)),
  ('RTCC',             ST_SetSRID(ST_MakePoint(-118.2859667998234,  34.020501048546414), 4326)),
  ('Tutor Hall Cafe',  ST_SetSRID(ST_MakePoint(-118.28998873799878, 34.020459027441525), 4326)),
  ('Fertitta Hall',    ST_SetSRID(ST_MakePoint(-118.28243596045941, 34.01896885110459),  4326)),
  ('Shumway Fountain', ST_SetSRID(ST_MakePoint(-118.28520924297867, 34.02017361862301),  4326)),
  ('Youth Triumphant', ST_SetSRID(ST_MakePoint(-118.28480229977484, 34.02046455450506),  4326)),
  ('Generations Fount',ST_SetSRID(ST_MakePoint(-118.28318772265811, 34.02266648591642),  4326)),
  ('OHE',              ST_SetSRID(ST_MakePoint(-118.28930482060505, 34.020480297131215), 4326)),
  ('Salvatore Hall',   ST_SetSRID(ST_MakePoint(-118.28806623880045, 34.0214672739471),   4326)),
  ('Seeley G. Mudd',   ST_SetSRID(ST_MakePoint(-118.28927989833538, 34.02113346972267),  4326))
)
SELECT
  name,
  ST_AsText(geom) AS point,
  ROUND(ST_Distance(geom::geography,
    ST_SetSRID(ST_MakePoint(-118.28839914675767, 34.032595987200025), 4326)::geography
  )::numeric, 2) AS distance_meters
FROM locations
WHERE name != 'Home'
ORDER BY geom <-> ST_SetSRID(ST_MakePoint(-118.28839914675767, 34.032595987200025), 4326)
LIMIT 4;
