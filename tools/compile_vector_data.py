import json, math, os

with open('/tmp/countries_110m.geojson') as f:
    gj = json.load(f)

# True Miller Cylindrical projection calibration:
W = 2400.0
H = 1300.0
mid_x = W / 2.0       # 1200.0 (Prime Meridian at 0° Lon)
mid_y = 650.0         # 650.0  (Equator at 0° Lat)

scale_x = W / 360.0   # 6.6666667 px per degree longitude
R = scale_x * 180.0 / math.pi  # 381.97186
scale_y = R           # 381.97186

def proj(lon, lat):
    x = (lon + 180.0) * scale_x
    lat = max(-82.0, min(82.0, lat))
    lat_rad = math.radians(lat)
    miller_y = 1.25 * math.log(math.tan(math.pi / 4.0 + 0.4 * lat_rad))
    y = mid_y - scale_y * miller_y
    return round(x, 1), round(y, 1)

rings = []
for feat in gj['features']:
    geom = feat['geometry']
    gtype = geom['type']
    coords = geom['coordinates']
    
    r_list = []
    if gtype == 'Polygon':
        r_list = coords
    elif gtype == 'MultiPolygon':
        for poly in coords:
            r_list.extend(poly)
            
    for ring in r_list:
        if len(ring) < 3: continue
        flat = []
        for p in ring:
            px, py = proj(p[0], p[1])
            flat.append(px)
            flat.append(py)
        rings.append(flat)

# Tiered Country Definitions with Semantic Zoom Hierarchy:
# Tier 1.0: Major global powers & continental anchors (visible always at zoom >= 1.0)
# Tier 1.25: Medium nations & major European powers (visible at zoom >= 1.25)
# Tier 1.6: Smaller European nations & regional countries (visible at zoom >= 1.6)
# Tier 2.1: Dense European micro-states & regional nations (visible at zoom >= 2.1)

