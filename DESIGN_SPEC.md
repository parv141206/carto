# CARTO (Cartographer's Table) — Comprehensive Design Specification

## 1. Architectural Overview & Philosophy

The **Carto** desktop interface transforms the computer screen into a tactile, living cartographer's drafting table. 
The system replaces conventional floating toolbars with an integrated, architectural boundary frame and an internal coordinate projection plane.

```
+---------------------------------------------------------------------------------------+
| [ARCH LOGO] | Brightness & Vol | Date/Time + MPRIS Player | HW Stats + Privacy | [POWER] |
|-------------+------------------------------------------------------------------+-------|
| Workspaces  |                                                                  | WiFi  |
| Window Title|                                                                  |-------|
|             |                                                                  | Blue- |
| Docked Apps |                     CENTRAL WORKSPACE                            | tooth |
|             |                  (Strict 16 x 9 Grid)                            |-------|
|             |                                                                  | Utils |
|             |                                                                  | Clip/ |
|             |                                                                  | Rec/  |
|             |                                                                  | DND   |
|-------------+------------------------------------------------------------------+-------|
| [SETTINGS]  |                      NOTIFICATIONS TICKER                        | [THEME|
+---------------------------------------------------------------------------------------+
```

---

## 2. Frame Geometry & Cornerstones

The frame borders all four sides of the display with uniform thickness **$x$** (default: `40px`, range: `32px` – `56px`).
The four corners of the display form reserved square modules of size $x \times x$:

### 2.1 The Four Cornerstones ($x \times x$)
1. **Top-Left (Arch Linux Cartographic Seal)**:
   - Visual: Stylized vector Arch Linux emblem rendered like an antique wax seal or surveyor's crest.
   - Behavior:
     - Left-click: Toggles the Application Launcher (grid-snapped overlay drawer).
     - Right-click: Quick Terminal spawn.
2. **Top-Right (Power & System Seal)**:
   - Visual: Astrolabe / power icon.
   - Behavior:
     - Left-click: Opens the Cartographer's Power Modal (Lock, Suspend, Hibernate, Reboot, Shutdown).
3. **Bottom-Left (Settings Seal)**:
   - Visual: Drafting compass / calipers icon.
   - Behavior:
     - Left-click: Launches the Carto Master Settings application.
4. **Bottom-Right (Theme Selector Seal)**:
   - Visual: Sun/Moon dial or palette crest.
   - Behavior:
     - Left-click: Cycles Light/Dark mode for the current theme.
     - Right-click: Pops up the Theme Switcher drawer (Antique Nautical, Blueprint, Grimoire).

---

## 3. Frame Edge Modules (Thickness $x$)

### 3.1 Top Bar
- **Brightness & Volume Controls**:
  - Compact inline indicator with subtle tactile scrub bar or scroll-wheel support.
  - Left-click opens precise slider flyout.
- **Date, Time & MPRIS Media Player**:
  - Displays astronomical/standard clock (e.g. `11:42 • Wed 11 Nov`).
  - Active media information: Artist, Track title, play/pause toggle, previous/next buttons, and a tactile progress scrub line embedded in the top ruler groove.
- **Hardware Stats & Privacy Access**:
  - CPU usage, RAM allocation, and battery level / charging state.
  - **Privacy Ticker**: Real-time indicators that glow/ink-stamp when the microphone or camera is actively accessed by any process (monitoring via PipeWire/ALSA).

### 3.2 Left Bar
- **Hyprland Workspaces**:
  - Workspaces enumerated as roman numerals or clean surveyor digits (`I`, `II`, `III`, `IV` or `1`, `2`, `3`...).
  - Active workspace highlighted with an ink-stamp or brass ring indicator.
  - Hover / scroll switches workspaces.
- **Active Window Title**:
  - Text-clipped label displaying current focused window class and title.
- **Docked Applications**:
  - Vertical array of frequently used or pinned apps (terminal, browser, editor, file manager).
  - Subtle ink-indent on click.

### 3.3 Right Bar
- **WiFi Controls**:
  - Status glyph: Connected SSID + signal strength waves, or disconnected state.
  - Left-click: Slides out the **Network Drawer** (following grid).
- **Bluetooth Controls**:
  - Status glyph: Active connected device name / battery percentage or idle state.
  - Left-click: Slides out the **Bluetooth Drawer** (following grid).
- **System Utilities**:
  - **Clipboard Manager button**: Quick history viewer.
  - **Screenshot button**: Region capture / full screen capture.
  - **Screen Recording button**: Start/stop wf-recorder with active recording pulse.
  - **Power Mode Profile**: Performance / Balanced / Power Saver (with 120Hz $\leftrightarrow$ 60Hz dynamic refresh switching).
  - **Do Not Disturb (DND)**: Toggles notification silencer.

