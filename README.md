# Hex-Binds

**Release 1.0.0 | Developed by JustJason Designs**

A lightweight, customizable command radial menu for FiveM. Hex-Binds gives players quick access to their favorite commands without repeatedly opening chat or interrupting movement. Designed for everyday roleplay, emotes, emergency services, supernatural abilities and more.

## Release status

Stable public release. Hex-Binds has been tested in-game with excellent results, as reported by its developer. The resource has undergone iterative development, performance optimization and compatibility fixes.

## Features

- 12 customizable slots per radial page; up to 50 pages (600 bindings) per character by default.
- 93 bundled SVG icons with individual color customization, thumbnail dropdown and live preview.
- Optional custom command labels and page names.
- Three selection methods: left-click, E or release of the radial key while hovering.
- Walk, sprint and jump while the radial is open; combat and camera controls are suppressed.
- Character-specific profiles with automatic QBCore detection; standalone mode also supported.
- Persistent local storage, customizable activation key and dark tie-dye interface.
- No database, external image hosting or required framework dependencies.

## Installation

1. Place the `hex-binds` folder in your server's resources directory.
2. Add `ensure hex-binds` to `server.cfg`. If using QBCore, start `qb-core` first.
3. Restart the server or run `refresh` followed by `ensure hex-binds` in the server console.

## Controls

| Control | Action |
| --- | --- |
| `/hexbinds` | Open the binding editor |
| Hold middle mouse (press scroll wheel) | Open radial menu |
| Left-click or E | Execute hovered command |
| Release activation key over a populated slot | Execute and close |
| Release elsewhere | Close without executing |
| Q | Cycle to next page |
| Escape | Cancel radial without executing |
| WASD / Shift / Space | Move / sprint / jump |
| Backspace (when not typing) | Close binding editor |

Change the activation key under Settings > Key Bindings > FiveM > Hex-Binds.

## Customization

Open `/hexbinds`, select a page and assign commands, including optional arguments, to its slots. Add an optional label, choose an icon or No icon, and customize its color. The Default button restores the icon's original color. Leave a command blank to clear a slot. Add, rename or remove pages as desired, then save. New pages are unnamed by default. Page removal is committed on save.

## Configuration

| Setting | Default | Purpose |
| --- | --- | --- |
| `Config.DefaultKey` | `MOUSE_MIDDLE` | Default activation key |
| `Config.DefaultMapper` | `MOUSE_BUTTON` | Input mapper |
| `Config.EditorCommand` | `hexbinds` | Editor command |
| `Config.CloseAfterSelection` | `false` | Close after E/click selection |
| `Config.CharacterProvider` | `auto` | Auto-detect QBCore, or use `qbcore` / `standalone` |
| `Config.QBCoreResource` | `qb-core` | QBCore resource name |
| `Config.MaxPages` | `50` | Maximum pages per profile |

Commands that open their own NUI may conflict with radial focus. Enable `CloseAfterSelection` if needed; this applies to all slots.

## Storage and compatibility

Bindings are saved in client resource KVP storage. With QBCore, each character has an independent profile identified by citizenid. Standalone mode uses a shared local player profile. Other character frameworks require an identity adapter. Profiles persist across sessions but do not synchronize across computers. New characters start empty; older standalone bindings are not automatically copied into character profiles. Existing single-page saves migrate to the first page on save.

Commands execute as the local player and do not bypass permissions. There are no built-in health restrictions. Release selection avoids repeating a command already selected during the same hover. QBCore player load/unload events are registered for network compatibility.

## Performance

Hex-Binds is client-side and designed for minimal overhead. It uses cached framework references, event-driven character switching, throttled identity checks while open, reusable control lists, cached radial pages and hover updates only on segment entry/exit. UI caches are released on close; icon dropdown options are built only when opened. There are no continuous idle processing loops or recurring server requests. Actual resmon and NUI performance depend on the client and server environment; no numerical benchmark is claimed.

## Support

When reporting an issue, include your framework, resource version, reproduction steps and any relevant F8 console errors.

Developed by **JustJason Designs**.
