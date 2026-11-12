# CARTO (Cartographer's Table) — AGENTS.MD

> **Purpose**: This file serves as the definitive reference manual and alignment guide for all AI agents, developers, and tools working on the **Carto** Hyprland rice. Any agent entering this workspace MUST read and adhere strictly to the guidelines and rules outlined here.

---

## 1. Project Vision & Identity

**Carto** is a bespoke, high-performance, immersive desktop environment for **Arch Linux** built on **Hyprland** and **Quickshell (Qt 6 / QML)**. 

The aesthetic concept is a **Cartographer's / Navigator's Drafting Table**:
- The screen is enclosed by a continuous textured drafting frame of configurable thickness $x$.
- The central workspace is treated as an engineering / navigation chart ruled into a strict mathematical grid of $a \times b$ cells.
- Pop-out panels (drawers) for system controls (WiFi, Bluetooth, audio, power, etc.) **strictly follow the grid boundaries**, snapping to integer multiples of grid cells without arbitrary floating or cutoffs.
- The UI features tactile cartographic details: procedural ruler ticks with coordinates, compass roses, 9-slice ornamental borders, subtle parchment/roughness textures, and authentic drafting typography.

---

## 2. Hardware Profile & Critical Safeguards

### Hardware Specifications
- **Display**: Primary panel is **1920 × 1080** @ **120 Hz** (supports dynamic refresh rate scaling for power-saving modes).
- **Dual GPU Hybrid Configuration**:
  - **iGPU**: Intel Raptor Lake-S UHD Graphics (`i915` kernel driver).
  - **dGPU**: NVIDIA GeForce RTX 3050 Laptop GPU (`nvidia` proprietary driver).

### ⚠️ STRICT NON-NEGOTIABLE HARDWARE RULES ⚠️
1. **DO NOT TOUCH, REINSTALL, OR RECONFIGURE NVIDIA DRIVERS OR PACKAGES**:
   - The NVIDIA setup on this Arch machine is fragile and configured for hybrid graphics.
   - Hyprland and Quickshell **MUST** run on the **Intel iGPU** (`/dev/dri/card...` via `i915`).
   - The NVIDIA dGPU is reserved **EXCLUSIVELY** for on-demand offload using `prime-run <command>`.
   - Never run commands like `pacman -S nvidia*` or modify `/etc/X11/xorg.conf.d` or `/etc/modprobe.d/` unless explicitly instructed by the user.
2. **DO NOT NUKE GNOME**:
   - The user currently operates GNOME alongside Hyprland.
   - Do NOT remove GNOME packages or uninstall the display manager.
3. **READ-ONLY HARDWARE INSPECTION**:
   - Always verify hardware state and system interfaces using safe query commands (`cat /sys/...`, `ip link`, `bluetoothctl show`, `wpctl status`).

---

## 3. Technology Stack & Architecture

| Component | Technology | Rationale |
| :--- | :--- | :--- |
| **Compositor** | Hyprland (Wayland) | State-of-the-art Wayland tiling compositor, smooth gestures, extensive IPC. |
| **Shell & Frame UI** | **Quickshell (Qt 6 / QML)** | Hardware-accelerated GPU scene graph (60/120 FPS), unified 4-sided frame, native Hyprland IPC, procedural canvas drawing, custom GLSL shaders for textures. |
| **Wallpaper & Canvas** | `hyprpaper` / Quickshell Canvas | Seamless background paper texture with drafting grid lines. |
| **Audio & Media** | PipeWire + WirePlumber + MPRIS | System volume, microphone access detection, media control. |
| **Networking** | NetworkManager (`nmcli` / DBus) | WiFi scanning, active connections, signal strength. |
| **Bluetooth** | BlueZ (DBus / `bluetoothctl`) | Device pairing, connection state, battery reporting. |
| **Power & Hardware** | `power-profiles-daemon`, `upower`, `brightnessctl` | 120Hz/60Hz toggle, brightness, battery metrics. |
| **Notifications** | Quickshell Notification Server | In-frame notification ticker and slide-out log drawer. |
| **Settings Storage** | JSON / TOML (`~/.config/carto/config.json`) | Single source of truth with hot-reloading. |

---

## 4. Grid System & Coordinate Mathematics

### The Outer Frame
- The frame borders all 4 edges of the monitor with uniform thickness $x$ (default: `36px` to `48px`, user-configurable).
- Four corners form exact $x \times x$ squares:
  - **Top-Left**: Arch Linux seal (Launcher / App Drawer trigger).
  - **Top-Right**: Power seal (Power off, Reboot, Suspend, Lock, Logout).
  - **Bottom-Left**: Carto Master Settings trigger.
  - **Bottom-Right**: Theme Quick-Selector trigger.

