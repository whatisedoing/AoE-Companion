# AoE Companion

Personal Age of Empires II helper: step-by-step build orders with a timer, a build editor, and a shortcut to aoe2insights stats.

## What it does
- Build orders laid out by villager number, age by age
- Timer that follows along with the current step
- Editor for adding and changing builds
- Unit suggestions based on the enemy civ or army type
- **My Stats** opens the aoe2insights profile (stats are not pulled into the app)
- *Generate a Build* is on the home screen but not built yet

## Files
| File | What it is |
|---|---|
| `index.html` | The whole app: styles, screens, starter builds and logic |
| `sw.js` | Offline fallback (always tries the network first) |
| `manifest.json` | Name and icons for "Add to Home screen" |
| `icon-192.png`, `icon-512.png`, `apple-touch-icon.png` | App icons |

## Finding your way around `index.html`
Search for these comment headings: `tiny helpers`, `enemy civs`, `build data`, `screens`, `timer`, `router`.

## Backend
- Database setup is saved in [`supabase/`](supabase/)
- Supabase project: **My Apps** (`wupafyrlpzxbvhpvpfvg`), shared with the other personal apps
- Tables: `aoe_build_orders`, `aoe_settings`
- The project URL and publishable key are near the top of the script in `index.html`

## Updating
Upload the changed files to `main`; GitHub Pages republishes on its own. Bump `APP_VERSION` in `index.html` with each new build.
