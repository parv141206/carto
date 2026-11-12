#!/usr/bin/env python3
"""
Generate minimal, seamless fine drafting paper textures for CARTO
Generates homogeneous, clean micro-fiber paper tooth with zero blotches,
zero stains, and mathematically seamless periodic boundary conditions.
"""
import os
import numpy as np
from PIL import Image

def generate():
    out_dir = os.path.dirname(os.path.abspath(__file__))
    size = 1024
    seed = 777
    np.random.seed(seed)
    
    fx = np.fft.fftfreq(size)
    fy = np.fft.fftfreq(size)
    FX, FY = np.meshgrid(fx, fy)
    dist = np.sqrt(FX**2 + FY**2)
    dist[0, 0] = 1.0

    # Low frequency cutoff: zero power below 0.04 (no blotches > 25px)
    f_min = 0.04
    f_max = 0.45

    white_noise = np.random.normal(0, 1, (size, size)) + 1j * np.random.normal(0, 1, (size, size))
    envelope = np.zeros_like(dist)
    mask = (dist >= f_min) & (dist <= f_max)
    envelope[mask] = (1.0 / (dist[mask] ** 0.6))

    low_taper = np.clip((dist - f_min) / (f_min * 1.5), 0, 1)
    high_taper = np.clip((f_max - dist) / (f_max * 0.2), 0, 1)
    filter_h = envelope * low_taper * high_taper
    filter_h[0, 0] = 0.0

    # Organic subtle fiber direction
    angle = np.arctan2(FY, FX)
    filter_h *= (1.0 + 0.18 * np.cos(2 * angle + 0.4))

    field = np.fft.ifft2(white_noise * filter_h).real

    # High frequency micro tooth
    fine_noise = np.random.normal(0, 1, (size, size)) + 1j * np.random.normal(0, 1, (size, size))
    fine_mask = (dist >= 0.15) & (dist <= 0.49)
    fine_filter = np.zeros_like(dist)
    fine_filter[fine_mask] = 1.0
    fine_field = np.fft.ifft2(fine_noise * fine_filter).real

    combined = (field / (field.std() + 1e-6)) + 0.5 * (fine_field / (fine_field.std() + 1e-6))
    norm = combined / (combined.std() + 1e-6)

    # 1. LIGHT MODE: Smooth minimal warm drafting vellum
    light_r = np.clip(239 + norm * 3.8, 0, 255)
    light_g = np.clip(230 + norm * 3.4, 0, 255)
    light_b = np.clip(210 + norm * 2.8, 0, 255)
    light_img = np.stack([light_r, light_g, light_b], axis=-1).astype(np.uint8)
    Image.fromarray(light_img).save(os.path.join(out_dir, 'parchment_light.png'))

    # 2. DARK MODE: Smooth minimal charcoal drafting vellum
    dark_r = np.clip(31 + norm * 3.0, 0, 255)
    dark_g = np.clip(27 + norm * 2.5, 0, 255)
    dark_b = np.clip(22 + norm * 2.0, 0, 255)
    dark_img = np.stack([dark_r, dark_g, dark_b], axis=-1).astype(np.uint8)
    Image.fromarray(dark_img).save(os.path.join(out_dir, 'parchment_dark.png'))

    print("Successfully generated minimal parchment_light.png and parchment_dark.png")

if __name__ == "__main__":
    generate()
