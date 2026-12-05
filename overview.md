# SKLib

SKLib is a standalone World of Warcraft addon that provides shared UI theme, frame builders, and formatting utilities for Skarlex addons.

## Structure

- `SKLib.toc` declares addon metadata and load order.
- `SKLib.lua` initializes the shared `SKLib` namespace.
- `Core/Theme.lua` defines fonts, typography, spacing, and the shared color palette.
- `Core/UI.lua` provides frame, font, backdrop, button, toggle, slider, and color-picker builders.
- `Core/Utilities.lua` provides number, money, and WoW color-text formatters.
- `Media/Fonts/` contains the interface font and license.
- `Media/Textures/Logo.tga` contains the addon logo used by the addon list.

## API

- `SKLib.Theme` exposes `fonts`, `typography`, `spacing`, `colors`, and `textColors`.
- `SKLib.UI` provides `FrameBuilder`, `FontBuilder`, `CreateFont`, `CreateBackdropFrame`, `ButtonBuilder`, `ToggleBuilder`, `SliderRowBuilder`, `ColorPickerRowBuilder`, and `SliderBuilder`.
- `SKLib.Util` provides `ColorText`, `FormatNumber`, `FormatGoldAmount`, and `FormatMoney`.

Consumers must declare `SKLib` as a required addon dependency and access the shared API through `_G.SKLib`.