### 3.4 Bottom Bar
- **Notification Ticker**:
  - Displays the most recent notification in a parchment ribbon style.
  - Left-click: Expands the full **Notification Center Drawer** upward into the grid.
  - Middle-click: Clears recent notification.

---

## 4. Grid System & Animation Specification

### 4.1 Coordinate Mathematics
For a 1920 $\times$ 1080 display with frame thickness $x = 40\text{px}$:
- Inner Width $W_{\text{inner}} = 1920 - (2 \times 40) = 1840\text{px}$.
- Inner Height $H_{\text{inner}} = 1080 - (2 \times 40) = 1000\text{px}$.
- Number of columns: $a = 16$.
- Number of rows: $b = 9$.
- Column width: $w_{\text{cell}} = 1840 / 16 = 115\text{px}$.
- Row height: $h_{\text{cell}} = 1000 / 9 \approx 111.11\text{px}$.

### 4.2 Strict Grid-Snapping Drawer Mechanics
Every pop-up panel MUST be sized as integer multiples of $(w_{\text{cell}}, h_{\text{cell}})$:

| Panel | Columns ($k_{\text{cols}}$) | Rows ($k_{\text{rows}}$) | Pixel Size ($W \times H$) | Anchor Edge |
| :--- | :--- | :--- | :--- | :--- |
| **WiFi / Network** | 3 | 5 | $345\text{px} \times 555.5\text{px}$ | Right Bar |
| **Bluetooth** | 3 | 4 | $345\text{px} \times 444.4\text{px}$ | Right Bar |
| **Utilities / Clipboard** | 4 | 6 | $460\text{px} \times 666.6\text{px}$ | Right Bar |
| **Audio & Media Mixer** | 4 | 3 | $460\text{px} \times 333.3\text{px}$ | Top Bar |
| **Notification Center** | 4 | 5 | $460\text{px} \times 555.5\text{px}$ | Bottom Bar |
| **Power Menu Modal** | 4 | 3 | $460\text{px} \times 333.3\text{px}$ | Centered |
| **App Launcher** | 5 | 7 | $575\text{px} \times 777.7\text{px}$ | Left Bar |

### 4.3 Animation Curve & Timing
- **Duration**: `220ms` – `280ms` (snappy, responsive, never sluggish).
- **Easing Curve**: `Easing.OutCubic` or `Easing.OutQuart` (smooth physical inertia).
- **Visual Behavior**: The panel slides in along its anchoring axis while subtly fading in (`opacity: 0.0` $\to$ `1.0`). The outer border locks onto the exact grid coordinate line.

---

## 5. Visual Aesthetics, Textures & Ruler Calibration

### 5.1 Calibrated Ruler Ticks
Along the inner border of the frame, Quickshell draws procedural calibration ticks:
- **Minor Ticks**: Every 10 pixels, 3px tick depth.
- **Medium Ticks**: Every 50 pixels, 6px tick depth.
- **Major Ticks**: Every 100 pixels, 10px tick depth, stamped with numerical coordinates (e.g., `0`, `100`, `200`... or latitude/longitude minutes).

### 5.2 Textures & Roughness
- **Parchment Fiber**: Procedural simplex noise or seamless fiber grain image applied with soft-light blending.
- **Aging & Wear**: Subtle edge vignetting to give the impression of an authentic parchment document pinned to a ship's charting table.
- **Grid Lines**: Rendered at $1\text{px}$ width with faint opacity ($15\% - 20\%$) across the desktop background.

---

## 6. Complete Theme Palettes (Light & Dark Mandatory)

### Theme 1: Antique Nautical / Maritime (Default)
*Vibe: 17th-century East India navigation chart, brass astrolabes, hand-drawn ink.*

| Element | Light Mode (Default) | Dark Mode |
| :--- | :--- | :--- |
| **Paper Canvas** | `#F5EEDB` (Aged Ivory) | `#191613` (Burnt Vellum) |
| **Frame Surface** | `#EADFBE` (Antique Parchment) | `#231F1A` (Dark Leatherwood) |
| **Primary Ink** | `#261C14` (Iron Gall Walnut) | `#E2D7C3` (Parchment Bone) |
| **Secondary Ink** | `#5C4D3C` (Faded Sepia) | `#9B8E7D` (Muted Ash) |
| **Grid Lines** | `rgba(92, 77, 60, 0.18)` | `rgba(226, 215, 195, 0.12)` |
| **Accent Brass** | `#C59235` (Burnished Gold) | `#D8A243` (Polished Brass) |
| **Accent Nautical** | `#2A4B63` (Oceanic Indigo) | `#44708E` (Sea Spray Blue) |
| **Warning / Alert** | `#9E2A2B` (Cinnabar Wax) | `#C44546` (Signal Crimson) |

