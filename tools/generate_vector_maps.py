import json
import math
import os

with open('/tmp/countries_110m.geojson') as f:
    gj = json.load(f)

W, H = 2400, 1200
mid_x, mid_y = W / 2.0, H / 2.0
scale_x = W / 360.0
scale_y = 260.0

def proj(lon, lat):
    x = (lon + 180.0) * scale_x
    lat = max(-85.0, min(85.0, lat))
    lat_rad = math.radians(lat)
    miller_y = 1.25 * math.log(math.tan(math.pi / 4.0 + 0.4 * lat_rad))
    y = mid_y - scale_y * miller_y
    return x, y

# Precompute Country Polygons and Centroids
countries = []
for feat in gj['features']:
    props = feat['properties']
    geom = feat['geometry']
    gtype = geom['type']
    coords = geom['coordinates']
    name = props.get('NAME', '')
    iso = props.get('ISO_A2', '')
    
    rings = []
    if gtype == 'Polygon':
        rings = coords
    elif gtype == 'MultiPolygon':
        for poly in coords:
            rings.extend(poly)
            
    d_parts = []
    sum_x, sum_y, pt_count = 0, 0, 0
    # Find largest ring for label placement
    largest_ring = None
    max_pts = 0
    
    for ring in rings:
        if len(ring) < 3: continue
        if len(ring) > max_pts:
            max_pts = len(ring)
            largest_ring = ring
        pts = [proj(p[0], p[1]) for p in ring]
        d_parts.append('M ' + ' L '.join(f'{px:.1f},{py:.1f}' for px, py in pts) + ' Z')
        
    if largest_ring:
        for p in largest_ring:
            px, py = proj(p[0], p[1])
            sum_x += px
            sum_y += py
            pt_count += 1
            
    centroid = (sum_x / max(1, pt_count), sum_y / max(1, pt_count)) if pt_count > 0 else (0, 0)
    
    if d_parts:
        countries.append({
            'name': name,
            'iso': iso,
            'path': ' '.join(d_parts),
            'centroid': centroid,
            'pts': pt_count
        })

# Major country label manual offsets for aesthetic cartography
label_overrides = {
    'United States': {'name': 'UNITED STATES', 'cx': 600, 'cy': 400, 'size': 14},
    'Canada': {'name': 'CANADA', 'cx': 630, 'cy': 250, 'size': 14},
    'Russia': {'name': 'RUSSIA', 'cx': 1700, 'cy': 260, 'size': 16},
    'China': {'name': 'CHINA', 'cx': 1800, 'cy': 460, 'size': 15},
    'Brazil': {'name': 'BRAZIL', 'cx': 840, 'cy': 730, 'size': 13},
    'Australia': {'name': 'AUSTRALIA', 'cx': 2040, 'cy': 800, 'size': 13},
    'India': {'name': 'INDIA', 'cx': 1630, 'cy': 530, 'size': 13},
    'Argentina': {'name': 'ARGENTINA', 'cx': 760, 'cy': 880, 'size': 10},
    'Kazakhstan': {'name': 'KAZAKHSTAN', 'cx': 1620, 'cy': 360, 'size': 10},
    'Algeria': {'name': 'ALGERIA', 'cx': 1220, 'cy': 470, 'size': 10},
    'Democratic Republic of the Congo': {'name': 'DEM. REP. CONGO', 'cx': 1350, 'cy': 660, 'size': 9},
    'Saudi Arabia': {'name': 'SAUDI ARABIA', 'cx': 1480, 'cy': 510, 'size': 10},
    'Mexico': {'name': 'MEXICO', 'cx': 510, 'cy': 490, 'size': 10},
    'Indonesia': {'name': 'INDONESIA', 'cx': 1950, 'cy': 660, 'size': 10},
    'South Africa': {'name': 'SOUTH AFRICA', 'cx': 1350, 'cy': 850, 'size': 9},
    'Egypt': {'name': 'EGYPT', 'cx': 1380, 'cy': 480, 'size': 9},
    'Iran': {'name': 'IRAN', 'cx': 1540, 'cy': 440, 'size': 9},
    'Mongolia': {'name': 'MONGOLIA', 'cx': 1800, 'cy': 360, 'size': 9},
    'Sudan': {'name': 'SUDAN', 'cx': 1380, 'cy': 560, 'size': 9},
    'Libya': {'name': 'LIBYA', 'cx': 1290, 'cy': 460, 'size': 9},
    'Greenland': {'name': 'GREENLAND (DEN.)', 'cx': 920, 'cy': 130, 'size': 10},
    'Norway': {'name': 'NORWAY', 'cx': 1260, 'cy': 240, 'size': 8},
    'Sweden': {'name': 'SWEDEN', 'cx': 1300, 'cy': 250, 'size': 8},
    'Finland': {'name': 'FINLAND', 'cx': 1350, 'cy': 240, 'size': 8},
    'France': {'name': 'FRANCE', 'cx': 1210, 'cy': 370, 'size': 9},
    'Spain': {'name': 'SPAIN', 'cx': 1170, 'cy': 400, 'size': 9},
    'Germany': {'name': 'GERMANY', 'cx': 1260, 'cy': 345, 'size': 9},
    'United Kingdom': {'name': 'UNITED KINGDOM', 'cx': 1180, 'cy': 325, 'size': 8},
    'Japan': {'name': 'JAPAN', 'cx': 2100, 'cy': 440, 'size': 9},
    'Turkey': {'name': 'TURKEY', 'cx': 1410, 'cy': 410, 'size': 9},
    'Pakistan': {'name': 'PAKISTAN', 'cx': 1570, 'cy': 480, 'size': 9},
    'Nigeria': {'name': 'NIGERIA', 'cx': 1240, 'cy': 590, 'size': 9},
    'Colombia': {'name': 'COLOMBIA', 'cx': 710, 'cy': 620, 'size': 9},
    'Peru': {'name': 'PERU', 'cx': 690, 'cy': 720, 'size': 9},
    'Chile': {'name': 'CHILE', 'cx': 720, 'cy': 880, 'size': 8},
}

