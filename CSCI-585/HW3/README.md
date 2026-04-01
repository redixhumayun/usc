# HW3: Geospatial Data Handling

## Steps

1. **Collect 13 coordinates** (long,lat) with selfies: home + 12 campus locations (3 libraries, 3 restaurants/coffee, 3 fountains, 3 department buildings). Use the geolocate_mod page on phone, not Google Maps.

2. **Create KML file** with 13 placemarks in 4 folders (libraries, eateries, waterworks, dept buildings). Labels ≤15 chars. Coordinates as `long,lat`.

3. **Visualize in Google Earth** — screenshot.

4. **Install Postgres+PostGIS** (Mac: Postgres.app + DataGrip). Run two spatial queries:
   - Convex hull of all 13 points
   - 4 nearest neighbors to home

5. **Add convex hull polygon and neighbor lines** to KML. Screenshot in Google Earth.

6. **OpenLayers + localStorage**: HTML page that stores/retrieves points and visualizes them on a map.

7. **Spirograph curve** centered at Tommy Trojan (R=36, r=9, a=30, t=0 to n*Pi step 0.01). Create KML → convert to shapefile → visualize on ArcGIS Online.

## 13 Locations to Visit

**Libraries (3):**
1. Doheny Memorial Library — 650 W 35th St
2. Leavey Library (LVL) — 651 W 35th St (24hr)
3. Grand Avenue Library — near Grand Ave

**Restaurants/Coffee (3):**
4. Ronald Tutor Campus Center (RTCC) — food court
5. Tutor Hall Café (RTH)
6. Fertitta Hall cafe

**Waterworks (3):**
7. Shumway Fountain — Hahn Central Plaza
8. Youth Triumphant Fountain — Alumni Memorial Park (near Doheny Library)
9. Generations Fountain — west of Leavey Library

**Department Buildings (3):**
10. Olin Hall of Engineering (OHE) — 3650 McClintock Ave
11. TROJAN Hall
12. Seeley G. Mudd Building

**+ Home**

## Submission (.zip)
- 13 selfies
- KML with placemarks, convex hull, neighbor lines
- SQL/text file with queries
- Screenshots (Google Earth, queries)
- OL.html (or CodePen link)
- Spirograph code, spiro.kml, shapefile.zip, screenshot