### The Central Workspace ($a \times b$)
- Screen Resolution: $W = 1920$, $H = 1080$.
- Inner Viewport Dimensions:
  $$W_{\text{inner}} = W - 2x$$
  $$H_{\text{inner}} = H - 2x$$
- **Grid Ratio**: $a = 16$ columns, $b = 9$ rows.
- Single Cell Dimensions:
  $$w_{\text{cell}} = \frac{W_{\text{inner}}}{16}, \quad h_{\text{cell}} = \frac{H_{\text{inner}}}{9}$$
  *(For $x = 40\text{px}$, $W_{\text{inner}} = 1840$, $H_{\text{inner}} = 1000 \implies w_{\text{cell}} = 115\text{px}, h_{\text{cell}} = 111.1\text{px}$)*.
- **Micro-Grid Subdivisions**:
  - Each macro cell is subdivided into a $4 \times 4$ or $5 \times 5$ faint drafting grid (millimeter lines) for background paper texture.

### Grid-Following Flyout Panels
When a frame control is clicked, the panel opens into the viewport adhering to the following rules:
- **Snap to Integer Cells**: A panel's width must equal $k_{\text{cols}} \times w_{\text{cell}}$ and height must equal $k_{\text{rows}} \times h_{\text{cell}}$.
- **No Line Splitting**: A panel must never cross through the middle of a grid cell; it terminates flush against a grid division line.
- **Example Snapping Presets**:
  - **WiFi / Network Panel**: 3 columns wide ($3 \times w_{\text{cell}}$) $\times$ 5 rows tall ($5 \times h_{\text{cell}}$), anchored to the right margin.
  - **Bluetooth Panel**: 3 columns wide $\times$ 4 rows tall, anchored to the right margin.
  - **Media Detail Panel**: 4 columns wide $\times$ 3 rows tall, anchored below top bar.
  - **Notification Center**: 4 columns wide $\times$ 5 rows tall, anchored above bottom bar.

---

## 5. Theming Principles & Rules

### Theme A (Default): Antique Nautical / Maritime Cartographer
- Inspired by 17th-century navigational charts, Mercator projections, and brass instruments.
- Visual elements: Compass roses, latitude/longitude degree ticks, brass rivets, ink hatching.
- **Light Mode (Default)**:
  - Paper base: Warm ivory / aged parchment (`#F4EBD0` / `#EBDCB9`).
  - Ink & Lines: Iron gall sepia / deep walnut (`#2B2118` / `#4A3B32`).
  - Accents: Burnished brass / antique gold (`#C89B3C`), nautical indigo (`#2C4A5E`), cinnabar red (`#A83232`).
- **Dark Mode**:
  - Paper base: Charcoal burnt vellum / night sea canvas (`#181512` / `#221E1A`).
  - Ink & Lines: Pale bone / parchment dust (`#D8CEB9` / `#A89F8D`).
  - Accents: Polished bronze (`#E5A93C`), deep sea teal (`#3A6B7C`), muted crimson (`#C24D4D`).

### Mandatory Theming Rule: Light & Dark For ALL Themes
Every theme created for Carto (e.g., Theme A: Antique Nautical, Theme B: Engineering Blueprint, Theme C: Alchemist Grimoire) **MUST provide both a Light and a Dark mode variant**.

---

## 6. Project Structure Overview

```
/home/parv/projects/carto/
├── plan.png                  # Original user architectural sketch
├── AGENTS.md                 # Agent alignment, rules, hardware limits (this file)
├── DESIGN_SPEC.md            # Comprehensive UI/UX & technical specification
├── config/                   # Default configuration templates
│   ├── config.default.json   # Base configuration (x, a, b, fonts, themes)
│   └── themes/               # Theme definition files (light & dark for each)
│       ├── nautical.json     # Antique Maritime (Light & Dark)
│       ├── blueprint.json    # Engineering Blueprint (Light & Dark)
│       └── grimoire.json     # Alchemist Grimoire (Light & Dark)
├── shell/                    # Quickshell Qt6/QML implementation
│   ├── shell.qml             # Root entrypoint
│   ├── frame/                # The 4-sided frame & 4 cornerstones
│   ├── panels/               # Grid-following flyout drawers (WiFi, BT, etc.)
│   ├── widgets/              # Reusable UI widgets (sliders, toggles, tickers)
│   └── shaders/              # Custom noise/parchment GLSL shaders
└── settings/                 # Master Settings GUI application
```

---

## 7. Protocol for Future Agent Actions

When invoked on this project:
1. **Never alter hardware drivers or packages (especially NVIDIA).**
2. **Consult `AGENTS.md` and `DESIGN_SPEC.md` before generating or modifying any code.**
3. **Maintain strict compliance with the $a \times b$ grid and thickness $x$ math.**
4. **Always test QML syntax and shell components in an isolated test environment without disrupting the user's active GNOME session.**
