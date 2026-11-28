# Felt That branding (from Genspark)

## What you have

- **App icon:** dark base, orange concentric “radius” rings, house at center, waveform break on the ring — matches *places you watch* + *seismic awareness*.
- **Wordmark lockup:** “Felt” orange / “That” neutral — works on dark and light.

## App icon (installed)

| File | Role |
|------|------|
| `AppIcon.appiconset/AppIcon-1024-light.png` | Default icon (light home screen) |
| `AppIcon.appiconset/AppIcon-1024-dark.png` | **Dark** appearance variant |

Rebuild and run to see the icon on the simulator home screen. For **App Store upload**, if validation complains about alpha, re-export opaque PNGs (no transparency).

## Re-export checklist

1. Square artwork only — **no** gray card or captions.
2. **1024×1024 PNG**, sRGB.
3. Replace the two files above and keep `Contents.json` in sync.

## Optional assets

| Asset | Use |
|-------|-----|
| Icon only | App Icon, push notification (if you add later) |
| Horizontal lockup (dark) | App Store screenshots, marketing site |
| Horizontal lockup (light) | Email, README hero |

## App UI alignment

- **Accent:** `AccentColor` in Assets is tuned to logo orange (~#FF7300).
- **SF Symbols:** `point.3.connected.trianglepath.dotted` (Nearby tab) is in the same “ripple / network” family as the icon rings.

## Do not ship

Screenshots that include presentation frames or metadata text — use those for decks only, not `AppIcon.appiconset`.