ocean_labels = [
    {'name': 'NORTH PACIFIC OCEAN', 'x': 320, 'y': 440, 'size': 13},
    {'name': 'SOUTH PACIFIC OCEAN', 'x': 350, 'y': 800, 'size': 13},
    {'name': 'NORTH ATLANTIC OCEAN', 'x': 980, 'y': 430, 'size': 13},
    {'name': 'SOUTH ATLANTIC OCEAN', 'x': 1020, 'y': 830, 'size': 13},
    {'name': 'INDIAN OCEAN', 'x': 1650, 'y': 780, 'size': 13},
    {'name': 'ARCTIC OCEAN', 'x': 1200, 'y': 60, 'size': 14},
    {'name': 'SOUTHERN OCEAN', 'x': 1200, 'y': 1140, 'size': 12},
]

# Themes Definitions
themes = {
    'dark': {
        'ocean': '#12100E',
        'land': '#1E1A16',
        'border': '#5A4C3E',
        'border_glow': '#A89F8D',
        'grid': 'rgba(180, 160, 130, 0.12)',
        'grid_sub': 'rgba(180, 160, 130, 0.05)',
        'prime_meridian': '#C24D4D',
        'prime_glow': 'rgba(194, 77, 77, 0.35)',
        'equator': '#C89B3C',
        'text_major': '#E0D6C3',
        'text_minor': '#8A8072',
        'ocean_text': 'rgba(180, 160, 130, 0.28)',
        'badge_bg': '#1E1A16',
        'badge_border': '#5A4C3E',
        'badge_text': '#C89B3C'
    },
    'light': {
        'ocean': '#F5EEDA',
        'land': '#ECE1C4',
        'border': '#6B5744',
        'border_glow': '#4A3B32',
        'grid': 'rgba(90, 70, 50, 0.14)',
        'grid_sub': 'rgba(90, 70, 50, 0.06)',
        'prime_meridian': '#A83232',
        'prime_glow': 'rgba(168, 50, 50, 0.25)',
        'equator': '#996D14',
        'text_major': '#2B2118',
        'text_minor': '#665544',
        'ocean_text': 'rgba(90, 70, 50, 0.30)',
        'badge_bg': '#F5EEDA',
        'badge_border': '#6B5744',
        'badge_text': '#7A5214'
    },
    'blueprint': {
        'ocean': '#081726',
        'land': '#0E243B',
        'border': '#1E5888',
        'border_glow': '#00D4FF',
        'grid': 'rgba(0, 212, 255, 0.12)',
        'grid_sub': 'rgba(0, 212, 255, 0.05)',
        'prime_meridian': '#00D4FF',
        'prime_glow': 'rgba(0, 212, 255, 0.40)',
        'equator': '#00B4D8',
        'text_major': '#E0F4FF',
        'text_minor': '#6BB5DB',
        'ocean_text': 'rgba(0, 212, 255, 0.25)',
        'badge_bg': '#0E243B',
        'badge_border': '#00D4FF',
        'badge_text': '#00D4FF'
    },
    'deep_ocean': {
        'ocean': '#060E18',
        'land': '#0C1C30',
        'border': '#193A5C',
        'border_glow': '#26E6E6',
        'grid': 'rgba(38, 230, 230, 0.12)',
        'grid_sub': 'rgba(38, 230, 230, 0.05)',
        'prime_meridian': '#26E6E6',
        'prime_glow': 'rgba(38, 230, 230, 0.40)',
        'equator': '#18B0B0',
        'text_major': '#D0F8F8',
        'text_minor': '#5C9FA8',
        'ocean_text': 'rgba(38, 230, 230, 0.24)',
        'badge_bg': '#0C1C30',
        'badge_border': '#26E6E6',
        'badge_text': '#26E6E6'
    },
    'rose_pine': {
        'ocean': '#191724',
        'land': '#232034',
        'border': '#443F59',
        'border_glow': '#EBBCBA',
        'grid': 'rgba(235, 188, 186, 0.10)',
        'grid_sub': 'rgba(235, 188, 186, 0.04)',
        'prime_meridian': '#EB6F92',
        'prime_glow': 'rgba(235, 111, 146, 0.35)',
        'equator': '#F6C177',
        'text_major': '#E0DEF4',
        'text_minor': '#908CAA',
        'ocean_text': 'rgba(235, 188, 186, 0.22)',
        'badge_bg': '#232034',
        'badge_border': '#EBBCBA',
        'badge_text': '#F6C177'
    }
}