country_definitions = [
    # Tier 1.0: Global Powers & Major Continental Anchors (Always visible at 1.0x)
    ('RUSSIA', 100.0, 60.0, 1.0, 10),
    ('CANADA', -106.0, 56.0, 1.0, 10),
    ('UNITED STATES', -98.0, 39.5, 1.0, 10),
    ('CHINA', 104.0, 35.0, 1.0, 10),
    ('BRAZIL', -53.0, -10.0, 1.0, 10),
    ('AUSTRALIA', 134.0, -25.0, 1.0, 10),
    ('INDIA', 79.0, 22.0, 1.0, 10),
    ('ARGENTINA', -65.0, -35.0, 1.0, 8),
    ('KAZAKHSTAN', 67.0, 48.0, 1.0, 8),
    ('ALGERIA', 3.0, 28.0, 1.0, 8),
    ('DEM. REP. CONGO', 23.5, -2.5, 1.0, 8),
    ('SAUDI ARABIA', 45.0, 24.0, 1.0, 8),
    ('MEXICO', -102.0, 23.0, 1.0, 8),
    ('INDONESIA', 117.0, -2.5, 1.0, 8),
    ('SOUTH AFRICA', 25.0, -29.0, 1.0, 8),
    ('EGYPT', 30.0, 26.5, 1.0, 8),
    ('IRAN', 54.0, 32.5, 1.0, 8),
    ('MONGOLIA', 104.0, 47.0, 1.0, 8),
    ('SUDAN', 30.0, 15.0, 1.0, 8),
    ('LIBYA', 17.0, 27.0, 1.0, 8),
    ('GREENLAND (DEN.)', -40.0, 74.0, 1.0, 9),
    ('FRANCE', 2.5, 46.8, 1.0, 8),
    ('GERMANY', 10.2, 51.2, 1.0, 8),
    ('UNITED KINGDOM', -2.2, 53.5, 1.0, 7),
    ('SPAIN', -3.5, 40.0, 1.0, 8),
    ('ITALY', 12.8, 42.8, 1.0, 7),
    ('POLAND', 19.4, 52.0, 1.0, 8),
    ('UKRAINE', 31.0, 49.0, 1.0, 8),
    ('TURKEY', 35.0, 39.0, 1.0, 8),
    ('JAPAN', 138.0, 37.0, 1.0, 8),
    ('PAKISTAN', 69.0, 30.0, 1.0, 8),

    # Tier 1.2: Medium Nations & European Regional Capitals (Visible at 1.25x zoom)
    ('SWEDEN', 15.0, 61.5, 1.2, 8),
    ('NORWAY', 9.0, 61.0, 1.2, 8),
    ('FINLAND', 26.0, 64.0, 1.2, 8),
    ('PORTUGAL', -8.2, 39.5, 1.2, 7),
    ('IRELAND', -7.8, 53.4, 1.2, 7),
    ('NETHERLANDS', 5.5, 52.2, 1.2, 7),
    ('BELGIUM', 4.5, 50.6, 1.2, 7),
    ('SWITZERLAND', 8.2, 46.8, 1.2, 7),
    ('AUSTRIA', 14.0, 47.6, 1.2, 7),
    ('CZECHIA', 15.5, 49.8, 1.2, 7),
    ('GREECE', 22.0, 39.2, 1.2, 7),
    ('ROMANIA', 25.0, 45.8, 1.2, 8),
    ('HUNGARY', 19.3, 47.1, 1.2, 7),
    ('BELARUS', 28.0, 53.5, 1.2, 7),
    ('BULGARIA', 25.3, 42.7, 1.2, 7),
    ('SERBIA', 20.8, 44.0, 1.2, 6),
    ('CROATIA', 16.3, 45.1, 1.2, 6),
    ('DENMARK', 9.8, 56.0, 1.2, 7),
    ('SLOVAKIA', 19.5, 48.7, 1.2, 6),
    ('LITHUANIA', 24.0, 55.3, 1.2, 6),
    ('LATVIA', 25.0, 56.9, 1.2, 6),
    ('ESTONIA', 25.8, 58.7, 1.2, 6),
    ('ICELAND', -18.5, 64.8, 1.2, 7),
    ('NIGERIA', 8.0, 9.5, 1.2, 8),
    ('COLOMBIA', -73.0, 4.0, 1.2, 8),
    ('PERU', -75.0, -9.0, 1.2, 8),
    ('CHILE', -71.0, -32.0, 1.2, 7),
    ('THAILAND', 101.0, 15.5, 1.2, 7),
    ('VIETNAM', 106.0, 16.0, 1.2, 7),
    ('PHILIPPINES', 122.0, 13.0, 1.2, 7),
    ('ETHIOPIA', 39.5, 8.5, 1.2, 8),
    ('TANZANIA', 35.0, -6.0, 1.2, 7),
    ('KENYA', 37.8, 0.5, 1.2, 7),
    ('MOROCCO', -6.5, 31.5, 1.2, 7),
    ('IRAQ', 44.0, 33.0, 1.2, 7),
    ('AFGHANISTAN', 66.0, 33.5, 1.2, 7),
    ('SOUTH KOREA', 128.0, 36.3, 1.2, 7),
    ('NORTH KOREA', 127.0, 40.0, 1.2, 7),
    ('TAIWAN', 121.0, 23.8, 1.2, 6),
    ('MALAYSIA', 102.5, 4.0, 1.2, 7),
    ('NEPAL', 84.0, 28.3, 1.2, 6),
    ('BANGLADESH', 90.0, 23.8, 1.2, 6),
    ('SRI LANKA', 80.7, 7.8, 1.2, 6),
    ('MYANMAR', 96.0, 21.0, 1.2, 7),
    ('NEW ZEALAND', 172.5, -41.5, 1.2, 7),
    ('CUBA', -79.5, 21.8, 1.2, 7),
    ('ECUADOR', -78.5, -1.8, 1.2, 6),
    ('BOLIVIA', -64.5, -16.5, 1.2, 7),
    ('VENEZUELA', -66.5, 7.0, 1.2, 7),
    ('PARAGUAY', -58.0, -23.5, 1.2, 7),
    ('URUGUAY', -56.0, -32.8, 1.2, 6),
    ('YEMEN', 47.5, 15.5, 1.2, 7),
    ('OMAN', 56.5, 21.0, 1.2, 7),
    ('SYRIA', 38.5, 35.0, 1.2, 7),
    ('JORDAN', 36.5, 31.0, 1.2, 6),
    ('ISRAEL', 35.0, 31.5, 1.2, 6),
    ('TUNISIA', 9.5, 34.0, 1.2, 6),

    # Tier 1.5: Micro-states, Dense Balkans, & Small Nations (Visible at 1.5x+ zoom)
    ('SLOVENIA', 14.8, 46.1, 1.5, 6),
    ('BOSNIA & HERZ.', 17.8, 44.2, 1.5, 6),
    ('ALBANIA', 20.0, 41.2, 1.5, 6),
    ('NORTH MACEDONIA', 21.7, 41.6, 1.5, 6),
    ('MONTENEGRO', 19.2, 42.8, 1.5, 6),
    ('KOSOVO', 20.9, 42.6, 1.5, 5),
    ('MOLDOVA', 28.5, 47.2, 1.5, 6),
    ('CYPRUS', 33.2, 35.1, 1.5, 6),
    ('LEBANON', 35.8, 33.9, 1.5, 6),
    ('GEORGIA', 43.5, 42.0, 1.5, 6),
    ('ARMENIA', 45.0, 40.2, 1.5, 6),
    ('AZERBAIJAN', 47.8, 40.4, 1.5, 6),
    ('KUWAIT', 47.6, 29.3, 1.5, 5),
    ('QATAR', 51.2, 25.3, 1.5, 5),
    ('UAE', 54.5, 24.2, 1.5, 6),
    ('BHUTAN', 90.4, 27.5, 1.5, 5),
    ('LAOS', 102.5, 18.5, 1.5, 6),
    ('CAMBODIA', 104.9, 12.5, 1.5, 6),
]

