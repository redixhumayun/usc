import math

# Tommy Trojan coordinates
center_lon = -118.28524100660223
center_lat = 34.02059316472868

# Spirograph parameters
R = 36
r = 9
a = 30

# Generate points: t from 0 to 8*Pi in steps of 0.01
points = []
t = 0.0
while t <= 8 * math.pi:
    x = (R + r) * math.cos((r / R) * t) - a * math.cos((1 + r / R) * t)
    y = (R + r) * math.sin((r / R) * t) - a * math.sin((1 + r / R) * t)
    lon = center_lon + x / 10000
    lat = center_lat + y / 10000
    points.append((lon, lat))
    t += 0.01

# Write spiro.kml
placemarks = ""
for i, (lon, lat) in enumerate(points):
    placemarks += f"""  <Placemark>
    <Point><coordinates>{lon},{lat},0</coordinates></Point>
  </Placemark>
"""

kml = f"""<?xml version="1.0" encoding="UTF-8"?>
<kml xmlns="http://www.opengis.net/kml/2.2">
<Document>
  <name>Spirograph</name>
{placemarks}</Document>
</kml>"""

with open("spiro.kml", "w") as f:
    f.write(kml)

print(f"Generated {len(points)} points")
print(f"spiro.kml written")