os.makedirs('shell/assets/maps', exist_ok=True)

for theme_name, pal in themes.items():
    svg = []
    svg.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">')
    svg.append('<defs>')
    # Subtle drop shadow filter for badges
    svg.append('<filter id="glow" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="2" result="blur"/><feComposite in="SourceGraphic" in2="blur" operator="over"/></filter>')
    svg.append('</defs>')
    
    # 1. Ocean Background
    svg.append(f'<rect width="{W}" height="{H}" fill="{pal["ocean"]}"/>')
    
    # 2. Timezone UTC Vertical Bands & Meridians
    # 24 Time Zones every 15 degrees = (scale_x * 15 = 100px)
    for tz_idx in range(-12, 13):
        lon = tz_idx * 15.0
        x, _ = proj(lon, 0)
        is_prime = (tz_idx == 0)
        
        if is_prime:
            # Prime Meridian Red Line (UTC 0)
            svg.append(f'<line x1="{x:.1f}" y1="0" x2="{x:.1f}" y2="{H}" stroke="{pal["prime_glow"]}" stroke-width="5"/>')
            svg.append(f'<line x1="{x:.1f}" y1="0" x2="{x:.1f}" y2="{H}" stroke="{pal["prime_meridian"]}" stroke-width="1.8"/>')
        else:
            # Standard UTC Meridian
            stroke_dash = 'stroke-dasharray="3,5"' if abs(tz_idx) % 2 != 0 else ''
            svg.append(f'<line x1="{x:.1f}" y1="0" x2="{x:.1f}" y2="{H}" stroke="{pal["grid"]}" stroke-width="0.8" {stroke_dash}/>')
            
        # UTC Badge at top & bottom
        if -11 <= tz_idx <= 12:
            sign = '+' if tz_idx > 0 else ''
            lbl = f'{sign}{tz_idx}' if tz_idx != 0 else '0'
            badge_color = pal['prime_meridian'] if is_prime else pal['badge_text']
            
            # Top badge
            svg.append(f'<rect x="{x-14:.1f}" y="8" width="28" height="18" rx="2" fill="{pal["badge_bg"]}" stroke="{pal["badge_border"]}" stroke-width="0.8"/>')
            svg.append(f'<text x="{x:.1f}" y="21" fill="{badge_color}" font-family="JetBrains Mono, monospace" font-size="10" font-weight="bold" text-anchor="middle">{lbl}</text>')
            
            # Bottom badge
            svg.append(f'<rect x="{x-14:.1f}" y="{H-26}" width="28" height="18" rx="2" fill="{pal["badge_bg"]}" stroke="{pal["badge_border"]}" stroke-width="0.8"/>')
            svg.append(f'<text x="{x:.1f}" y="{H-13}" fill="{badge_color}" font-family="JetBrains Mono, monospace" font-size="10" font-weight="bold" text-anchor="middle">{lbl}</text>')

    # 3. Latitude Parallels
    parallels = [
        (0.0, 'EQUATOR 0°', pal['equator'], 1.4, ''),
        (23.44, 'TROPIC OF CANCER 23°26′ N', pal['grid'], 1.0, 'stroke-dasharray="4,4"'),
        (-23.44, 'TROPIC OF CAPRICORN 23°26′ S', pal['grid'], 1.0, 'stroke-dasharray="4,4"'),
        (66.56, 'ARCTIC CIRCLE 66°33′ N', pal['grid'], 0.8, 'stroke-dasharray="2,4"'),
        (-66.56, 'ANTARCTIC CIRCLE 66°33′ S', pal['grid'], 0.8, 'stroke-dasharray="2,4"'),
        (15.0, '', pal['grid_sub'], 0.6, ''),
        (-15.0, '', pal['grid_sub'], 0.6, ''),
        (30.0, '', pal['grid_sub'], 0.6, ''),
        (-30.0, '', pal['grid_sub'], 0.6, ''),
        (45.0, '', pal['grid_sub'], 0.6, ''),
        (-45.0, '', pal['grid_sub'], 0.6, ''),
        (60.0, '', pal['grid_sub'], 0.6, ''),
        (-60.0, '', pal['grid_sub'], 0.6, ''),
        (75.0, '', pal['grid_sub'], 0.6, ''),
        (-75.0, '', pal['grid_sub'], 0.6, ''),
    ]
    
    for lat, lbl, stroke_col, stroke_w, dash in parallels:
        _, y = proj(0, lat)
        svg.append(f'<line x1="0" y1="{y:.1f}" x2="{W}" y2="{y:.1f}" stroke="{stroke_col}" stroke-width="{stroke_w}" {dash}/>')
        if lbl:
            svg.append(f'<text x="24" y="{y - 5:.1f}" fill="{stroke_col}" font-family="Cinzel, Georgia, serif" font-size="9" letter-spacing="1.5" opacity="0.85">{lbl}</text>')
            svg.append(f'<text x="{W - 24}" y="{y - 5:.1f}" fill="{stroke_col}" font-family="Cinzel, Georgia, serif" font-size="9" letter-spacing="1.5" text-anchor="end" opacity="0.85">{lbl}</text>')

    # 4. Ocean Typography
    for oc in ocean_labels:
        svg.append(f'<text x="{oc["x"]}" y="{oc["y"]}" fill="{pal["ocean_text"]}" font-family="Cinzel, Georgia, serif" font-size="{oc["size"]}" font-style="italic" letter-spacing="4" text-anchor="middle">{oc["name"]}</text>')

    # 5. Landmass Country Polygons (Razor-sharp dual stroke: subtle dark boundary + crisp sharp inner border)
    svg.append('<g id="countries">')
    for c in countries:
        # Land fill + sharp border
        svg.append(f'<path d="{c["path"]}" fill="{pal["land"]}" stroke="{pal["border"]}" stroke-width="0.85" stroke-linejoin="round"/>')
    svg.append('</g>')

    # 6. Country Names Typography
    svg.append('<g id="country_labels">')
    for c in countries:
        cname = c['name']
        if cname in label_overrides:
            info = label_overrides[cname]
            cx, cy, sz = info['cx'], info['cy'], info['size']
            name_text = info['name']
            svg.append(f'<text x="{cx}" y="{cy}" fill="{pal["text_major"]}" font-family="Cinzel, Georgia, serif" font-size="{sz}" font-weight="bold" letter-spacing="1.2" text-anchor="middle" filter="url(#glow)">{name_text}</text>')
    svg.append('</g>')

    # 7. Authentic Technical Cartographer's Legend / Scale Bar (Bottom Left)
    legend_x, legend_y = 60, H - 70
    svg.append(f'<g transform="translate({legend_x}, {legend_y})">')
    svg.append(f'<text x="0" y="0" fill="{pal["text_minor"]}" font-family="Cinzel, Georgia, serif" font-size="11" font-weight="bold" letter-spacing="1">SCALE 1:85,000,000 AT 0°</text>')
    svg.append(f'<text x="0" y="16" fill="{pal["text_minor"]}" font-family="Cinzel, Georgia, serif" font-size="9" letter-spacing="1">MILLER CYLINDRICAL PROJECTION • TRUE UTC MERIDIAN GRID</text>')
    # 500-mile / 1000-km scale ticks
    svg.append(f'<line x1="0" y1="26" x2="200" y2="26" stroke="{pal["border_glow"]}" stroke-width="1.2"/>')
    svg.append(f'<line x1="0" y1="22" x2="0" y2="30" stroke="{pal["border_glow"]}" stroke-width="1.2"/>')
    svg.append(f'<line x1="100" y1="23" x2="100" y2="29" stroke="{pal["border_glow"]}" stroke-width="1"/>')
    svg.append(f'<line x1="200" y1="22" x2="200" y2="30" stroke="{pal["border_glow"]}" stroke-width="1.2"/>')
    svg.append(f'<text x="0" y="40" fill="{pal["text_minor"]}" font-family="JetBrains Mono, monospace" font-size="8">0</text>')
    svg.append(f'<text x="100" y="40" fill="{pal["text_minor"]}" font-family="JetBrains Mono, monospace" font-size="8" text-anchor="middle">1000 km</text>')
    svg.append(f'<text x="200" y="40" fill="{pal["text_minor"]}" font-family="JetBrains Mono, monospace" font-size="8" text-anchor="end">2000 km</text>')
    svg.append('</g>')

    # 8. Compass Rose Watermark (Bottom Right)
    cr_x, cr_y = W - 140, H - 90
    svg.append(f'<g transform="translate({cr_x}, {cr_y})">')
    # Compass rings
    svg.append(f'<circle cx="0" cy="0" r="32" fill="none" stroke="{pal["grid"]}" stroke-width="1"/>')
    svg.append(f'<circle cx="0" cy="0" r="30" fill="none" stroke="{pal["grid"]}" stroke-width="0.5" stroke-dasharray="2,3"/>')
    svg.append(f'<circle cx="0" cy="0" r="2" fill="{pal["border_glow"]}"/>')
    # 4 Main Points
    svg.append(f'<polygon points="0,-36 4,-8 0,0" fill="{pal["border_glow"]}"/>')
    svg.append(f'<polygon points="0,-36 -4,-8 0,0" fill="{pal["border"]}"/>')
    svg.append(f'<polygon points="0,36 4,8 0,0" fill="{pal["border"]}"/>')
    svg.append(f'<polygon points="0,36 -4,8 0,0" fill="{pal["border_glow"]}"/>')
    svg.append(f'<polygon points="36,0 8,4 0,0" fill="{pal["border_glow"]}"/>')
    svg.append(f'<polygon points="36,0 8,-4 0,0" fill="{pal["border"]}"/>')
    svg.append(f'<polygon points="-36,0 -8,4 0,0" fill="{pal["border"]}"/>')
    svg.append(f'<polygon points="-36,0 -8,-4 0,0" fill="{pal["border_glow"]}"/>')
    svg.append(f'<text x="0" y="-40" fill="{pal["border_glow"]}" font-family="Cinzel, Georgia, serif" font-size="9" font-weight="bold" text-anchor="middle">N</text>')
    svg.append('</g>')

    svg.append('</svg>')
    
    out_path = f'shell/assets/maps/world_vector_{theme_name}.svg'
    with open(out_path, 'w') as f:
        f.write('\n'.join(svg))
    print(f'Generated {out_path} ({len(svg)} lines, {os.path.getsize(out_path)/1024:.1f} KB)')

print('All 5 vector map themes generated successfully!')