country_labels = []
for name, lon, lat, min_z, sz in country_definitions:
    px, py = proj(lon, lat)
    country_labels.append({
        'name': name,
        'lon': lon,
        'lat': lat,
        'x': px,
        'y': py,
        'minZoom': min_z,
        'size': sz
    })

# Ocean labels in (lon, lat)
ocean_definitions = [
    ('NORTH PACIFIC OCEAN', -150.0, 30.0, 1.0, 11),
    ('SOUTH PACIFIC OCEAN', -130.0, -25.0, 1.0, 11),
    ('NORTH ATLANTIC OCEAN', -40.0, 32.0, 1.0, 11),
    ('SOUTH ATLANTIC OCEAN', -20.0, -25.0, 1.0, 11),
    ('INDIAN OCEAN', 78.0, -20.0, 1.0, 11),
    ('ARCTIC OCEAN', 0.0, 80.0, 1.0, 12),
    ('SOUTHERN OCEAN', 0.0, -68.0, 1.0, 11),
    ('MEDITERRANEAN SEA', 18.0, 35.0, 1.4, 8),
    ('ARABIAN SEA', 65.0, 15.0, 1.4, 8),
    ('BAY OF BENGAL', 88.0, 15.0, 1.4, 8),
    ('SOUTH CHINA SEA', 114.0, 12.0, 1.4, 8),
    ('CARIBBEAN SEA', -75.0, 15.0, 1.4, 8),
]

ocean_labels = []
for name, lon, lat, min_z, sz in ocean_definitions:
    px, py = proj(lon, lat)
    ocean_labels.append({
        'name': name,
        'lon': lon,
        'lat': lat,
        'x': px,
        'y': py,
        'minZoom': min_z,
        'size': sz
    })

# Meridians (every 15° = 100px)
meridians = []
for tz_idx in range(-12, 13):
    lon = tz_idx * 15.0
    x, _ = proj(lon, 0)
    sign = '+' if tz_idx > 0 else ''
    lbl = f'{sign}{tz_idx}' if tz_idx != 0 else '0'
    meridians.append({
        'lon': lon,
        'x': x,
        'tz': tz_idx,
        'label': lbl,
        'isPrime': (tz_idx == 0)
    })

# Parallels (Latitudes)
parallels = []
raw_parallels = [
    (0.0, 'EQUATOR 0°', True),
    (23.44, 'TROPIC OF CANCER 23°26′ N', True),
    (-23.44, 'TROPIC OF CAPRICORN 23°26′ S', True),
    (66.56, 'ARCTIC CIRCLE 66°33′ N', True),
    (-66.56, 'ANTARCTIC CIRCLE 66°33′ S', True),
    (15.0, '', False), (-15.0, '', False),
    (30.0, '', False), (-30.0, '', False),
    (45.0, '', False), (-45.0, '', False),
    (60.0, '', False), (-60.0, '', False),
    (75.0, '', False), (-75.0, '', False),
]
for lat, lbl, isMajor in raw_parallels:
    _, y = proj(0, lat)
    parallels.append({
        'lat': lat,
        'y': y,
        'label': lbl,
        'isMajor': isMajor
    })

# Precompute tight bounding boxes for each polygon ring for 120 FPS spatial culling
ring_bboxes = []
for ring in rings:
    xs = ring[0::2]
    ys = ring[1::2]
    ring_bboxes.append([round(min(xs), 1), round(min(ys), 1), round(max(xs), 1), round(max(ys), 1)])

js_content = f""".pragma library

var mapWidth = {W};
var mapHeight = {H};
var scaleX = {scale_x};
var scaleY = {scale_y};
var midX = {mid_x};
var midY = {mid_y};

var rings = {json.dumps(rings)};
var ringBboxes = {json.dumps(ring_bboxes)};
var countryLabels = {json.dumps(country_labels)};
var oceanLabels = {json.dumps(ocean_labels)};
var meridians = {json.dumps(meridians)};
var parallels = {json.dumps(parallels)};
"""

out_js = 'shell/assets/maps/VectorMapData.js'
with open(out_js, 'w') as f:
    f.write(js_content)

print(f'Compiled {out_js}: {len(rings)} rings, {len(country_labels)} tiered country labels, {len(ocean_labels)} sea/ocean labels, {os.path.getsize(out_js)/1024:.1f} KB')
