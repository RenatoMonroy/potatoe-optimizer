# PotatoeOptimizer

PotatoeOptimizer is a World of Warcraft addon that dynamically applies graphics and interface settings for different types of content, including arenas, battlegrounds, delves, dungeons, raids, cities, and the open world.

## Features

- Presets for performance, balanced visuals, city, and custom configurations
- Automatic content detection and CVar switching
- Adaptive performance adjustments on retail
- Automatic spell queue, render-scale, view-distance, and loading-screen optimizations
- Saved settings backup and uninstall restoration
- Combat-safe CVar writes and external CVar change handling
- Settings panel, onboarding, diagnostic tools, and preset information
- Optimization profiles and slash-command controls

## Commands

- `/popt` — open the settings menu
- `/poptimizer` — alternative settings command
- `/popt help` — list available commands
- `/popt <preset>` — temporarily apply a preset such as `low`, `high`, `uber`, `city quality`, or `custom 1`
- `/popt defrag` — run GPU memory defragmentation
- `/popt debug` — toggle diagnostic chat output
- `/popt defaults` — restore addon defaults

## Development

This addon uses `InterfacePanelLib` for its Blizzard settings-panel integration. The library is included at `src/Libs/InterfacePanelLib-1.0.lua` and declared as an optional dependency in `src/PotatoeOptimizer.toc`.

The source is organized as follows:

- `src/Core/` — namespace, constants, utilities, and slash commands
- `src/Data/` — presets, CVar definitions, content types, and profile data
- `src/Logic/` — CVar application, backup, event handling, adaptive performance, and content detection
- `src/UI/` — settings panels, widgets, onboarding, dialogs, and Blizzard UI overrides
- `src/Libs/` — bundled library dependencies

To run it locally, copy the contents of `src/` into a folder named `PotatoeOptimizer` in your World of Warcraft `_retail_/Interface/AddOns` directory, or under the corresponding Classic client directory. Keep the `.toc` file and folder structure at the root of the addon folder.

The release workflow packages the contents of `src/` as `PotatoeOptimizer.zip` when a `v*` tag is pushed.

The Spanish usage guide is available in [`docs/index.html`](docs/index.html).

PotatoeOptimizer is licensed under the MIT License and is a fork of the Hyperframe addon.