---

### Theme 2: Architectural Blueprint
*Vibe: Cyanotype engineering drafting paper, millimeter grids, precision instruments.*

| Element | Light Mode | Dark Mode |
| :--- | :--- | :--- |
| **Paper Canvas** | `#EBF2F7` (Drafting Vellum) | `#0B192C` (Deep Prussian Blue) |
| **Frame Surface** | `#DDE7F0` (Steel Parchment) | `#112239` (Navy Blueprint) |
| **Primary Ink** | `#1A324B` (Drafting Ink) | `#E0F2FE` (Pure White Line) |
| **Secondary Ink** | `#4A6B8A` (Technical Blue) | `#7DD3FC` (Cyan Measurement) |
| **Grid Lines** | `rgba(26, 50, 75, 0.15)` | `rgba(125, 211, 252, 0.18)` |
| **Accent Brass** | `#B45309` (Amber Rule) | `#F59E0B` (Technical Orange) |
| **Accent Metric** | `#0284C7` (Engineering Cyan) | `#38BDF8` (Active Cyan) |
| **Warning / Alert** | `#BE123C` (Specification Red) | `#F43F5E` (Fault Rose) |

---

### Theme 3: Alchemist Grimoire
*Vibe: Medieval illuminated manuscript, gold foil, occult astronomical charts.*

| Element | Light Mode | Dark Mode |
| :--- | :--- | :--- |
| **Paper Canvas** | `#F2EAE1` (Monastery Parchment) | `#141017` (Obsidian Charcoal) |
| **Frame Surface** | `#E5D9CE` (Aged Lambskin) | `#1F1924` (Deep Velvet Night) |
| **Primary Ink** | `#2B1D28` (Plum Black) | `#EADDF0` (Silver Leaf) |
| **Secondary Ink** | `#66495E` (Muted Violet) | `#A28FA3` (Star Mist) |
| **Grid Lines** | `rgba(102, 73, 94, 0.16)` | `rgba(234, 221, 240, 0.14)` |
| **Accent Brass** | `#996515` (Alchemical Gold) | `#E6B325` (Illuminated Gold) |
| **Accent Rune** | `#5B2C6F` (Imperial Amethyst) | `#9B59B6` (Mystic Purple) |
| **Warning / Alert** | `#881337` (Dragon Blood) | `#E11D48` (Arcane Ruby) |

---

## 7. Master Settings Engine Specification

The Settings GUI (triggered via the bottom-left calipers seal) controls:
1. **Theme Selection**:
   - Palette choice (Nautical, Blueprint, Grimoire).
   - Mode toggle: **Light Mode $\longleftrightarrow$ Dark Mode**.
2. **Typography**:
   - Display Font: Serif / Calligraphic (e.g., EB Garamond, Cinzel, MedievalSharp).
   - Technical / Monospace Font: Clean drafting mono (e.g., JetBrains Mono, Iosevka, Fira Code).
3. **Geometry & Dimensions**:
   - Frame thickness $x$ slider (32px to 56px).
   - Grid density ($a \times b$ multipliers: 16x9, 24x14, 32x18).
   - Grid line visibility and opacity sliders.
4. **Cursors & Pointers**:
   - Custom crosshair, nautical compass, or drafting pen cursor themes.
5. **Display & Refresh Rate**:
   - 120Hz high-refresh mode vs 60Hz power-saver mode toggle.
6. **Wallpaper & Roughness**:
   - Texture roughness intensity (0.0 to 1.0).
   - Vignette shading toggle.

---

## 8. Hyprland Integration Safeguards

1. **GPU Offload Enforcement**:
   - In `hyprland.conf`:
     ```ini
     # Render strictly on Intel Raptor Lake iGPU
     env = AQ_DRM_DEVICES,/dev/dri/by-path/pci-0000:00:02.0-card
     ```
   - Keep NVIDIA 3050 in sleep/offload until called via `prime-run <app>`.
2. **Exclusive Zone Reservation**:
   - Quickshell frame claims an `exclusive_zone = x` on all 4 monitors edges.
   - Hyprland automatically places all standard tiled windows strictly in the inner $1840 \times 1000$ area.
   - Window gaps are configured to harmonize with grid intervals.
